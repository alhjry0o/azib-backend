#!/usr/bin/env node
// AD09.3 — integrity guard. contracts-vendor is GENERATED; any hand edit,
// missing file or extra file fails. Wired into CI before migrations run.
import { createHash } from 'node:crypto';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';

export const VENDOR_DIR = 'contracts-vendor';
export const MANIFEST = 'manifest.json';

export function sha256(text) {
  return createHash('sha256').update(text, 'utf8').digest('hex');
}

export function diffManifest(manifest, files) {
  const violations = [];
  if (!manifest || typeof manifest !== 'object' || !manifest.files) {
    return [{ kind: 'manifest-invalid', path: MANIFEST }];
  }
  if (manifest.tag !== `v${manifest.version}`) {
    violations.push({ kind: 'tag-version-mismatch', path: MANIFEST });
  }
  const actual = new Map(files.map((f) => [f.path, sha256(f.content)]));
  for (const path of Object.keys(manifest.files)) {
    if (!actual.has(path)) violations.push({ kind: 'missing', path });
    else if (actual.get(path) !== manifest.files[path]) violations.push({ kind: 'changed', path });
  }
  for (const path of actual.keys()) {
    if (!(path in manifest.files)) violations.push({ kind: 'extra', path });
  }
  return violations;
}

function main() {
  let manifest;
  try {
    manifest = JSON.parse(readFileSync(join(VENDOR_DIR, MANIFEST), 'utf8'));
  } catch {
    console.error('[contracts-vendor] manifest missing. Run scripts/sync-contracts.mjs first.');
    process.exitCode = 1;
    return;
  }
  const files = [];
  const walk = (dir, prefix) => {
    for (const name of readdirSync(dir)) {
      const full = join(dir, name);
      const rel = prefix ? `${prefix}/${name}` : name;
      if (statSync(full).isDirectory()) walk(full, rel);
      else if (rel !== MANIFEST) files.push({ path: rel, content: readFileSync(full, 'utf8') });
    }
  };
  try {
    walk(VENDOR_DIR, '');
  } catch {
    console.error('[contracts-vendor] vendor directory missing.');
    process.exitCode = 1;
    return;
  }
  const violations = diffManifest(manifest, files);
  if (violations.length > 0) {
    for (const v of violations) console.error(`[contracts-vendor] ${v.kind}: ${v.path}`);
    console.error('[contracts-vendor] generated tree — re-sync instead of editing it.');
    process.exitCode = 1;
    return;
  }
  console.log(
    `[contracts-vendor] OK — azib-contracts ${manifest.tag} (${manifest.commit}) · ` +
      `${files.length} file(s) verified.`,
  );
}

const invoked = String(process.argv[1] ?? '').replace(/\\/g, '/').endsWith('scripts/check-contracts-vendor.mjs');
if (invoked) main();
