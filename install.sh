#!/usr/bin/env bash
set -euo pipefail

# One-command installer for nguyenbaodanh/markdown-skills
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/nguyenbaodanh/markdown-skills/main/install.sh | bash
#   ./install.sh --target /path/to/new-project --name "My App"
#   ./install.sh --global    # Install global rules & skills into ~/.gemini/config/

REPO_URL="${MARKDOWN_SKILLS_REPO_URL:-https://github.com/nguyenbaodanh/markdown-skills.git}"
TARGET_DIR="$(pwd)"
PROJECT_NAME=""
INSTALL_GLOBAL=0
UPDATE_SKILLS_ONLY=0
FORCE_OVERWRITE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET_DIR="$2"
      shift 2
      ;;
    --name)
      PROJECT_NAME="$2"
      shift 2
      ;;
    --global)
      INSTALL_GLOBAL=1
      shift
      ;;
    --update-skills)
      UPDATE_SKILLS_ONLY=1
      shift
      ;;
    --force)
      FORCE_OVERWRITE=1
      shift
      ;;
    -h|--help)
      cat <<'EOF'
Usage: install.sh [options]
  --target <dir>    Target project directory (default: current working directory)
  --name <name>     Project display name replacing {{PROJECT_NAME}} (default: folder basename)
  --global          Install/update global Antigravity rules & skills into ~/.gemini/config/
  --update-skills   Refresh only .agents/skills, .agents/workflows, and scripts (keep AGENTS.md/HANDOFF.md)
  --force           Overwrite existing AGENTS.md / GEMINI.md / HANDOFF.md if already present
EOF
      exit 0
      ;;
    *)
      echo "[markdown-skills] Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

SOURCE_DIR=""
TEMP_CLONE=""

if [[ -n "$SCRIPT_DIR" && -d "$SCRIPT_DIR/rules" && -d "$SCRIPT_DIR/skills" ]]; then
  SOURCE_DIR="$SCRIPT_DIR"
else
  TEMP_CLONE="$(mktemp -d)"
  trap 'rm -rf "$TEMP_CLONE"' EXIT
  echo "[markdown-skills] Cloning $REPO_URL ..."
  git clone --depth 1 --quiet "$REPO_URL" "$TEMP_CLONE"
  SOURCE_DIR="$TEMP_CLONE"
fi

copy_template() {
  local src="$1"
  local dst="$2"
  local name="$3"
  mkdir -p "$(dirname "$dst")"
  if [[ -f "$dst" && "$FORCE_OVERWRITE" -ne 1 ]]; then
    echo "  [skip] $dst already exists (use --force to overwrite)"
    return
  fi
  if command -v node >/dev/null 2>&1; then
    node -e '
      const fs = require("node:fs");
      const content = fs.readFileSync(process.argv[1], "utf8").replaceAll("{{PROJECT_NAME}}", process.argv[3]);
      fs.writeFileSync(process.argv[2], content, "utf8");
    ' "$src" "$dst" "$name"
  else
    sed "s|{{PROJECT_NAME}}|$name|g" "$src" > "$dst"
  fi
  echo "  [ok]   $dst"
}

copy_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  echo "  [ok]   $dst"
}

if [[ "$INSTALL_GLOBAL" -eq 1 ]]; then
  GLOBAL_DIR="${HOME}/.gemini/config"
  echo "[markdown-skills] Installing Antigravity global config into $GLOBAL_DIR ..."
  mkdir -p "$GLOBAL_DIR/skills" "$GLOBAL_DIR/rules"
  if [[ "$UPDATE_SKILLS_ONLY" -ne 1 ]]; then
    copy_template "$SOURCE_DIR/rules/AGENTS.template.md" "$GLOBAL_DIR/AGENTS.md" "Global Workspace Default"
    copy_template "$SOURCE_DIR/rules/GEMINI.template.md" "$GLOBAL_DIR/GEMINI.md" "Global Workspace Default"
    copy_file "$SOURCE_DIR/rules/SECURITY_COMPLIANCE.md" "$GLOBAL_DIR/rules/SECURITY_COMPLIANCE.md"
    copy_file "$SOURCE_DIR/rules/UI_UX_DESIGN_SYSTEM.md" "$GLOBAL_DIR/rules/UI_UX_DESIGN_SYSTEM.md"
  fi
  for skill in n3on taste-skill unslop-anything project-governance agents-md frontend-design ui-ux-pro-max impeccable ui-visual-designer; do
    copy_file "$SOURCE_DIR/skills/$skill/SKILL.md" "$GLOBAL_DIR/skills/$skill/SKILL.md"
    if [[ -d "$SOURCE_DIR/skills/$skill/references" ]]; then
      for ref in "$SOURCE_DIR/skills/$skill/references/"*; do
        [[ -f "$ref" ]] && copy_file "$ref" "$GLOBAL_DIR/skills/$skill/references/$(basename "$ref")"
      done
    fi
  done
  echo "[markdown-skills] Global installation complete."
  exit 0
