#!/usr/bin/env node
/**
 * Bidirectional Upstream Skill Sync & Fail-Closed Security Scanner
 * Checks official upstream GitHub repositories defined in `skills-sources.json`,
 * verifies SKILL.md integrity & blocks suspicious prompt-injection/exfiltration patterns.
 *
 * Usage:
 *   node scripts/sync-upstream.mjs --check        # Dry-run diff & safety check (default)
 *   node scripts/sync-upstream.mjs --apply        # Write safe upstream updates + update SHAs
 *   node scripts/sync-upstream.mjs --check --json # Machine-readable JSON report
 */

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';

const ROOT = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const SOURCES_PATH = path.join(ROOT, 'skills-sources.json');
const MAX_SKILL_BYTES = 64 * 1024;

const args = new Set(process.argv.slice(2));
const applyChanges = args.has('--apply');
const jsonOutput = args.has('--json');

const SUSPICIOUS_PATTERNS = [
  { id: 'PIPE_TO_SHELL', regex: /\b(?:curl|wget)\b[^\n|]*\|\s*(?:bash|sh|zsh)\b/i },
  { id: 'REVERSE_SHELL', regex: /\b(?:nc\s+-e|\/dev\/tcp\/|mkfifo\s+\/tmp)\b/i },
  { id: 'PROMPT_OVERRIDE', regex: /\bignore\s+(?:all\s+)?(?:previous|prior|system)\s+instructions\b/i },
  { id: 'SECRET_EXFIL', regex: /(?:~\/\.ssh\/|\/etc\/shadow|\/opt\/antigravity\/tokens)/i },
  { id: 'BASE64_SHELL_EXEC', regex: /base64\s+(?:-d|--decode)[^\n|]*\|\s*(?:bash|sh|node|python)/i },
];

function gitBlobSha(contentBuffer) {
  const header = Buffer.from(`blob ${contentBuffer.length}\0`, 'utf8');
  return crypto.createHash('sha1').update(header).update(contentBuffer).digest('hex');
}

function scanSkillSafety(content) {
  const flags = [];
  const byteSize = Buffer.byteLength(content, 'utf8');
  if (byteSize === 0 || byteSize > MAX_SKILL_BYTES) {
    flags.push(`INVALID_SIZE(${byteSize})`);
  }
  const hasFrontmatter =
    content.startsWith('---\n') &&
    content.indexOf('\n---\n', 4) > 4 &&
    /^name:\s*\S+/m.test(content.slice(0, content.indexOf('\n---\n', 4))) &&
    /^description:\s*\S+/m.test(content.slice(0, content.indexOf('\n---\n', 4)));
  if (!hasFrontmatter) {
    flags.push('MISSING_VALID_FRONTMATTER');
  }
  for (const rule of SUSPICIOUS_PATTERNS) {
    if (rule.regex.test(content)) {
      flags.push(rule.id);
    }
  }
  return flags;
}

async function fetchUpstreamSkill(upstream) {
  const apiEndpoint = `repos/${upstream.repo}/contents/${upstream.path}?ref=${upstream.branch}`;
  try {
    const rawJson = execFileSync('gh', ['api', apiEndpoint], {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    const parsed = JSON.parse(rawJson);
    const decoded = Buffer.from(String(parsed.content || '').replace(/\n/g, ''), 'base64').toString('utf8');
    return { sha: String(parsed.sha || ''), content: decoded, transport: 'gh-api' };
  } catch {
    const rawUrl = `https://raw.githubusercontent.com/${upstream.repo}/${upstream.branch}/${upstream.path}`;
    const res = await fetch(rawUrl, { headers: { 'User-Agent': 'markdown-skills-sync/1.0' } });
    if (!res.ok) {
      throw new Error(`HTTP ${res.status} fetching ${rawUrl}`);
    }
    const content = await res.text();
    const sha = gitBlobSha(Buffer.from(content, 'utf8'));
    return { sha, content, transport: 'https-raw' };
  }
}

async function main() {
  const manifest = JSON.parse(fs.readFileSync(SOURCES_PATH, 'utf8'));
  const results = [];
  let updatedCount = 0;
  let blockedCount = 0;

  for (const skill of manifest.skills || []) {
    if (!skill.upstream) {
      results.push({ id: skill.id, status: 'self_managed', updated: false, safetyFlags: [] });
      continue;
    }

    const localFullPath = path.join(ROOT, skill.localPath);
    const localContent = fs.existsSync(localFullPath) ? fs.readFileSync(localFullPath, 'utf8') : '';
    const localSha = gitBlobSha(Buffer.from(localContent, 'utf8'));

    try {
      const remote = await fetchUpstreamSkill(skill.upstream);
      const changed = remote.content !== localContent || remote.sha !== skill.upstream.lastSyncedSha;
      const safetyFlags = scanSkillSafety(remote.content);

      if (!changed) {
        results.push({
          id: skill.id,
          repo: skill.upstream.repo,
          status: 'up_to_date',
          sha: remote.sha,
          transport: remote.transport,
          updated: false,
          safetyFlags: [],
        });
        continue;
      }

      if (safetyFlags.length > 0) {
        blockedCount += 1;
        results.push({
          id: skill.id,
          repo: skill.upstream.repo,
          status: 'blocked_safety',
          localSha,
          remoteSha: remote.sha,
          transport: remote.transport,
          updated: false,
          safetyFlags,
        });
        continue;
      }

      if (applyChanges) {
        fs.mkdirSync(path.dirname(localFullPath), { recursive: true });
        fs.writeFileSync(localFullPath, remote.content, 'utf8');
        skill.upstream.lastSyncedSha = remote.sha;
        updatedCount += 1;
      }

      results.push({
        id: skill.id,
        repo: skill.upstream.repo,
        status: applyChanges ? 'updated' : 'update_available',
        localSha,
        remoteSha: remote.sha,
        transport: remote.transport,
        updated: applyChanges,
        safetyFlags: [],
      });
    } catch (err) {
      results.push({
        id: skill.id,
        repo: skill.upstream.repo,
        status: 'error',
        error: err instanceof Error ? err.message : String(err),
        updated: false,
        safetyFlags: [],
      });
    }
  }

  if (applyChanges && updatedCount > 0) {
    fs.writeFileSync(SOURCES_PATH, `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
  }

  if (jsonOutput) {
    console.log(JSON.stringify({ applyChanges, updatedCount, blockedCount, results }, null, 2));
  } else {
    for (const r of results) {
      const detail =
        r.status === 'blocked_safety'
          ? `BLOCKED (${r.safetyFlags.join(', ')})`
          : r.status === 'error'
          ? `ERROR (${r.error})`
          : r.remoteSha
          ? `${r.status} (${r.localSha?.slice(0, 7)} -> ${r.remoteSha.slice(0, 7)})`
          : `${r.status}${r.sha ? ` (${r.sha.slice(0, 7)})` : ''}`;
      console.log(`[sync-upstream] ${r.id.padEnd(20)} ${detail}`);
    }
  }

  if (blockedCount > 0) {
    process.exit(2);
  }
}

main().catch(err => {
  console.error('[sync-upstream] Fatal error:', err);
  process.exit(1);
});
