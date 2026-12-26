---
name: agents-md
description: >-
  Guides coding agents to follow, scaffold, audit, migrate, and maintain
  repository AGENTS.md instruction files using the open agents.md standard
  (https://github.com/agentsmd/agents.md). Use when creating or updating
  AGENTS.md, setting up a new project or monorepo package without agent docs,
  changing build/test/lint commands or CI workflows, migrating AGENT.md or
  CLAUDE.md to AGENTS.md, or configuring coding tools (Aider, Gemini CLI) to
  read AGENTS.md.
---

# AGENTS.md — Open Project Guidance Format

Standardizes `AGENTS.md` ("README for agents") across every project: a predictable, plain-Markdown place for build, test, architecture, and convention instructions that complement human-focused `README.md`.

Source specification: https://agents.md/ (`agentsmd/agents.md`, stewarded by the Agentic AI Foundation under the Linux Foundation).

## 1. Reading & Precedence Rules (Every Project)

When operating inside any repository:

1. Check for `AGENTS.md` at the repo root and along the path from the edited file's directory up to the root.
2. **Closest file wins**: a nested `packages/<pkg>/AGENTS.md` overrides conflicting root defaults for files inside that package.
3. **Explicit user prompts override everything** (including `AGENTS.md`).
4. Treat `AGENTS.md` as living instructions: if it lists test/lint/typecheck commands, execute the relevant checks and fix failures before finishing.

## 2. Creating or Updating `AGENTS.md`

### Step 1: Inspect Real Repo Evidence First

Never invent commands, paths, or conventions. Read before writing:

- **Package manager & lockfiles**: `package.json`, `pnpm-lock.yaml`, `bun.lock`, `package-lock.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`.
- **Exact commands & CI**: `scripts` in manifests, `Makefile`, `justfile`, `.github/workflows/*.yml`.
- **Existing docs & policies**: `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, `docs/`, `ARCHITECTURE*.md`, `HANDOFF.md`, existing `CLAUDE.md` / `AGENT.md` / `.cursorrules`.
- **Directory layout & conventions**: test locations, codegen scripts, monorepo boundaries, generated/legacy paths to avoid.

### Step 2: Choose Scope (Root vs. Nested)

- **Root `AGENTS.md`**: repo-wide defaults, primary commands, links to authoritative docs.
- **Nested `AGENTS.md`**: create inside a subproject/package **only** when its commands, stack, or rules differ from root. Never duplicate root instructions.

### Step 3: Write Concise, Reference-Backed Markdown

- **No required fields**: standard Markdown with whatever headings fit the repo.
- Target **under ~80 lines** for a typical project (more only for strict governance repos); link to existing docs with repo-relative paths instead of copying them.
- Prefer tables and one-rule-per-bullet lists over prose paragraphs.
- Put exact, copy-pasteable commands in backticks; prefer file-scoped test/lint commands alongside full verification gates when both exist.
- Include only non-obvious facts agents cannot infer from reading a config file (e.g., "use `npm run dev`, not `npm run build`, during interactive edits so HMR stays intact").

### Recommended Core Sections

Include only sections that add real value:

1. **Project Overview & Layout** — 1–2 lines on stack/architecture + key folders.
2. **Setup & Dev Commands** — install, dev server, required env setup (never secrets).
3. **Testing & Verification** — exact single-file and full test/lint/typecheck/build commands, plus CI location.
4. **Code Style & Gotchas** — strict rules, generated files not to edit by hand, legacy areas to avoid.
5. **Security & Boundaries** — safe defaults, auth/RBAC rules, paths/actions requiring confirmation.
6. **PR / Commit Conventions** — title format, required checks before committing.
7. **External References** — table mapping topic -> exact repo-relative file path.

### Step 4: Verify Every Claim

Before finishing an `AGENTS.md` edit:

- Confirm every referenced file path exists in the repo.
- Confirm every listed script/command exists in the manifest, `Makefile`, or CI config (and run a safe check if appropriate).
- Ensure no secrets, API keys, tokens, or fabricated placeholders remain.
- Keep `README.md` focused on humans; do not dump agent boilerplate into `README.md`.

## 3. Anti-Patterns to Avoid

- Welcome prose, fluff, or generic slogans ("write clean code", "follow best practices").
- Duplicating full linter/tsconfig rules or copying whole sections from `README.md` / `CONTRIBUTING.md`.
- Maintaining divergent copies of `AGENTS.md` and `CLAUDE.md` / `AGENT.md` — keep `AGENTS.md` as the single source of truth and symlink if needed.
- Vague pointers ("see docs") instead of exact paths (`docs/architecture.md`).
- Unverified commands or stale instructions left after scripts/folders change.

## 4. Migration, Symlinks & Tool Configs

For official template snippets, monorepo examples, migrating `AGENT.md`/`CLAUDE.md` via symlinks, and configuring Aider or Gemini CLI to read `AGENTS.md`, read [references/tool-configs.md](./references/tool-configs.md).
