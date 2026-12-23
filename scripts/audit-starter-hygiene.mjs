#!/usr/bin/env node
/**
 * Zero-dependency starter code hygiene & governance audit script
 * From `nguyenbaodanh/markdown-skills` (Laws #1, #2, #5, #11, #19).
 *
 * Usage:
 *   node scripts/audit-starter-hygiene.mjs
 */

import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const SRC_DIR = path.join(ROOT, 'src');

const REQUIRED_GOVERNANCE_FILES = ['AGENTS.md', 'GEMINI.md'];
const SOURCE_EXTENSIONS = new Set(['.ts', '.tsx', '.js', '.jsx', '.mjs', '.cjs']);
const IGNORED_DIRS = new Set(['node_modules', 'dist', 'build', '.git', '.next', 'coverage', 'reports']);

const RULES = [
  {
    id: 'LAW-1-ANY',
    label: 'Law #1: Forbidden `: any` or `as any`',
    regex: /(?::\s*any\b|\bas\s+any\b)/,
  },
  {
    id: 'LAW-1-TS-DIRECTIVE',
    label: 'Law #1: Forbidden @ts-ignore / @ts-nocheck / @ts-expect-error',
    regex: /@ts-(?:ignore|nocheck|expect-error)\b/,
  },
  {
    id: 'LAW-2-CONSOLE-LOG',
    label: 'Law #2: Stray console.log() in production src/',
    regex: /\bconsole\.log\s*\(/,
  },
  {
    id: 'LAW-5-BROWSER-ALERT',
    label: 'Law #5: Forbidden window.alert / confirm / prompt',
    regex: /\bwindow\.(?:alert|confirm|prompt)\s*\(/,
  },
  {
    id: 'LAW-11-UNSAFE-EVAL',
    label: 'Security Blacklist: Forbidden eval() / new Function() / dangerouslySetInnerHTML',
    regex: /\b(?:eval\s*\(|new\s+Function\s*\(|dangerouslySetInnerHTML\b)/,
  },
];

function isTestFile(relPath) {
  return /\.(?:test|spec|vitest)\.[cm]?[jt]sx?$/.test(relPath) || relPath.includes('__tests__/');
}

function walkFiles(dir, out = []) {
  if (!fs.existsSync(dir)) return out;
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (IGNORED_DIRS.has(entry.name)) continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walkFiles(full, out);
    } else if (SOURCE_EXTENSIONS.has(path.extname(entry.name))) {
      out.push(full);
    }
  }
  return out;
}

const failures = [];

for (const file of REQUIRED_GOVERNANCE_FILES) {
  if (!fs.existsSync(path.join(ROOT, file))) {
    failures.push(`[GOVERNANCE] Missing required SSOT file: ${file}`);
  }
}

const files = walkFiles(SRC_DIR);
for (const filePath of files) {
  const relPath = path.relative(ROOT, filePath).replace(/\\/g, '/');
  if (isTestFile(relPath)) continue;
  const lines = fs.readFileSync(filePath, 'utf8').split(/\r?\n/);
  lines.forEach((line, index) => {
    const trimmed = line.trim();
    if (trimmed.startsWith('//') || trimmed.startsWith('*')) return;
    for (const rule of RULES) {
      if (rule.regex.test(line)) {
        failures.push(`[${rule.id}] ${relPath}:${index + 1} — ${rule.label}`);
      }
    }
  });
}

if (failures.length > 0) {
  console.error(`[audit-starter-hygiene] FAIL (${failures.length} violation(s)):`);
  for (const msg of failures.slice(0, 50)) {
    console.error(`  - ${msg}`);
  }
  if (failures.length > 50) {
    console.error(`  ... and ${failures.length - 50} more.`);
  }
  process.exit(1);
}

console.log(`[audit-starter-hygiene] PASS: ${files.length} source file(s) clean & governance SSOT verified.`);
