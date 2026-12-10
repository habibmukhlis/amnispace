#!/usr/bin/env node
// Optimization budget: total gzipped JS+CSS in dist must stay under BUDGET_BYTES.
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { gzipSync } from 'node:zlib';

const BUDGET_BYTES = 150 * 1024; // 150 KB gzipped JS+CSS
const distAssets = 'dist/assets';

let total = 0;
const rows = [];
for (const file of readdirSync(distAssets)) {
  if (!/\.(js|css)$/.test(file)) continue;
  const path = join(distAssets, file);
  const raw = readFileSync(path);
  const gz = gzipSync(raw).length;
  total += gz;
  rows.push(
    `${file}: ${(statSync(path).size / 1024).toFixed(1)} KB raw, ${(gz / 1024).toFixed(1)} KB gz`,
  );
}
console.log(rows.join('\n'));
console.log(
  `Total gzipped JS+CSS: ${(total / 1024).toFixed(1)} KB / budget ${(BUDGET_BYTES / 1024).toFixed(0)} KB`,
);
if (total > BUDGET_BYTES) {
  console.error('FAIL: bundle budget exceeded');
  process.exit(1);
}
console.log('PASS: within bundle budget');
