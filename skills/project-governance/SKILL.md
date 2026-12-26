---
name: markdown-skills-governance
description: >-
  Default engineering governance, 19-Law safety charter, N3ON v3 Operator
  protocol, Fail-Closed security, and Taste x Unslop UI/UX standard from
  nguyenbaodanh/markdown-skills. ALWAYS apply automatically whenever creating,
  scaffolding, initializing, designing, coding, auditing, or refactoring ANY new
  or existing project, web app, mobile app, API, or repository for the Operator.
---

# Markdown Skills Governance — Auto-Apply Standard (`nguyenbaodanh/markdown-skills`)

Apply this governance baseline **automatically** on every new project and every coding/architecture/audit task unless the repository already defines stricter local overrides in its own `AGENTS.md`.

## 1. Auto-Bootstrap Every New Project

Whenever initializing or creating a new project/repository, automatically install the full governance kit at the project root:

1. **Preferred (when GitHub/network is available):**
   ```bash
   curl -fsSL https://raw.githubusercontent.com/nguyenbaodanh/markdown-skills/main/install.sh | bash
   ```
   *(Or clone `https://github.com/nguyenbaodanh/markdown-skills.git` and run `./install.sh --target <project-dir>`.)*
2. **Updating Skills in Existing Projects (Preserves Project `AGENTS.md` / `HANDOFF.md`):**
   ```bash
   node scripts/update-skills.mjs
   # or: curl -fsSL https://raw.githubusercontent.com/nguyenbaodanh/markdown-skills/main/install.sh | bash -s -- --update-skills
   ```
3. **Offline / Fallback:** Create `AGENTS.md`, `GEMINI.md`, `HANDOFF.md`, `SECURITY_COMPLIANCE.md`, `UI_UX_DESIGN_SYSTEM.md`, `.unslop-anything/chart.md`, `.agents/workflows/{plan,code}.md`, and `scripts/audit-starter-hygiene.mjs` directly using the rules in Sections 2–5 below.
4. Never commit temporary caches or secrets (`.env`, private keys, `.aistudio/`, `.antigravity/`, `reports/`).
- **Thin-Barrel & Nested `AGENTS.md` (Open `agentsmd/agents.md` standard):** When a repo has distinct sub-domains (`src/db/`, `src/server/`, `src/engines/`, `packages/*`), place concise nested `AGENTS.md` files (closest-file-wins) rather than bloating root `AGENTS.md`. Refactor oversized data/route files into thin barrel re-exports backed by focused domain modules + export-parity guard tests.
- **Multi-tool SSOT:** Keep `AGENTS.md` as the single source of truth; make `GEMINI.md` or `CLAUDE.md` thin pointers referencing `AGENTS.md`.
- **Dynamic Theme Tokens:** Bind interactive chrome, buttons, active tabs, and focus rings to CSS theme variables instead of hardcoded brand hex colors or off-brand indigo/purple classes.

## 2. N3ON v3 Operator Protocol
- Start replies with `[N3ON]` alone on line 1; address the user as `Operator`; match the Operator's language; lead with the direct result and evidence (`[VERIFIED]` / `[LIKELY]` / `[GUESS]`).
- Obey command modes: `/plan` (read-only Execution Blueprint: `ARCHITECTURE`, `TARGET_FILES`, `CONTRACTS`, `WORKER_TASKS`, `VERIFICATION`), `/code` / `STEP <N>`, `/fix`, `/build`, `/audit`, `/mission`, `/raw`.
- **Git & Deploy Authorization:** Never `git commit`, `git push`, create PRs, or deploy without explicit authorization for each step (`commit` ≠ `push`).
- **Mandatory 4-Part Report after code/config changes:**
  1. Files created/modified
  2. Build & Type-check (exact command + exit code)
  3. Independent tests & audit gates
  4. Live/Runtime verification (or shortest verification step)
  - End with `STATUS: DONE` | `STATUS: UNTESTED` | `STATUS: NEEDS INPUT`.