fi

mkdir -p "$TARGET_DIR"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
if [[ -z "$PROJECT_NAME" ]]; then
  PROJECT_NAME="$(basename "$TARGET_DIR")"
fi

if [[ "$UPDATE_SKILLS_ONLY" -eq 1 ]]; then
  echo "[markdown-skills] Updating skills & workflows in $TARGET_DIR (preserving AGENTS.md/HANDOFF.md) ..."
else
  echo "[markdown-skills] Installing governance & skills into $TARGET_DIR (project: $PROJECT_NAME) ..."
  copy_template "$SOURCE_DIR/rules/AGENTS.template.md" "$TARGET_DIR/AGENTS.md" "$PROJECT_NAME"
  copy_template "$SOURCE_DIR/rules/GEMINI.template.md" "$TARGET_DIR/GEMINI.md" "$PROJECT_NAME"
  copy_template "$SOURCE_DIR/rules/HANDOFF.template.md" "$TARGET_DIR/HANDOFF.md" "$PROJECT_NAME"
  copy_template "$SOURCE_DIR/presets/unslop-chart.template.md" "$TARGET_DIR/.unslop-anything/chart.md" "$PROJECT_NAME"
  copy_file "$SOURCE_DIR/rules/SECURITY_COMPLIANCE.md" "$TARGET_DIR/SECURITY_COMPLIANCE.md"
  copy_file "$SOURCE_DIR/rules/UI_UX_DESIGN_SYSTEM.md" "$TARGET_DIR/UI_UX_DESIGN_SYSTEM.md"
fi

for skill in n3on taste-skill unslop-anything project-governance agents-md frontend-design ui-ux-pro-max impeccable ui-visual-designer; do
  copy_file "$SOURCE_DIR/skills/$skill/SKILL.md" "$TARGET_DIR/.agents/skills/$skill/SKILL.md"
  if [[ -d "$SOURCE_DIR/skills/$skill/references" ]]; then
    for ref in "$SOURCE_DIR/skills/$skill/references/"*; do
      [[ -f "$ref" ]] && copy_file "$ref" "$TARGET_DIR/.agents/skills/$skill/references/$(basename "$ref")"
    done
  fi
done

copy_file "$SOURCE_DIR/workflows/plan.md" "$TARGET_DIR/.agents/workflows/plan.md"
copy_file "$SOURCE_DIR/workflows/code.md" "$TARGET_DIR/.agents/workflows/code.md"
copy_file "$SOURCE_DIR/scripts/audit-starter-hygiene.mjs" "$TARGET_DIR/scripts/audit-starter-hygiene.mjs"
copy_file "$SOURCE_DIR/scripts/update-skills.mjs" "$TARGET_DIR/scripts/update-skills.mjs"
chmod +x "$TARGET_DIR/scripts/audit-starter-hygiene.mjs" "$TARGET_DIR/scripts/update-skills.mjs"

echo ""
echo "[markdown-skills] Done! Next steps:"
echo "  1. Run starter hygiene check: node scripts/audit-starter-hygiene.mjs"
echo "  2. Update skills anytime:     node scripts/update-skills.mjs"
echo "  3. Run UI slop check:         npx unslop-anything@4.0.0 detect --fail-on noticeable src/"
