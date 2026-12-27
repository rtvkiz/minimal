#!/usr/bin/env bash
# Download tarball(s) for a row, compute digest(s), and edit each file in files[].
#
# Usage:
#   apply-update.sh '<row-as-json>' <new_version>
#
# For melange.yaml rows this rewrites:
#   ^  version:   -> new_version
#   ^  <field>:   -> computed digest        (per tarball/tarballs)
#   ^  epoch:     -> 0
# For files[] entries given as {path, pattern, template}, runs sed with
# the row's own pattern → template (after {version} substitution).

set -euo pipefail

row="${1:?row JSON required as $1}"
new_version="${2:?new_version required as $2}"

j() { jq -r "$1" <<<"$row"; }

name=$(j '.name')

# --- substitute {version}, derived {major}/{minor}, and arbitrary {vars} ---
render() {
  local tmpl="$1"
  local major minor
  major="${new_version%%.*}"
  minor="${new_version%.*}"   # 3.4.0 -> 3.4 ; 2.11.4 -> 2.11
  tmpl="${tmpl//\{version\}/$new_version}"
  tmpl="${tmpl//\{major\}/$major}"
  tmpl="${tmpl//\{minor\}/$minor}"
  # Upstreams that tag releases as V4_7_3 (pgpool) need the version with dots
  # replaced; {version} itself stays dotted for melange and the PR text.
  tmpl="${tmpl//\{version_underscored\}/${new_version//./_}}"
  while IFS=$'\t' read -r k v; do
    [ -z "$k" ] && continue
    tmpl="${tmpl//\{$k\}/$v}"
  done < <(jq -r '(.tarball.vars // .tarballs[0].vars // {}) | to_entries[] | "\(.key)\t\(.value)"' <<<"$row")
  # Computed digests, by their melange field name (e.g. {sha256}, {cli_sha256}).
  # Without these a custom {path,pattern,template} entry can rewrite a version
  # but NOT its checksum, so an image that bundles a SECOND upstream had no way
  # to track that upstream at all: the string-form files[] entry rewrites the
  # package's own `version:`, which for a secondary row is the wrong field
  # entirely (the temporal-cli row read current=1.32.0 — the server version —
  # and would have rewritten the package version down to the CLI's 1.8.3).
  # `digests` is populated before this is ever called; bash resolves it at call
  # time, so the empty-on-definition case is fine.
  local dk
  for dk in "${!digests[@]}"; do
    tmpl="${tmpl//\{$dk\}/${digests[$dk]}}"
  done
  printf '%s' "$tmpl"
}

# --- download from the first working URL, return digest of given algo ---
fetch_digest() {
  local algo="$1"; shift
  local out=/tmp/upstream.tar
  local rendered=""
  for u in "$@"; do
    rendered=$(render "$u")
    if curl -fsSL --connect-timeout 20 --retry 5 --retry-all-errors "$rendered" -o "$out"; then
      break
    fi
    rendered=""
  done
  [ -n "$rendered" ] || { echo "::error::all tarball URLs failed for $name" >&2; return 1; }
  case "$algo" in
    sha256) sha256sum "$out" | awk '{print $1}' ;;
    sha512) sha512sum "$out" | awk '{print $1}' ;;
    *) echo "::error::unsupported algo: $algo" >&2; return 1 ;;
  esac
  # Keep the release for prune_stale_jar_swaps (its listing, not the bytes).
  tar -tf "$out" >> "$keep_dir/releases.list" 2>/dev/null || true
  rm -f "$out"
}
keep_dir=$(mktemp -d)
trap 'rm -rf "$keep_dir"' EXIT

# --- collect {field, digest} pairs from tarball / tarballs ---
declare -A digests
# Normalize: .tarballs (list) wins; .tarball (single) becomes a 1-element list.
tarballs_json=$(jq -c '.tarballs // (if .tarball then [.tarball] else [] end)' <<<"$row")
tarball_count=$(jq 'length' <<<"$tarballs_json")
for i in $(seq 0 $((tarball_count - 1))); do
  t=$(jq -c ".[$i]" <<<"$tarballs_json")
  field=$(jq -r '.field' <<<"$t")
  algo=$(jq -r '.algo // .field' <<<"$t")
  case "$algo" in
    sha256|sha512) ;;
    *) echo "::error::$name: unsupported digest algorithm '$algo' for field '$field'" >&2; exit 1 ;;
  esac
  # Per-tarball URL list: support both `urls:` (plural) and `url:` (single).
  mapfile -t urls < <(jq -r 'if .urls then .urls[] else .url end' <<<"$t")
  digest=$(fetch_digest "$algo" "${urls[@]}")
  echo "  $field=$digest" >&2
  digests[$field]="$digest"
