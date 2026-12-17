#!/usr/bin/env python3
"""Mark-and-sweep garbage collection for the minimal-* GHCR packages.

Why mark-and-sweep and not "delete untagged": GHCR stores every per-arch
manifest of a multi-arch image as its own *untagged* package version, and the
cosign/attest referrer indexes (tag sha256-<digest>) point at untagged
attestation manifests too. Deleting untagged versions therefore breaks every
multi-arch image and strips its signatures. Instead:

  roots  = versions carrying a tag users pull (latest, <version>, line tags)
           + the newest KEEP_DATED pure dated builds per variant (<version>-YYYYMMDD[-dev])
  live   = roots + every manifest reachable from them (index children)
           + every signature/attestation whose subject is live (and their
           children), iterated to a fixed point
  sweep  = every version not in live and older than MIN_AGE_HOURS

Legacy tags no build produces any more (bare YYYYMMDD dates, -amd64/-arm64
single-arch tags) are not roots: a version held only by them is swept.

The REST API is rate limited (~1000 req/h for GITHUB_TOKEN), and the first
pass has a large backlog, so every run is budgeted and resumable: it stops
deleting when the remaining rate limit falls below RATE_FLOOR or MAX_DELETES
is reached, and the next run picks up where it left off (reconcile, don't
batch). Graph reads go to the registry (ghcr.io/v2), which is not REST-limited.

Modes: report (log only, the default) | apply (delete). Exit 1 in either mode
if a safety check fails, so a broken run is red rather than silently partial.
"""
import http.client
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone

OWNER = os.environ.get("OWNER", "rtvkiz")
PREFIX = "minimal-"
MODE = os.environ.get("MODE", "report")
KEEP_DATED = int(os.environ.get("KEEP_DATED", "30"))
MIN_AGE_HOURS = float(os.environ.get("MIN_AGE_HOURS", "24"))
MAX_DELETES = int(os.environ.get("MAX_DELETES", "700"))
RATE_FLOOR = int(os.environ.get("RATE_FLOOR", "150"))
# Wall-clock budget: stop cleanly (and print the summary) before the job's
# timeout-minutes kills the process, which would lose the run's output.
MAX_MINUTES = float(os.environ.get("MAX_MINUTES", "70"))
TOKEN = os.environ.get("GH_TOKEN", "")

ARTIFACT_RE = re.compile(r"^sha256-([0-9a-f]{64})(\.(sig|att|sbom))?$")
DATED_RE = re.compile(r"-[0-9]{8}(-dev)?$")
LEGACY_RE = re.compile(r"^[0-9]{8}(-dev)?$|-(amd64|arm64)(-dev)?$")
INDEX_TYPES = (
    "application/vnd.oci.image.index.v1+json",
    "application/vnd.docker.distribution.manifest.list.v2+json",
)
ACCEPT = ",".join(INDEX_TYPES + (
    "application/vnd.oci.image.manifest.v1+json",
    "application/vnd.docker.distribution.manifest.v2+json",
))


def classify(tag):
    """artifact | legacy | dated | root"""
    if ARTIFACT_RE.match(tag):
        return "artifact"
    if LEGACY_RE.search(tag):
        return "legacy"
    if DATED_RE.search(tag):
        return "dated"
    return "root"


MOVING_RE = re.compile(r"^(latest|[0-9]+(\.[0-9]+)?)(-dev)?$")


