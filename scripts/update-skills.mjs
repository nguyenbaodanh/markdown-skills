#!/usr/bin/env node
/**
 * One-command project skill updater installed into consumer projects by `markdown-skills`.
 * Refreshes `.agents/skills/**`, `.agents/workflows/**`, and `scripts/audit-starter-hygiene.mjs`
 * from `nguyenbaodanh/markdown-skills@main` WITHOUT overwriting project-specific AGENTS.md/HANDOFF.md.
 *
 * Usage:
 *   node scripts/update-skills.mjs
 */

import fs from 'node:fs';
import path from 'node:path';

const REPO = process.env.MARKDOWN_SKILLS_REPO || 'nguyenbaodanh/markdown-skills';
const BRANCH = process.env.MARKDOWN_SKILLS_BRANCH || 'main';
const ROOT = process.cwd();

const FILES_TO_SYNC = [
  { remote: 'skills/n3on/SKILL.md', local: '.agents/skills/n3on/SKILL.md' },
  { remote: 'skills/taste-skill/SKILL.md', local: '.agents/skills/taste-skill/SKILL.md' },
  { remote: 'skills/unslop-anything/SKILL.md', local: '.agents/skills/unslop-anything/SKILL.md' },
  { remote: 'skills/project-governance/SKILL.md', local: '.agents/skills/project-governance/SKILL.md' },
  { remote: 'workflows/plan.md', local: '.agents/workflows/plan.md' },
  { remote: 'workflows/code.md', local: '.agents/workflows/code.md' },
  { remote: 'scripts/audit-starter-hygiene.mjs', local: 'scripts/audit-starter-hygiene.mjs' },
];

async function main() {
  let updated = 0;
  let unchanged = 0;

  for (const item of FILES_TO_SYNC) {
    const url = `https://raw.githubusercontent.com/${REPO}/${BRANCH}/${item.remote}`;
    const res = await fetch(url, { headers: { 'User-Agent': 'markdown-skills-updater/1.0' } });
    if (!res.ok) {
      throw new Error(`HTTP ${res.status} fetching ${url}`);
    }
    const nextContent = await res.text();
    const targetPath = path.join(ROOT, item.local);
    const prevContent = fs.existsSync(targetPath) ? fs.readFileSync(targetPath, 'utf8') : null;

    if (prevContent === nextContent) {
      unchanged += 1;
      continue;
    }

    fs.mkdirSync(path.dirname(targetPath), { recursive: true });
    fs.writeFileSync(targetPath, nextContent, 'utf8');
    updated += 1;
    console.log(`  [updated] ${item.local}`);
  }

  console.log(
    `[update-skills] Done from ${REPO}@${BRANCH}: ${updated} updated, ${unchanged} already up-to-date. (AGENTS.md & HANDOFF.md untouched)`
  );
}

main().catch(err => {
  console.error('[update-skills] Failed:', err instanceof Error ? err.message : err);
  process.exit(1);
});
