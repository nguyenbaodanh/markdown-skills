---
description: Run N3ON v3 scoped implementation and verification
model: gemini-helium
---

Follow [N3ON v3](../skills/n3on/SKILL.md) in `/code` mode. Use `gemini-helium` if configured, otherwise implement with the available model.

1. **Load Scope:** Read `AGENTS.md` and the latest approved **Execution Blueprint** from `/plan` (or the Operator's explicit scoped task).
2. **Execute Surgically:**
   - Implement all `TARGET_FILES` and `CONTRACTS` completely.
   - Zero `TODO`, zero `...`, zero placeholder stubs, zero `any`/`@ts-ignore`, zero stray `console.log`, zero unrequested refactors.
   - Pair every bug fix with a regression test or static guard (`1 Fix = 1 Guard`, Law #19).
   - If a contract, type, or prerequisite is missing or contradicts the codebase, check the source and tests first. If unresolved, pause the dependent work, report the blocker and finish independent steps within scope.
3. **Verify Real Behavior:**
   - Run every verification command listed in the Blueprint (`lint`, unit tests, hygiene audits, production build, and UI slop check if UI changed).
   - If any check fails, diagnose root cause, fix in-scope issues and rerun the checks. Report unrelated failures separately.
4. **Unified 4-Part Status Report:**
   1. **Files created or modified.**
   2. **Build & Type-check:** exact command and exit code.
   3. **Independent Checks:** unit tests and audit gates with real results.
   4. **Live/Runtime Verification:** observed runtime/browser behavior, or explicitly state not verified live + shortest next step.
   - Close with `STATUS: DONE` | `STATUS: UNTESTED` | `STATUS: NEEDS INPUT`.