def plan(versions, children_many, now, keep_dated=KEEP_DATED, min_age_hours=MIN_AGE_HOURS,
         missing=lambda: set()):
    """Pure function: decide what to keep. Returns (live_digests, sweep_versions, info).

    versions: [{id, digest, tags, created(datetime)}]
    children_many(digests) -> {digest: [child digests]} (one level, may fetch in parallel)
    missing() -> digests the registry answered 404 for while walking

    A root whose index lists a per-arch manifest the registry 404s is already
    unpullable. If it is an exact-version or dated tag older than MIN_AGE it is
    swept like garbage; a broken moving tag (latest, :3, :3.15) is reported in
    info["broken_moving"] and never swept — the caller must alert and skip.
    """
    by_digest = {v["digest"]: v for v in versions}
    roots, dated = [], []
    for v in versions:
        kinds = {classify(t) for t in v["tags"]}
        if "root" in kinds:
            roots.append(v)
        elif "dated" in kinds:
            dated.append(v)
    # KEEP_DATED per variant: prod and -dev builds each keep their own history,
    # otherwise dev rebuilds would halve the prod history.
    for is_dev in (False, True):
        group = [v for v in dated if any(t.endswith("-dev") for t in v["tags"]) == is_dev]
        group.sort(key=lambda v: v["created"], reverse=True)
        roots += group[:keep_dated]

    # Subject digest -> artifact versions attached to it.
    artifacts = {}
    for v in versions:
        for t in v["tags"]:
            m = ARTIFACT_RE.match(t)
            if m:
                artifacts.setdefault("sha256:" + m.group(1), []).append(v)

    def walk(root_versions):
        # Breadth-first so each level's manifests can be fetched in parallel.
        live, frontier = set(), {v["digest"] for v in root_versions}
        while frontier:
            live |= frontier
            kids = children_many(sorted(frontier))
            nxt = set()
            for d in frontier:
                nxt.update(kids.get(d, []))
                nxt.update(a["digest"] for a in artifacts.get(d, []))
            frontier = nxt - live
        return live

    live = walk(roots)
    gone = missing()
    cutoff = min_age_hours * 3600
    broken, broken_moving = [], []
    if gone:
        kids = children_many(sorted(v["digest"] for v in roots))
        for v in roots:
            if v["digest"] in gone or any(c in gone for c in kids.get(v["digest"], [])):
                if any(MOVING_RE.match(t) for t in v["tags"]):
                    broken_moving.append(v)
                elif (now - v["created"]).total_seconds() > cutoff:
                    broken.append(v)
        if broken:
            ids = {v["id"] for v in broken}
            live = walk([v for v in roots if v["id"] not in ids])

    sweep = [v for v in versions
             if v["digest"] not in live and (now - v["created"]).total_seconds() > cutoff]
    info = {
        "versions": len(versions),
        "roots": len(roots),
        "dated_total": len(dated),
        "live": len(live & set(by_digest)),
        "sweep": len(sweep),
        "has_latest": any("latest" in v["tags"] for v in roots),
        "broken": [",".join(v["tags"]) for v in broken],
        "broken_moving": [",".join(v["tags"]) for v in broken_moving],
    }
    return live, sweep, info


# --- I/O -----------------------------------------------------------------------

rate_remaining = None
rate_reset = None  # epoch seconds when the REST budget refills


def note_reset(headers):
    global rate_reset
    try:
        rate_reset = int(headers.get("X-RateLimit-Reset")) if headers.get("X-RateLimit-Reset") else rate_reset
    except (TypeError, ValueError):
        pass


def wait_for_budget(t0):
    """Sleep until the REST budget refills, if the run's time budget allows.

    Returns True when the caller may continue, False when it should stop."""
    global rate_remaining
    if rate_remaining is None or rate_remaining >= RATE_FLOOR:
        return True
    wait = (rate_reset or time.time() + 3600) - time.time() + 15
    left = MAX_MINUTES * 60 - (time.monotonic() - t0)
    if wait > left:
        return False
    print(f"   rate {rate_remaining} < {RATE_FLOOR}: sleeping {wait/60:.1f} min for the hourly reset")
    time.sleep(max(wait, 0))
    rate_remaining = None  # refreshed by the next response
    return True


