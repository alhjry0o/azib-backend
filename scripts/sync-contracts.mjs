#!/usr/bin/env node
// AD09.3 — copies EXACTLY ten modules from azib-contracts dist at a pinned tag.
// The three barrels (enums/index, dto/index, schemas/admin/index) are NEVER
// copied: they would drag 8 + 1 + 14 extra modules into this repo.
// Tag membership is checked with `git tag --points-at HEAD` because two tags
// (v0.1.0 and gate-G4) legitimately sit on the same commit.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';

export const VENDOR_DIR = 'contracts-vendor';
export const DEFAULT_TAG = 'v0.1.0';
export const MODULES = Object.freeze([
  'permissions/catalog',
  'permissions/roles',
  'permissions/index',
  'sod/rules',
  'sod/evaluate',
  'sod/index',
  'dto/reason-required',
  'schemas/common',
  'schemas/admin/audit-event',
  'schemas/admin/settings-policy',
]);
const SOURCE_BASE = 'git+https://github.com/alhjry0o/azib-contracts.git';

export function sha256(text) {
  return createHash('sha256').update(text, 'utf8').digest('hex');
}

export function buildManifest(input) {
  const files = {};
  for (const entry of [...input.files].sort((a, b) => a.path.localeCompare(b.path))) {
    files[entry.path] = sha256(entry.content);
  }
  return Object.freeze({
    name: 'azib-contracts',
    version: input.version,
    tag: input.tag,
    commit: input.commit,
    source: `${SOURCE_BASE}#${input.tag}`,
    files: Object.freeze(files),
  });
}

function main() {
  const clone = process.argv[2];
  const tagFlag = process.argv.indexOf('--tag');
  const tag = tagFlag >= 0 ? (process.argv[tagFlag + 1] ?? DEFAULT_TAG) : DEFAULT_TAG;
  if (!clone) {
    console.error('Usage: node scripts/sync-contracts.mjs <clone-path> [--tag v0.1.0]');
    process.exitCode = 1;
    return;
  }
  const root = resolve(clone);
  if (!existsSync(join(root, 'package.json'))) {
    console.error(`[sync-contracts] ${root} is not an azib-contracts clone.`);
    process.exitCode = 1;
    return;
  }
  const git = (...args) => execFileSync('git', ['-C', root, ...args], { encoding: 'utf8' }).trim();
  const commit = git('rev-parse', 'HEAD');
  const tags = git('tag', '--points-at', 'HEAD').split('\n').map((t) => t.trim());
  if (!tags.includes(tag)) {
    console.error(`[sync-contracts] HEAD tags [${tags.join(', ')}] do not include ${tag}.`);
    process.exitCode = 1;
    return;
  }
  const version = JSON.parse(readFileSync(join(root, 'package.json'), 'utf8')).version;
  if (tag !== `v${version}`) {
    console.error(`[sync-contracts] tag ${tag} does not match package version ${version}.`);
    process.exitCode = 1;
    return;
  }

  const files = [];
  for (const module of MODULES) {
    for (const ext of ['.js', '.d.ts']) {
      const rel = `${module}${ext}`;
      const from = join(root, 'dist', rel);
      if (!existsSync(from)) {
        console.error(`[sync-contracts] missing dist artifact: ${rel}. Build the clone first.`);
        process.exitCode = 1;
        return;
      }
      files.push({ path: rel, content: readFileSync(from, 'utf8') });
    }
  }

  if (existsSync(VENDOR_DIR)) rmSync(VENDOR_DIR, { recursive: true, force: true });
  for (const entry of files) {
    const target = join(VENDOR_DIR, entry.path);
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(target, entry.content);
  }
  const manifest = buildManifest({ version, tag, commit, files });
  writeFileSync(join(VENDOR_DIR, 'manifest.json'), `${JSON.stringify(manifest, null, 2)}\n`);
  console.log(
    `[sync-contracts] vendored ${MODULES.length} modules (${files.length} files) ` +
      `from ${tag} (${commit}).`,
  );
}

const invoked = String(process.argv[1] ?? '').replace(/\\/g, '/').endsWith('scripts/sync-contracts.mjs');
if (invoked) main();
