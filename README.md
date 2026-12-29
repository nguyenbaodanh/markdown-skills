# markdown-skills

Bộ chuẩn **Markdown Governance, 19 Luật Kỹ Thuật & Bảo Mật, Giao Thức N3ON v3, Fail-Closed Security (`/ship-check`) và UI/UX Taste Skill v2.6 × Unslop-Anything v4.0** có thể cài đặt 1 lệnh cho mọi dự án mới và tự động áp dụng trên Google Antigravity.

## 1. Cấu trúc kho chuẩn

```text
markdown-skills/
├── install.sh                         # Bộ cài 1 lệnh cho macOS / Linux / WSL / Cloud VM
├── install.ps1                        # Bộ cài 1 lệnh cho Windows PowerShell
├── rules/
│   ├── AGENTS.template.md             # SSOT quản trị Agent & 19 Luật cốt lõi
│   ├── GEMINI.template.md             # Điểm vào Antigravity / Gemini (Neon + Helium)
│   ├── SECURITY_COMPLIANCE.md         # Zero-Trust RBAC, Default-OFF Fail-Closed & 12 điểm /ship-check
│   ├── UI_UX_DESIGN_SYSTEM.md         # Taste Skill v2.6 × Unslop-Anything v4.0 + Tiếng Việt IME/Mobile
│   └── HANDOFF.template.md            # Mẫu bàn giao liên phiên (0 secret)
├── skills/
│   ├── project-governance/SKILL.md    # Skill tổng tự động áp dụng & bootstrap dự án mới trên Antigravity
│   ├── agents-md/SKILL.md             # Chuẩn mở agentsmd/agents.md (root + nested closest-file-wins)
│   ├── n3on/SKILL.md                  # Giao thức N3ON v3 (/plan, /code, /fix, /audit, báo cáo 4 mục)
│   ├── taste-skill/SKILL.md           # Taste Skill v2.6
│   ├── unslop-anything/SKILL.md       # Unslop-Anything v4.0
│   ├── frontend-design/SKILL.md       # Anthropic Frontend Design (distinctive UI & typography)
│   ├── ui-ux-pro-max/SKILL.md         # UI/UX Pro Max (palettes, font pairings, 23 stacks)
│   ├── impeccable/SKILL.md            # Impeccable (design critique, polish, audit & craft-floor)
│   └── ui-visual-designer/SKILL.md    # AI Studio ↔ Antigravity token-bound visual/SVG/WebP pipeline
├── workflows/
│   ├── plan.md                        # Luồng /plan (Architect — Execution Blueprint)
│   └── code.md                        # Luồng /code (Worker — thực thi & báo cáo 4 mục)
├── presets/
│   └── unslop-chart.template.md       # Mẫu .unslop-anything/chart.md cho từng dự án
├── skills-sources.json                # Bảng nguồn upstream chính chủ + SHA kiểm soát phiên bản
├── scripts/
│   ├── audit-starter-hygiene.mjs      # Script kiểm toán nhanh 0 dependency (Laws #1, #2, #5, #11)
│   ├── sync-upstream.mjs              # Quét & đồng bộ upstream kèm bộ lọc chống prompt-injection (fail-closed)
│   └── update-skills.mjs              # Lệnh 1 dòng cập nhật skills trong dự án (giữ nguyên AGENTS.md)
```

## 2. Cài đặt 1 lệnh cho dự án mới

### macOS / Linux / Cloud VM
```bash
curl -fsSL https://raw.githubusercontent.com/nguyenbaodanh/markdown-skills/main/install.sh | bash
```
Hoặc chỉ định thư mục & tên dự án:
```bash
curl -fsSL https://raw.githubusercontent.com/nguyenbaodanh/markdown-skills/main/install.sh | bash -s -- --target ./my-new-app --name "My New App"
```

### Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/nguyenbaodanh/markdown-skills/main/install.ps1 | iex
```
Hoặc clone về rồi chạy:
```powershell
git clone --depth 1 https://github.com/nguyenbaodanh/markdown-skills.git
.\markdown-skills\install.ps1 -Target .\my-new-app -Name "My New App"
```

## 3. Tự động áp dụng & cập nhật 2 chiều (0 tốn GitHub Actions)

### Chiều 1: `markdown-skills@main` → Dự án & Antigravity
- **Dự án đã cài sẵn:** Chạy `node scripts/update-skills.mjs` (hoặc `install.sh --update-skills` / `install.ps1 -UpdateSkills`) để làm mới `.agents/skills/**`, `.agents/workflows/**` và `scripts/` mà **giữ nguyên `AGENTS.md` / `HANDOFF.md`** riêng của dự án.
- **Antigravity Cloud:** Lịch chạy tự động hàng tuần (Antigravity Scheduled Trigger) tự đối chiếu `nguyenbaodanh/markdown-skills@main` và gọi `update_skill` đồng bộ lên tài khoản Antigravity.
- **Antigravity Desktop / Local IDE (`~/.gemini/config/`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/nguyenbaodanh/markdown-skills/main/install.sh | bash -s -- --global
  ```

### Chiều 2: Repo gốc upstream (`erkamyaman/unslop-anything`, `Leonxlnx/taste-skill`) → `markdown-skills`
- Kiểm tra an toàn bản mới (không ghi đè, chặn prompt-injection/lệnh shell nguy hiểm):
  ```bash
  node scripts/sync-upstream.mjs --check
  ```
- Áp dụng vào nhánh PR để duyệt trước khi merge vào `main`:
  ```bash
  node scripts/sync-upstream.mjs --apply
  ```
- Lịch chạy tự động hàng tuần trên Antigravity tự quét upstream và **chỉ mở Pull Request** (không bao giờ auto-merge mù thay đổi từ bên thứ 3 vào `main`).

## 4. Kiểm tra nhanh sau khi cài vào dự án

```bash
node scripts/audit-starter-hygiene.mjs
npx unslop-anything@4.0.0 detect --fail-on noticeable src/
```