def rest(method, path):
    global rate_remaining
    req = urllib.request.Request(
        "https://api.github.com" + path, method=method,
        headers={"Authorization": f"Bearer {TOKEN}", "Accept": "application/vnd.github+json",
                 "X-GitHub-Api-Version": "2022-11-28"})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(req, timeout=30) as r:
                rate_remaining = int(r.headers.get("X-RateLimit-Remaining", rate_remaining or 0))
                note_reset(r.headers)
                body = r.read()
                return r.status, (json.loads(body) if body else None)
        except urllib.error.HTTPError as e:
            rate_remaining = int(e.headers.get("X-RateLimit-Remaining", rate_remaining or 0))
            note_reset(e.headers)
            if e.code in (500, 502, 503, 504) and attempt < 3:
                time.sleep(5 * (attempt + 1))
                continue
            try:
                msg = json.loads(e.read() or b"{}").get("message", "")
            except ValueError:
                msg = ""
            return e.code, {"message": msg}
        except (urllib.error.URLError, TimeoutError, OSError, http.client.HTTPException) as e:
            # URLError, timeouts, and the connection resets / RemoteDisconnected
            # that http.client raises directly: retry, then report as a failed
            # request instead of crashing the run (the 2026-11-26 11:08 run died
            # on one RemoteDisconnected during a DELETE).
            if attempt < 3:
                time.sleep(5 * (attempt + 1))
                continue
            return 599, {"message": f"network error: {e.__class__.__name__}: {e}"}
    return 599, None


def list_versions(pkg):
    out, page = [], 1
    while True:
        status, body = rest("GET", f"/users/{OWNER}/packages/container/{pkg}/versions?per_page=100&page={page}")
        if status != 200:
            raise RuntimeError(f"list versions HTTP {status}: {(body or {}).get('message', '')}")
        for v in body:
            out.append({
                "id": v["id"],
                "digest": v["name"],
                "tags": (v.get("metadata", {}).get("container", {}) or {}).get("tags") or [],
                "created": datetime.fromisoformat(v["created_at"].replace("Z", "+00:00")),
            })
        if len(body) < 100:
            return out
        page += 1


class Registry:
    """Anonymous pull access to ghcr.io/v2 for one repo (packages are public)."""

    def __init__(self, repo):
        self.repo = repo
        q = urllib.parse.urlencode({"scope": f"repository:{repo}:pull", "service": "ghcr.io"})
        # Same retry as manifest(): one read timeout here used to fail the
        # whole walk (minimal-bun, 2026-12-17 00:18 run).
        for attempt in range(4):
            try:
                with urllib.request.urlopen(f"https://ghcr.io/token?{q}", timeout=30) as r:
                    self.token = json.load(r)["token"]
                break
            except (urllib.error.URLError, TimeoutError, OSError, http.client.HTTPException):
                if attempt == 3:
                    raise
                time.sleep(3 * (attempt + 1))
        self.cache = {}
        self.missing = set()  # digests the registry 404'd while walking

    def manifest(self, ref):
        req = urllib.request.Request(
            f"https://ghcr.io/v2/{self.repo}/manifests/{ref}",
            headers={"Authorization": f"Bearer {self.token}", "Accept": ACCEPT})
        for attempt in range(4):
            try:
                with urllib.request.urlopen(req, timeout=30) as r:
                    return r.headers.get("Content-Type", ""), json.load(r)
            except urllib.error.HTTPError as e:
                if e.code == 404:
                    return None, None
                if attempt == 3:
                    raise
            except (urllib.error.URLError, TimeoutError, OSError, http.client.HTTPException):
                if attempt == 3:
                    raise
            time.sleep(3 * (attempt + 1))

    def children(self, digest):
        if digest not in self.cache:
            ctype, body = self.manifest(digest)
            if body is None:
                self.missing.add(digest)
            kids = []
            if body and (ctype in INDEX_TYPES or body.get("mediaType") in INDEX_TYPES):
                kids = [m["digest"] for m in body.get("manifests", [])]
            self.cache[digest] = kids
        return self.cache[digest]

    def children_many(self, digests, workers=16):
        todo = [d for d in digests if d not in self.cache]
        with ThreadPoolExecutor(max_workers=workers) as ex:
            list(ex.map(self.children, todo))
        return {d: self.cache[d] for d in digests}

    def pullable(self, ref):
        """Tag resolves and every child manifest it lists resolves too."""
        ctype, body = self.manifest(ref)
        if not body:
            return False
        if ctype in INDEX_TYPES or body.get("mediaType") in INDEX_TYPES:
            return all(self.manifest(m["digest"])[1] for m in body.get("manifests", []))
        return True


