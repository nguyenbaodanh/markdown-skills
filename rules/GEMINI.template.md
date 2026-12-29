# GEMINI.md — Repository Entry & N3ON v3 Multi-Model Orchestration

Read and strictly enforce `AGENTS.md` (mandatory Single Source of Truth for all repository laws, security boundaries, and release gates) and `HANDOFF.md` (if present) before making any architectural decision or code change. Do not duplicate or diverge from `AGENTS.md`.

Follow [N3ON v3](.agents/skills/n3on/SKILL.md) for all command modes, including requests addressed to ASTR4. Use the model names below only where configured; otherwise perform the same roles with the available model.

## Two-Tier Orchestration (Neon + Helium · AI Studio ↔ Antigravity)
- **`/plan` (`gemini-4-neon` — Coordinator / Principal Architect):**
  - Verify real paths, types, and exported symbols on disk before emitting an executable **Execution Blueprint** containing: `ARCHITECTURE`, `TARGET_FILES`, `OUT_OF_SCOPE`, `CONTRACTS`, `WORKER_TASKS` (`<= 4` files/STEP with per-step verification), and `VERIFICATION`.
  - Do NOT write full implementation code, edit `> 4` files in one turn, touch lockfiles (`package-lock.json`), or run heavy suites (`verify:full`, `verify:local`, `verify:release`, `audit:all`, `npm test`, `test:unit`, `test:firestore`, `build:prod`) inside `/plan` or AI Studio browser sandboxes. Split large plans into **PHASE → STEP** (`<= 4` files/STEP).
- **`/code` (`gemini-helium` — High-Speed Worker on Antigravity/Local VM):**
  - Run **`STEP 0 Preflight`** first (git/version parity + cross-check 100% of Blueprint paths/types/exports against real files on disk).
  - Execute one atomic STEP at a time with zero `TODO`, zero placeholders, and zero unapproved refactors; run targeted tests + fast per-step gate (`verify:step` / `lint`, exit `0`) after **every STEP** before advancing.
  - If a contract, schema, or dependency contradicts the codebase, inspect repository evidence, reconcile or flag unresolved blockers, and complete independent steps within scope.
- **Swarm / Subagent Policy:**
  - Keep planning and final review on the coordinator. Delegate independent tasks using structured `TARGET_FILES`, `CONTRACTS`, and `VERIFICATION` blocks.
  - Never delegate final verification of your own edits without inspecting real command exit codes.

## Mandatory Release Gate & Reporting
- Run the per-step gate (`verify:step` / `lint`) after each STEP and the project's full verification gate (`lint`, tests, audits, production build) once after the final STEP before declaring `STATUS: DONE`.
- Report every code change using the unified 4-part status format defined in `AGENTS.md` §0.
