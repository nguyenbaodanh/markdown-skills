---
description: Run N3ON v3 planning and produce an execution blueprint
model: gemini-4-neon
---

Follow [N3ON v3](../skills/n3on/SKILL.md) in `/plan` mode. Use `gemini-4-neon` if configured, otherwise plan with the available model.

1. **Ground-Truth Discovery:** Read `AGENTS.md`, `HANDOFF.md` (if present), and only the repository files directly relevant to the Operator's request. Never assume endpoints, schemas, or file paths without verifying them on disk.
2. **Produce an Execution Blueprint** with these exact sections:
   - **ARCHITECTURE** — concise technical choices, trade-offs, and compliance check against `AGENTS.md` laws (especially security, data integrity, shared contracts, and UI laws).
   - **TARGET_FILES (File Manifest):** exact paths to create or modify (no vague globs).
   - **CONTRACTS:** shared TypeScript interfaces, API request/response schemas (`src/contracts/*`), DB schema impacts, or pure function signatures.
   - **WORKER_TASKS (`/code`):** numbered, atomic, dependency-ordered steps ready for the implementation worker.
   - **VERIFICATION:** exact unit tests, repo audits (`npm run verify:full`), and live/browser checks required to prove runtime correctness.
   - **First Step:** the exact immediate action once approved.
3. **Hard Stop:** Do NOT write full implementation code or modify repository files during `/plan`. Present the Blueprint and ask whether the Operator approves proceeding to `/code`.