STATE_RE = re.compile(r"<!-- ghcr-gc-state (.*?) -->", re.S)


def update_progress_issue(results, names, problems, deleted_now):
    """Keep one issue (label ghcr-gc) tracking the backlog drain across runs.

    State lives in the issue body as hidden JSON, so each budget-limited run
    adds what it saw. An image is "cleared" once an apply run finished its
    whole sweep (nothing pending). When every catalog image has cleared, post a
    summary and close the issue; later runs leave a closed, done issue alone.
    """
    repo = os.environ["GITHUB_REPOSITORY"]
    status, issues = rest("GET", f"/repos/{repo}/issues?labels=ghcr-gc&state=all&per_page=5")
    if status != 200:
        raise RuntimeError(f"list issues HTTP {status}")
    issue = issues[0] if issues else None
    # "Done" is judged against the whole catalog, never just this run's images:
    # a run limited with `only=` must not declare the backlog drained.
    catalog = set(names)
    try:
        with open(os.environ.get("CATALOG", "catalog.json")) as f:
            catalog = {i["name"] for i in json.load(f)["images"]}
    except (OSError, ValueError, KeyError):
        pass
    state = {"images": {}, "deleted_total": 0, "started": None}
    if issue:
        m = STATE_RE.search(issue.get("body") or "")
        if m:
            state = json.loads(m.group(1))
        all_cleared = all(state["images"].get(n, {}).get("cleared") for n in catalog)
        if issue["state"] == "closed" and state.get("done") and all_cleared:
            return  # backlog already drained; steady-state runs don't need an issue

    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    state["started"] = state.get("started") or now
    state["deleted_total"] = state.get("deleted_total", 0) + deleted_now
    for name, r in results.items():
        prev = state["images"].get(name, {})
        prev.update({"last": now, "status": r["status"]})
        if r["status"] == "cleared" or prev.get("cleared"):
            prev["cleared"] = True
        if "pending" in r:
            prev["pending"] = r["pending"]
        state["images"][name] = prev
    cleared = sorted(n for n in catalog if state["images"].get(n, {}).get("cleared"))
    todo = sorted(catalog - set(cleared))
    done = not todo
    state["done"] = done

    lines = [
        "Tracks `cleanup-packages.yml` draining the GHCR backlog (old dated builds, orphaned",
        "signatures/attestations, unreferenced per-arch manifests, broken tags). Updated by every",
        "apply run; closed automatically once every catalog image has had a full sweep.",
        "",
        "| | |", "|---|---|",
        f"| Images cleared | **{len(cleared)} / {len(catalog)}** |",
        f"| Versions deleted so far | {state['deleted_total']:,} |",
        f"| Started | {state['started']} |",
        f"| Last run | {now} (deleted {deleted_now:,}) |",
    ]
    if problems:
        lines += ["", "**Problems in the last run** (those images were skipped, nothing deleted):"]
        lines += [f"- {p}" for p in problems]
    if todo:
        lines += ["", f"<details><summary>Not cleared yet ({len(todo)})</summary>", "",
                  ", ".join(f"`{n}`" + (f" ({state['images'][n].get('pending', '?'):,} pending)"
                                         if isinstance(state['images'].get(n, {}).get('pending'), int) else "")
                            for n in todo),
                  "", "</details>"]
    body = "\n".join(lines) + f"\n\n<!-- ghcr-gc-state {json.dumps(state, separators=(',', ':'))} -->\n"

    if not issue:
        rest_json("POST", f"/repos/{repo}/labels", {"name": "ghcr-gc", "color": "0e8a16",
                                                    "description": "GHCR cleanup backlog tracking"})
        status, issue = rest_json("POST", f"/repos/{repo}/issues",
                                  {"title": "GHCR cleanup: backlog progress", "body": body, "labels": ["ghcr-gc"]})
        if status != 201:
            raise RuntimeError(f"create issue HTTP {status}")
    else:
        patch = {"body": body}
        if issue["state"] == "closed" and not done:
            patch["state"] = "open"  # closed early (e.g. by a partial run): reopen until truly drained
        rest_json("PATCH", f"/repos/{repo}/issues/{issue['number']}", patch)
    if done:
        rest_json("POST", f"/repos/{repo}/issues/{issue['number']}/comments", {"body":
                  f"Backlog cleared: all {len(catalog)} catalog images have had a full sweep. "
                  f"{state['deleted_total']:,} versions deleted since {state['started']}. "
                  "Hourly runs continue in steady state; closing."})
        rest_json("PATCH", f"/repos/{repo}/issues/{issue['number']}", {"state": "closed", "state_reason": "completed"})
    print(f"progress issue #{issue['number']}: {len(cleared)}/{len(catalog)} cleared{' — DONE, closed' if done else ''}")


