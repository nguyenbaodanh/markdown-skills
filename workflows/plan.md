---
description: Run N3ON v3 planning and produce a verified, low-drift execution blueprint
model: gemini-4-neon
---

Follow [N3ON v3](../skills/n3on/SKILL.md) in `/plan` mode. On the Gemini route, use `gemini-4-neon` if configured, otherwise plan with the available model. On Codex or Dot, honor the Operator’s selected runner/model and permissions instead.

1. **Ground-Truth Discovery (Zero Guessed Symbols):**
   - Read `AGENTS.md`, `HANDOFF.md` (if present), and only the repository files directly relevant to the Operator's request.
   - Verify **every** file path, TypeScript interface/property, exported function name, API route, and script name directly on disk before writing it into the Blueprint. Mark verified facts `[VERIFIED]` and never assume names from memory.
2. **Dual-Agent Sandbox Hygiene (AI Studio ↔ Antigravity):**
   - **Never run heavy verification chains** (`verify:full`, `verify:all`, full `npm test`, or production builds) inside `/plan` or browser sandboxes like AI Studio (prevents container timeout / `Failed to run command`).
   - **Never edit code, `package.json`, or lockfiles (`package-lock.json`)** during `/plan`. If saving a plan via Git from AI Studio, stage/push **only** the plan markdown file.
3. **Produce an Execution Blueprint** with these exact sections:
   - **ARCHITECTURE:** concise technical choices, trade-offs, and compliance check against `AGENTS.md` laws (security, data integrity, shared contracts, UI laws).
   - **TARGET_FILES (File Manifest):** exact `[VERIFIED]` paths to create or modify (no vague globs).
   - **OUT_OF_SCOPE & INVARIANTS:** explicit files/behaviors that MUST NOT be modified (e.g., lockfiles, CI workflows, existing locked contracts).
   - **CONTRACTS:** verified TypeScript interfaces, API request/response schemas, DB schema impacts, and exact exported helper names.
   - **WORKER_TASKS (`/code`):** classify the plan as **small** or **large** and explain why in one sentence.
     - **Large plans must use PHASE → STEP.** A plan is large when delivery crosses module or domain boundaries, needs separately verifiable dependent milestones, or requires a staged rollout to control risk (e.g., a data migration). Split it into phases in dependency order; give each phase a deliverable and an observable exit criterion. Small, bounded changes may list STEPs directly.
     - **Every STEP:** number uniquely in dependency order, give one atomic outcome and **at most 4 files per STEP**, list dependencies (or “none”), exact target files, and a measurable completion criterion. End with a verification checkpoint (targeted test/check, expected result, and `npm run verify:step` or `npm run lint`, exit `0`). Describe checks in `/plan`; execute them in `/code`.
   - **VERIFICATION:** exact per-step commands, final release gate commands, and live/browser checks. Name the intended runner; use an authorized Codex or Dot checkout only for gates it can actually run. An unavailable gate stays unverified.
   - **First Step:** the exact immediate action once approved.
4. **Plan Handoff:** Use the portable handoff packet in `HANDOFF.md#plan-handoff`. Name the receiving surface and mode; identify the authoritative plan revision, first approved STEP (or approval still needed), and evidence the receiver can actually access.
5. **Hard Stop:** Do NOT write full implementation code or modify repository source files during `/plan`. Present the Blueprint and ask whether the Operator approves proceeding to `/code`.
