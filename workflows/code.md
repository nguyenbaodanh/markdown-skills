---
description: Run N3ON v3 scoped implementation with STEP 0 Preflight and Per-Step Gates
model: gemini-helium
---

Follow [N3ON v3](../skills/n3on/SKILL.md) in `/code` mode. On the Gemini route, use `gemini-helium` if configured, otherwise implement with the available model. On Codex or Dot, honor the Operator’s selected runner/model and permissions instead.

1. **STEP 0 — Mandatory Preflight (≤ 60s, before editing any file):**
   - Read `AGENTS.md`, `HANDOFF.md` (if present), and the approved Execution Blueprint from `/plan` (or the Operator's explicit scoped task).
   - For a transferred plan, reconcile the handoff packet (`HANDOFF.md#plan-handoff`) with this checkout. Do not repeat completed steps or start dependent ones when evidence or approval is missing.
   - Check `git status -s` and version/lockfile parity (if the project defines `version:check` / `version:sync`, auto-sync lockfile drift first).
   - Cross-check **100% of `TARGET_FILES` paths, imported helpers, and interfaces** in the Blueprint against real files on disk. If any path, symbol, or signature differs from the repo, reconcile the mapping explicitly before writing code.
2. **Execute Surgically in Micro-Steps (Per-Step Gate):**
   - Implement one atomic STEP at a time (target `≤ 4` files per STEP) completely — zero `TODO`, zero `...`, zero placeholder stubs, zero `any`/`@ts-ignore`, zero stray `console.log`, zero unrequested refactors, and strictly respect `OUT_OF_SCOPE`.
   - **Mandatory Per-Step Gate:** Immediately after finishing **each STEP**, run that step's targeted unit tests + fast type/hygiene check (`npm run verify:step` if defined, otherwise `npm run lint`) and confirm **exit `0`** before starting the next STEP. Never batch 6–8 steps before running type checks.
   - If a contract, type, or prerequisite is missing or contradicts the codebase, inspect the source and tests first; if still unresolved, pause dependent work, flag the blocker, and complete independent steps within scope.
3. **Final Release Gate (Run once after the final STEP):**
   - Run the project's full verification gate (`lint`, full unit/regression tests, audits, production build, and UI slop check where applicable).
   - If any check fails, diagnose root cause, fix in-scope issues, add a Law #19 guard (`1 Fix = 1 Guard`), and rerun.
4. **Return the Checkpoint:** Update the plan and `HANDOFF.md` as authorized using the same packet (`HANDOFF.md#plan-handoff`). Keep separate first-failure and retry evidence; report blocked or untested checks explicitly.
5. **Unified 4-Part Status Report:**
   1. **Files created or modified.**
   2. **Build & Type-check:** exact command and exit code.
   3. **Independent Checks:** unit tests and audit gates with real exit codes.
   4. **Live/Runtime Verification:** observed runtime/browser behavior, or explicitly state not verified live + shortest next step.
   - Close with `STATUS: DONE` | `STATUS: UNTESTED` | `STATUS: NEEDS INPUT`. Never `git commit` or `git push` without explicit Operator authorization.