def sync_problems_issue(problems, full_sweep):
    """Surface sweep problems in an open issue (label ghcr-gc-problems).

    The backlog issue closes for good once drained, so without this a failing
    sweep was visible only as a red run. A run with problems comments on the
    open issue, or opens one. A clean run that walked every catalog image (no
    `only=`, no budget stop) closes it: a partial run may simply not have
    reached the image that failed.
    """
    repo = os.environ["GITHUB_REPOSITORY"]
    run_url = (f"{os.environ.get('GITHUB_SERVER_URL', 'https://github.com')}/{repo}"
               f"/actions/runs/{os.environ.get('GITHUB_RUN_ID', '')}")
    status, issues = rest("GET", f"/repos/{repo}/issues?labels=ghcr-gc-problems&state=open&per_page=5")
    if status != 200:
        raise RuntimeError(f"list issues HTTP {status}")
    issue = issues[0] if issues else None
    if problems:
        body = (f"[{MODE} run]({run_url}) hit {len(problems)} problem(s); those images were "
                "skipped and nothing was deleted for them:\n\n" + "\n".join(f"- {p}" for p in problems))
        if issue:
            rest_json("POST", f"/repos/{repo}/issues/{issue['number']}/comments", {"body": body})
            print(f"problems issue #{issue['number']}: commented")
            return
        rest_json("POST", f"/repos/{repo}/labels", {"name": "ghcr-gc-problems", "color": "d93f0b",
                                                    "description": "GHCR cleanup sweep problems"})
        status, created = rest_json("POST", f"/repos/{repo}/issues", {
            "title": "GHCR cleanup: sweep problems",
            "body": body + "\n\nCloses automatically after the next clean full sweep.",
            "labels": ["ghcr-gc-problems"]})
        if status != 201:
            raise RuntimeError(f"create issue HTTP {status}")
        print(f"problems issue #{created['number']}: opened")
    elif issue and full_sweep:
        rest_json("POST", f"/repos/{repo}/issues/{issue['number']}/comments",
                  {"body": f"[Clean full sweep]({run_url}) ({MODE}): no problems. Closing."})
        rest_json("PATCH", f"/repos/{repo}/issues/{issue['number']}",
                  {"state": "closed", "state_reason": "completed"})
        print(f"problems issue #{issue['number']}: closed")


