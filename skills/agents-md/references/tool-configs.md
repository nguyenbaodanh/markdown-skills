# AGENTS.md — Templates, Migration & Tool Configurations

Source: official `agentsmd/agents.md` repository (https://agents.md/).

## Minimal Template

```markdown
# AGENTS.md

## Project Overview
- <1-line summary of stack and key directories>

## Dev Environment & Commands
| Task | Command |
| --- | --- |
| Install | `<exact install command>` |
| Dev server | `<exact dev command>` |
| Single test | `<exact file-scoped test command>` |
| Full test | `<exact full test command>` |
| Lint / Typecheck | `<exact lint/typecheck command>` |

## Conventions & Gotchas
- <Non-obvious rule or trap, one per bullet>
- Generated files: regenerate with `<command>`; do not edit manually.

## Testing & Verification
- CI definition: `.github/workflows/<file>.yml`
- Run relevant tests and type checks before finishing.

## External References
| Topic | Path |
| --- | --- |
| Architecture | `<path>` |
| Security | `<path>` |
```

## Official Sample (Monorepo / Vite + Vitest)

From `agentsmd/agents.md` `README.md`:

```markdown
# Sample AGENTS.md file

## Dev environment tips
- Use `pnpm dlx turbo run where <project_name>` to jump to a package instead of scanning with `ls`.
- Run `pnpm install --filter <project_name>` to add the package to your workspace so Vite, ESLint, and TypeScript can see it.
- Use `pnpm create vite@latest <project_name> -- --template react-ts` to spin up a new React + Vite package with TypeScript checks ready.
- Check the name field inside each package's package.json to confirm the right name—skip the top-level one.

## Testing instructions
- Find the CI plan in the .github/workflows folder.
- Run `pnpm turbo run test --filter <project_name>` to run every check defined for that package.
- From the package root you can just call `pnpm test`. The commit should pass all tests before you merge.
- To focus on one step, add the Vitest pattern: `pnpm vitest run -t "<test name>"`.
- Fix any test or type errors until the whole suite is green.
- After moving files or changing imports, run `pnpm lint --filter <project_name>` to be sure ESLint and TypeScript rules still pass.
- Add or update tests for the code you change, even if nobody asked.

## PR instructions
- Title format: [<project_name>] <Title>
- Always run `pnpm lint` and `pnpm test` before committing.
```

## Migrating Legacy Agent Files (Single Source of Truth)

Rename existing files to `AGENTS.md` and link legacy names instead of duplicating content:

**macOS / Linux:**
```bash
mv AGENT.md AGENTS.md && ln -s AGENTS.md AGENT.md
# If Claude Code expects CLAUDE.md:
ln -s AGENTS.md CLAUDE.md
```

**Windows (PowerShell — symlink or hardlink, no duplicate maintenance):**
```powershell
Rename-Item AGENT.md AGENTS.md
# Hardlink works without Developer Mode/Admin on the same NTFS volume:
New-Item -ItemType HardLink -Path CLAUDE.md -Target AGENTS.md
```

(Or add `@AGENTS.md` in `CLAUDE.md` if symlinks/hardlinks are undesirable in git on mixed OS teams.)

## Tool Configuration Snippets

### Aider (`.aider.conf.yml`)
```yaml
read: AGENTS.md
```

### Gemini CLI (`.gemini/settings.json`)
```json
{
  "context": {
    "fileName": "AGENTS.md"
  }
}
```

### Antigravity
- Automatically discovers `AGENTS.md` and `GEMINI.md` hierarchically from the working directory up to the repository root (no extra config required).
- Per-file rule cap: `24,000` bytes (`24 KB`). Keep `AGENTS.md` compact and link out to detailed docs via repo-relative paths.

### ChatGPT / Codex
- Codex natively discovers `AGENTS.md` hierarchically along the directory tree from the repo root to the working directory.
- A chat session without checkout access can only review a plan handoff packet (`HANDOFF.md#plan-handoff`), never claim disk verification, edits, or test runs.
- For execution, point an authorized Codex task at the exact repo, branch, and patch; require it to confirm the revision and `STEP` before editing and return the diff plus real exit codes.

### Dot
- Explicitly state whether the task requires a connected device or can run on Dot cloud.
- Before relying on Dot cloud, verify checkout presence, local changes, required toolchain, and Git CLI transport; connector access is not proof of CLI `pull`/`push`.
- Keep native delegation separate from launching a distinct Work/Codex task; do not silently switch the authorized model, environment, quota, or billing path. One owner integrates shared files and runs gates on the combined diff.