done

# --- drop patch-java-deps swaps the new release no longer needs ---
# A jar_swap whose old JAR is absent is a hard error at build time, by design
# (a stale block must not pass as "nothing to do"). But a version bump that
# moves a bundled JAR past the swap target (flink 2.4.0 shipped log4j 2.26.1
# over a 2.25.3 -> 2.25.5 swap) then fails every bump PR, and a hand fix on the
# bot branch is lost when the bot recreates it. Here the new release is in
# hand, so prune exactly the swaps whose old JAR it no longer ships; if none
# remain, drop the whole auto-generated block. Matches jar_swap's own find
# patterns (<a>-<v>[-cls].jar, <g>.<a>-..., <g>-<a>-...).
prune_stale_jar_swaps() {
  local path="$1" list="$keep_dir/releases.list" line a v re kept=0 dropped=0
  grep -q '^      jar_swap [^ (]' "$path" || return 0
  [ -s "$list" ] || { echo "  WARN: release not listable as tar; jar_swap block left as is" >&2; return 0; }
  local tmp; tmp=$(mktemp)
  while IFS= read -r line; do
    if [[ "$line" =~ ^\ {6}jar_swap\ ([^ ]+)\ ([^ ]+)\ ([^ ]+)\ ([^ ]+) ]]; then
      a="${BASH_REMATCH[2]}"; v="${BASH_REMATCH[3]}"
      re="(^|/|[.-])${a//./[.]}-${v//./[.]}(-[A-Za-z0-9_.-]+)?[.]jar$"
      if grep -qE "$re" "$list"; then
        kept=$((kept + 1))
      else
        echo "  pruned stale swap: ${a} ${v} not in the new release" >&2
        dropped=$((dropped + 1)); continue
      fi
    fi
    printf '%s\n' "$line"
  done < "$path" > "$tmp"
  [ "$dropped" -gt 0 ] || { rm -f "$tmp"; return 0; }
  if [ "$kept" -eq 0 ]; then
    awk '/# patch-java-deps: auto-generated/{skip=1} skip&&/# end-patch-java-deps/{skip=0; next} !skip' "$tmp" > "$path"
    echo "  removed the patch-java-deps block from $path (no swap still applies)" >&2
  else
    cat "$tmp" > "$path"
  fi
  rm -f "$tmp"
}

# --- edit each file in files[] ---
file_count=$(jq '.files | length' <<<"$row")
for i in $(seq 0 $((file_count - 1))); do
  entry=$(jq -c ".files[$i]" <<<"$row")
  kind=$(jq -r 'type' <<<"$entry")
  if [ "$kind" = "string" ]; then
    path=$(jq -r '.' <<<"$entry")
    # Default melange.yaml editing: version, every collected digest field, epoch,
    # plus any row-level extra-fields: that should track the same value.
    sed -i "s/^  version: .*/  version: $new_version/" "$path"
    for field in "${!digests[@]}"; do
      sed -i "s/^  ${field}: .*/  ${field}: ${digests[$field]}/" "$path"
    done
    while IFS= read -r f; do
      [ -z "$f" ] && continue
      sed -i "s/^  ${f}: .*/  ${f}: $new_version/" "$path"
    done < <(jq -r '.["extra-fields"][]? // empty' <<<"$row")
    sed -i "s/^  epoch: .*/  epoch: 0/" "$path"
    prune_stale_jar_swaps "$path"
    echo "  edited $path" >&2
  else
    # Custom row: {path, pattern, template} — template gets {version} substituted
    path=$(jq -r '.path' <<<"$entry")
    pattern=$(jq -r '.pattern' <<<"$entry")
    template=$(jq -r '.template' <<<"$entry")
    rendered_tmpl=$(render "$template")
    # Use a control char as the sed delimiter — patterns/templates contain `|`,
    # `/`, `#` etc, and we can't rely on any printable separator being safe.
    sed -i $'s\x01'"${pattern}"$'\x01'"${rendered_tmpl}"$'\x01' "$path"
    echo "  edited $path (custom)" >&2
  fi
done
