# {{PROJECT_NAME}} — UI/UX Design Chart (Taste Skill v2.6 × Unslop-Anything v4.0)

> **Official Repository Standard:** Every UI screen, component, and refactor in `{{PROJECT_NAME}}` MUST follow the combined **Taste Skill v2.6** (`.agents/skills/taste-skill/SKILL.md`) and **Unslop-Anything v4.0** (`.agents/skills/unslop-anything/SKILL.md`) baseline documented here alongside `AGENTS.md` and `UI_UX_DESIGN_SYSTEM.md`.

## 1. Platform & Context
- **Product:** `{{PROJECT_NAME}}`
- **Target Viewports:** Responsive Web (`360px–1920px`) & Mobile (`360×800` / `390×844`, font scales `100% / 115% / 130%`).

## 2. Taste Calibration Dials
- **DESIGN_VARIANCE:** `4` (Structured, scannable layout — asymmetric only when functional).
- **MOTION_INTENSITY:** `3` (GPU-composited `transform`/`opacity` micro-transitions; zero decorative bouncing blobs; respects `prefers-reduced-motion`).
- **VISUAL_DENSITY:** `6` (Balanced breathing room inside cards, clear typographic hierarchy, hairline borders).

## 3. Anti-Slop Discipline
- **Color System:** Commit to a distinct brand palette + neutral Architectural Slate + semantic status colors (`emerald` success, `amber` warning, `rose` danger).
- **Banned Patterns:**
  - Zero `nested-cards` (multiple nested bordered/shadowed boxes).
  - Zero generic AI `slop-gradient` (indigo/purple/violet hero gradients & neon glow).
  - Zero decorative `status-dot` (`animate-ping` circles) where crisp icons or clear labels work better.
  - Zero `clickable-div` (always use `<button type="button">` or `<a>`).

## 4. Typography & Vietnamese Readability
- Use clean sans-serif (`Plus Jakarta Sans` / `Be Vietnam Pro`) + `tabular-nums` for UI text and numbers.
- **Never apply `font-mono` to Vietnamese prose or labels** — reserve monospace strictly for IDs, SKUs, codes, and hashes.
- Keep currency symbols (`₫`, `VND`, `$`) and compact count badges on a single line (`whitespace-nowrap shrink-0 tabular-nums`).
- Enforce `>= 44×44px` touch targets on mobile interactive controls.
