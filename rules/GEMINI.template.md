# GEMINI.md — Repository Entry & N3ON v3 Multi-Model Orchestration

Read and strictly enforce `AGENTS.md` (mandatory Single Source of Truth for all repository laws, security boundaries, and release gates) and `HANDOFF.md` (if present) before making any architectural decision or code change. Do not duplicate or diverge from `AGENTS.md`.

Follow [N3ON v3](.agents/skills/n3on/SKILL.md) for all command modes, including requests addressed to ASTR4. Use the model names below only where configured; otherwise perform the same roles with the available model.

## Two-Tier Orchestration (Neon + Helium)
- **`/plan` (`gemini-4-neon` — Coordinator / Principal Architect):**
  - Inspect repo state, align with `AGENTS.md`, and emit an executable **Execution Blueprint** containing: `ARCHITECTURE`, `TARGET_FILES`, `CONTRACTS`, `WORKER_TASKS`, and `VERIFICATION`.
  - Do NOT write full implementation code during `/plan`.
- **`/code` (`gemini-helium` — High-Speed Worker):**
  - Consume the approved Execution Blueprint (or explicit scoped task) and implement every specified file completely with zero `TODO`, zero placeholders, and zero unapproved refactors.
  - If a contract, schema, or dependency is missing from the Blueprint, check repository evidence, flag unresolved dependencies, and complete independent steps within scope.
- **Swarm / Subagent Policy:**
  - Keep planning and final review on the coordinator. Delegate independent tasks using structured `TARGET_FILES`, `CONTRACTS`, and `VERIFICATION` blocks.
  - Never delegate final verification of your own edits without inspecting real command exit codes.

## Mandatory Release Gate & Reporting
- Before declaring `STATUS: DONE`, run the project's full verification gate (`lint`, tests, audits, production build).
- Report every code change using the unified 4-part status format defined in `AGENTS.md` §0.