def rest_json(method, path, payload):
    global rate_remaining
    req = urllib.request.Request(
        "https://api.github.com" + path, method=method, data=json.dumps(payload).encode(),
        headers={"Authorization": f"Bearer {TOKEN}", "Accept": "application/vnd.github+json",
                 "X-GitHub-Api-Version": "2022-11-28", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            rate_remaining = int(r.headers.get("X-RateLimit-Remaining", rate_remaining or 0))
            return r.status, json.loads(r.read() or b"null")
    except urllib.error.HTTPError as e:
        return e.code, None


def main(names):
    if MODE not in ("report", "apply"):
        sys.exit(f"MODE must be report or apply, got {MODE!r}")
    if not TOKEN:
        sys.exit("GH_TOKEN is required")
    now = datetime.now(timezone.utc)
    # Rotate the start so a budget-limited run doesn't always spend it on the
    # same images: the backlog drains evenly across runs.
    offset = int(os.environ.get("ROTATE", "0")) % max(len(names), 1)
    names = names[offset:] + names[:offset]
    print(f"MODE={MODE} KEEP_DATED={KEEP_DATED} MIN_AGE_HOURS={MIN_AGE_HOURS} "
          f"MAX_DELETES={MAX_DELETES} RATE_FLOOR={RATE_FLOOR} start={names[0] if names else '-'}")

    t0 = time.monotonic()
    results = {}  # name -> {"deleted", "pending", "kept", "status"} for the progress issue
    deleted = failed = pending = 0
    problems = []
    budget_hit = False
    for name in names:
        pkg = PREFIX + name
        if (time.monotonic() - t0) / 60 > MAX_MINUTES:
            budget_hit = True
            print(f"── stop: {MAX_MINUTES:g} min time budget reached before {pkg}; next run resumes")
            break
        t_img = time.monotonic()
        if not wait_for_budget(t0):
            budget_hit = True
            print(f"── stop: REST budget low ({rate_remaining}) and no time left to wait; next run resumes")
            break
        try:
            versions = list_versions(pkg)
        except Exception as e:  # noqa: BLE001 — one package must not stop the sweep
            if rate_remaining == 0:
                budget_hit = True
                print(f"── stop: REST rate limit exhausted at {pkg} ({e}); next run resumes")
                break
            print(f"── {pkg}: skipped ({e})")
            continue
        if not versions:
            results[name] = {"deleted": 0, "pending": 0, "kept": 0, "status": "cleared"}
            continue
        try:
            reg = Registry(f"{OWNER}/{pkg}")
            live, sweep, info = plan(versions, reg.children_many, now, missing=lambda: reg.missing)
        except Exception as e:  # noqa: BLE001 — a failed walk must delete nothing
            problems.append(f"{pkg}: graph walk failed ({e}) — skipped, nothing deleted")
            print(f"── {pkg}: SKIP (walk failed: {e})")
            results[name] = {"status": "skipped: walk failed"}
            continue
        if info["broken_moving"]:
            problems.append(f"{pkg}: moving tag(s) NOT pullable: {info['broken_moving']} — skipped, nothing deleted")
            print(f"── {pkg}: SKIP (broken moving tags {info['broken_moving']})")
            results[name] = {"status": "skipped: broken moving tag"}
            continue
        if info["broken"]:
            print(f"   broken (unpullable) tags swept with their image: {info['broken'][:8]}"
                  f"{' …' if len(info['broken']) > 8 else ''}")
        # An under-marked graph would sweep live per-arch manifests, so any
        # live digest the registry couldn't serve aborts this image.
        unreadable = reg.missing & live
        if unreadable:
            problems.append(f"{pkg}: {len(unreadable)} live manifest(s) unreadable — skipped, nothing deleted")
            by_d = {v["digest"]: v for v in versions}
            for d in sorted(unreadable)[:10]:
                v = by_d.get(d)
                where = (",".join(v["tags"]) or "untagged") + f" created {v['created']:%Y-%m-%d}" if v else "not a listed version"
                parents = [p for p, kids in reg.cache.items() if d in kids][:2]
                print(f"   unreadable {d} ({where}); referenced by {[p[:19] for p in parents] or 'a tag/artifact'}")
            print(f"── {pkg}: SKIP ({len(unreadable)} live manifests unreadable)")
            results[name] = {"status": "skipped: unreadable manifests"}
            continue

        # Safety: never sweep an image whose roots don't include :latest, and
        # never sweep anything if the plan would leave :latest unpullable.
        if not info["has_latest"]:
            problems.append(f"{pkg}: no :latest among roots — skipped, nothing deleted")
            print(f"── {pkg}: SKIP (no :latest root) {info}")
            results[name] = {"status": "skipped: no :latest"}
            continue
        print(f"── {pkg}: {info['versions']} versions, keep {info['live']}, "
              f"sweep {info['sweep']} (dated builds {info['dated_total']}) "
              f"[{time.monotonic() - t_img:.0f}s, rate left {rate_remaining}]")
        img_deleted = img_pending = 0
        for v in sweep:
            label = ",".join(v["tags"]) or "untagged"
            if MODE == "report" or budget_hit:
                pending += 1
                img_pending += 1
                continue
            # Time is checked per delete, not just between images: one large
            # image (16k+ deletions) outlasted the budget and the job timeout
            # killed the run before it could report or chain the next one.
            if (deleted >= MAX_DELETES or (time.monotonic() - t0) / 60 > MAX_MINUTES
                    or not wait_for_budget(t0)):
                budget_hit = True
                pending += 1
                img_pending += 1
                continue
            status, body = rest("DELETE", f"/users/{OWNER}/packages/container/{pkg}/versions/{v['id']}")
            if status in (200, 204):
                deleted += 1
                img_deleted += 1
            else:
                failed += 1
                print(f"   ! delete {v['digest'][:19]} ({label}) HTTP {status}: {(body or {}).get('message', '')}")
                img_pending += 1
        if MODE == "apply" and sweep and not reg.pullable("latest"):
            problems.append(f"{pkg}: :latest NOT pullable after sweep")
        results[name] = {"deleted": img_deleted, "pending": img_pending, "kept": info["live"],
                         "status": "cleared" if img_pending == 0 else "pending"}

    # Backlog left (unfinished images or budget stop): ask the workflow to
    # dispatch the next run right away instead of waiting for the scheduler.
    more = MODE == "apply" and (budget_hit or pending > 0)
    out = os.environ.get("GITHUB_OUTPUT")
    if out:
        with open(out, "a") as f:
            f.write(f"more={'true' if more else 'false'}\n")
    print(f"\nDone. MODE={MODE} deleted={deleted} failed={failed} pending={pending} "
          f"rate_remaining={rate_remaining} budget_hit={budget_hit}")
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a") as f:
            f.write(f"### GHCR sweep ({MODE})\n\n| deleted | failed | pending | rate left |\n|---|---|---|---|\n"
                    f"| {deleted} | {failed} | {pending} | {rate_remaining} |\n")
            for p in problems:
                f.write(f"\n- ⚠️ {p}")
    if MODE == "apply" and os.environ.get("PROGRESS_ISSUE") == "1":
        try:
            update_progress_issue(results, names, problems, deleted)
        except Exception as e:  # noqa: BLE001 — reporting must never fail the sweep
            print(f"::warning::progress issue not updated: {e}")
    if os.environ.get("PROBLEMS_ISSUE") == "1":
        try:
            sync_problems_issue(problems, full_sweep=not os.environ.get("ONLY") and not budget_hit)
        except Exception as e:  # noqa: BLE001 — reporting must never fail the sweep
            print(f"::warning::problems issue not updated: {e}")
    for p in problems:
        print(f"::error::{p}")
    if problems or (failed and failed >= max(deleted, 1)):
        sys.exit(1)


if __name__ == "__main__":
    main(sys.argv[1:])