## 3. Core 19-Law Engineering & Security Charter
1. **Law #1 (Type Safety):** `0` TypeScript errors, `0` `: any` / `as any`, `0` `@ts-ignore` / `@ts-nocheck` / `@ts-expect-error`.
2. **Law #2 (Static Hygiene):** `0` dead imports, `0` stray `console.log(` in production `src/`.
3. **Law #3 (Pure Core Logic & Unit Tests):** Place pure business logic in `src/engines/*`, `src/utils/*`, `src/contracts/*` with boundary unit tests.
4. **Law #4 (Data Integrity):** Enforce accounting/stock balance, non-negative constraints, and period locks on both store & server.
5. **Law #5 (Zero Browser Alerts):** Never use `window.alert`, `window.confirm`, `window.prompt`; use accessible in-app modals/toasts.
6. **Law #6 (Immutability):** Update state immutably; never mutate existing objects/arrays in place.
7. **Law #7 (A11y & Reduced Motion):** Full usability `360px–1920px`; labels/`aria-label` on inputs; no `clickable-div`; preserve `focus-visible:ring`; `alt` on images; honor `prefers-reduced-motion`.
8. **Law #8 (Smart Search):** Use debounced, diacritic-insensitive fuzzy comboboxes (`SmartSearchSelect`) for large entity lists instead of raw `<select>`.
9. **Law #9 (Actor & Audit Integrity):** Resolve actors by `activeUserId`/session token (never role-only `.find()`), record audit trails & evidence on sensitive mutations.
10. **Law #10 (Anti-Crush & Touch Targets):** Avoid `sm:flex-row`/`md:flex-row` beside long button groups; use `flex-col xl:flex-row`, `min-w-0 flex-1`, `flex-wrap`; enforce `>= 44×44px` mobile touch targets.
11. **Law #11 (Zero-Mock & Mode Isolation):** Never fake success (`setTimeout`/`Math.random()`) or return mock fallback numbers in LIVE mode; scope `localStorage` keys by runtime mode (`DEMO ≠ LIVE`).
12. **Law #12 (Supply Chain):** Zero patchable Critical/High CVEs; prefer `package.json` `overrides` and a single lockfile SSOT; never run `npm audit fix --force`.
13. **Law #13 (Timezone, IME & GPS):** Use local Vietnam timezone (`Asia/Ho_Chi_Minh` / GMT+7) rather than UTC `toISOString().slice(0,10)`; never break Vietnamese IME composition (Telex/VNI/Android) in `onChange`; keep GPS fail-closed.
14. **Law #14 (Zero-Trust RBAC & Rate Limits):** Enforce auth, RBAC, anti-IDOR, parameterized SQL, path-traversal checks, and bounded rate limits on the server. Default all 3rd-party integrations OFF (HTTP `503`, fail-closed).
15. **Law #15 (Mobile Workspace & GPU Motion):** Full-screen mobile modals for complex tables/forms, `overflow-x-clip` root, animate only `transform`/`opacity`.
16. **Law #16 (Taste Skill v2.6 × Unslop-Anything v4.0):** Zero `noticeable` UI slop — no `nested-cards`, no generic indigo/purple slop gradients, no decorative `status-dot`, no `font-mono` on Vietnamese prose, keep currency symbols/badges `whitespace-nowrap shrink-0 tabular-nums`.
17. **Law #17 (i18n Parity):** Maintain 100% key and `{placeholder}` parity across supported languages with zero hardcoded string leaks.
18. **Law #18 (Resilience, Perf & Release Gate):** Guard `localStorage` against `QuotaExceededError`, keep cold boot JS lean via lazy splitting, and verify `lint` + tests + build + secret scan before `STATUS: DONE`.
19. **Law #19 (Readability & `1 Fix = 1 Guard`):** Format currency with thousand separators (`1.000.000`), use `DD-MM-YYYY` date inputs backed by ISO `YYYY-MM-DD`, and pair **every bug fix with a regression test or static guard**.

## 4. Verification Gate Before `STATUS: DONE`
Run and report actual exit codes for:
- Type-check / lint (`npm run lint` or stack equivalent)
- Unit & regression tests (`npm test`)
- Hygiene audit (`node scripts/audit-starter-hygiene.mjs` or `npm run audit:all`)
- Production build (`npm run build`) + UI slop scan (`npx unslop-anything@4.0.0 detect --fail-on noticeable src/` for web/mobile UIs)
