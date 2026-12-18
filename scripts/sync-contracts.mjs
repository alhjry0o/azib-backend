#!/usr/bin/env node
// P18a.3 — vendors the TRANSITIVE CLOSURE of the entry modules actually imported
// by the eleven Edge functions. No hand-maintained dependency list: the closure
// is computed from the emitted dist, over BOTH .js and .d.ts, so `deno check`
// never hits a missing type file.
//
// Tag membership uses `git tag --points-at HEAD` because two tags (v0.1.0 and
// gate-G4) legitimately sit on the same commit.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, posix, resolve } from 'node:path';

export const VENDOR_DIR = 'contracts-vendor';
export const DEFAULT_TAG = 'v0.1.0';

/** Modules the Edge functions import directly. Everything else is derived. */
export const ENTRY_MODULES = Object.freeze([
  // AD09 — staff functions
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
  // P18a.3 — mobile functions
  'schemas/application-payload',
  'schemas/donation',
  'schemas/disbursement',
  'eligibility/score-application',
  'eligibility/rules.v1',
  'state-machines/disbursement-machine',
  'state-machines/guards',
  'state-machines/offer-machine',
]);

const SOURCE_BASE = 'git+https://github.com/alhjry0o/azib-contracts.git';
const SPEC_RE = /(?:\bfrom\s*|\bimport\s*\(\s*|\brequire\s*\(\s*)(['"])(\.[^'"\r\n]*)\1/g;

export function sha256(text) {
  return createHash('sha256').update(text, 'utf8').digest('hex');
}

/** Strips an emitted extension so a module is identified by its base path. */
export function moduleBase(specifier) {
  return specifier.replace(/\.d\.ts$/, '').replace(/\.js$/, '');
}

export function extractRelativeModules(source) {
  const out = [];
  SPEC_RE.lastIndex = 0;
  let m = SPEC_RE.exec(source);
  while (m !== null) {
    out.push(moduleBase(m[2]));
    m = SPEC_RE.exec(source);
  }
  return out;
}

/** Resolves a relative specifier from a module base, POSIX-style. */
export function resolveModule(fromBase, specifier) {
  return posix.normalize(posix.join(posix.dirname(fromBase), specifier));
}

/**
 * Breadth-first closure. A directory import (`./x`) resolves to `x/index`
 * when the emitted tree has it — mirroring how the build rewrote specifiers.
 */
export function computeClosure(entries, readArtifact, hasModule) {
  const seen = new Set();
  const queue = [...entries];
  const missing = [];
  while (queue.length > 0) {
    const raw = queue.shift();
    let base = raw;
    if (!hasModule(base)) {
      if (hasModule(`${base}/index`)) base = `${base}/index`;
      else {
        missing.push(raw);
        continue;
      }
    }
    if (seen.has(base)) continue;
    seen.add(base);
    for (const ext of ['.js', '.d.ts']) {
      const text = readArtifact(`${base}${ext}`);
      if (text === null) continue;
      for (const spec of extractRelativeModules(text)) {
        queue.push(resolveModule(base, spec));
      }
    }
  }
  return { modules: [...seen].sort(), missing: [...new Set(missing)].sort() };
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
    entries: Object.freeze([...input.entries].sort()),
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

  const dist = join(root, 'dist');
  const readArtifact = (rel) => {
    const full = join(dist, rel);
    return existsSync(full) ? readFileSync(full, 'utf8') : null;
  };
  const hasModule = (base) => existsSync(join(dist, `${base}.js`));

  const { modules, missing } = computeClosure(ENTRY_MODULES, readArtifact, hasModule);
  if (missing.length > 0) {
    for (const m of missing) console.error(`[sync-contracts] unresolved module: ${m}`);
    console.error('[sync-contracts] build the clone first, or fix the entry list.');
    process.exitCode = 1;
    return;
  }

  const files = [];
  for (const base of modules) {
    for (const ext of ['.js', '.d.ts']) {
      const rel = `${base}${ext}`;
      const content = readArtifact(rel);
      if (content === null) {
        console.error(`[sync-contracts] missing dist artifact: ${rel}`);
        process.exitCode = 1;
        return;
      }
      files.push({ path: rel, content });
    }
  }

  if (existsSync(VENDOR_DIR)) rmSync(VENDOR_DIR, { recursive: true, force: true });
  for (const entry of files) {
    const target = join(VENDOR_DIR, entry.path);
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(target, entry.content);
  }
  const manifest = buildManifest({ version, tag, commit, entries: ENTRY_MODULES, files });
  writeFileSync(join(VENDOR_DIR, 'manifest.json'), `${JSON.stringify(manifest, null, 2)}\n`);
  console.log(
    `[sync-contracts] ${ENTRY_MODULES.length} entries -> ${modules.length} modules ` +
      `(${files.length} files) from ${tag} (${commit}).`,
  );
}

const invoked = String(process.argv[1] ?? '').replace(/\\/g, '/').endsWith('scripts/sync-contracts.mjs');
if (invoked) main();
