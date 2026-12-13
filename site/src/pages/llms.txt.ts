import { getCollection } from 'astro:content';
import { images, categories, imageHref, shortDescription } from '../lib/catalog';
import map from '../data/bitnami-map.json';

// /llms.txt (llmstxt.org): a plain-markdown map of the site for AI assistants.
// Generated from the same dataset as the pages, so its counts and image list
// cannot drift from what the site shows.
export async function GET(context: { site: URL }) {
  const abs = (p: string) => new URL(p, context.site).href;
  const posts = (await getCollection('blog', ({ data }) => !data.draft))
    .sort((a, b) => b.data.published.localeCompare(a.data.published));

  const byCat = new Map<string, typeof images>();
  for (const img of images) {
    if (!byCat.has(img.category)) byCat.set(img.category, []);
    byCat.get(img.category)!.push(img);
  }
  const catNames: string[] = categories;
  // Stated as counts, not as "all": a few images run as root by design (ryuk
  // needs the Docker socket) and a few ship busybox.
  const prodSpecs = (i: (typeof images)[number]) => (i.variants.prod ?? Object.values(i.variants)[0])?.specs;
  const nonRoot = images.filter((i) => (prodSpecs(i)?.uid ?? 0) !== 0).length;
  const withDev = images.filter((i) => 'dev' in i.variants).length;

  const body = [
    '# Minimal Containers',
    '',
    `> Free, hardened container images: ${images.length} images built from source or Wolfi packages with melange and apko, ` +
      'cosign-signed with SBOM and SLSA provenance attestations, rebuilt daily. Pulled from ghcr.io/rtvkiz/minimal-<name> ' +
      `with no account and no Docker Hub pull limits. ${nonRoot} of ${images.length} production images run as non-root, ` +
      `most have no shell, and ${withDev} have a -dev variant with a shell and package manager.`,
    '',
    'Build recipes are MIT-licensed in https://github.com/rtvkiz/minimal. Each image contains upstream software under its own license.',
    '',
    '## Key pages',
    '',
    `- [Image catalog](${abs('/images/')}): all ${images.length} images by category`,
    `- [Zero-CVE images](${abs('/images/zero-cve/')}): images whose latest scan found no known CVEs`,
    `- [Bitnami alternatives](${abs('/compare/bitnami/')}): replacements for ${map.pairs.length} deprecated Bitnami images, with per-image migration notes`,
    `- [Compare](${abs('/compare/')}): how Minimal compares with Chainguard, distroless and Docker Hardened Images`,
    `- [Docs](${abs('/docs/')}): tags, dev variants, vulnerability handling, scanners`,
    `- [Verify](${abs('/about/')}): how to check signatures, SBOMs and provenance yourself`,
    '',
    '## Blog',
    '',
    ...posts.map((p) => `- [${p.data.title}](${abs(`/blog/${p.id}/`)}): ${p.data.description}`),
    '',
    '## Images',
    '',
    ...catNames.flatMap((cat) => {
      const list = byCat.get(cat);
      if (!list?.length) return [];
      return [
        `### ${cat}`,
        '',
        ...list
          .slice()
          .sort((a, b) => a.name.localeCompare(b.name))
          .map((i) => `- [${i.displayName}](${abs(imageHref(i.name))}): ${shortDescription(i)}`),
        '',
      ];
    }),
  ].join('\n');

  return new Response(body, { headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
}
