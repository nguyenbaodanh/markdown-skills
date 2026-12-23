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
│   ├── n3on/SKILL.md                  # Giao thức N3ON v3 (/plan, /code, /fix, /audit, báo cáo 4 mục)
│   ├── taste-skill/SKILL.md           # Taste Skill v2.6
│   └── unslop-anything/SKILL.md       # Unslop-Anything v4.0
├── workflows/
│   ├── plan.md                        # Luồng /plan (Architect — Execution Blueprint)
│   └── code.md                        # Luồng /code (Worker — thực thi & báo cáo 4 mục)
├── presets/
│   └── unslop-chart.template.md       # Mẫu .unslop-anything/chart.md cho từng dự án
└── scripts/
    └── audit-starter-hygiene.mjs      # Script kiểm toán nhanh 0 dependency (Laws #1, #2, #5, #11)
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

## 3. Tự động áp dụng cho MỌI dự án mới trên Antigravity

- **Trên Antigravity Cloud / Remote:** Cài skill `markdown-skills-governance` (nội dung tại `skills/project-governance/SKILL.md`) vào tài khoản Antigravity của bạn. Mọi hội thoại/dự án mới sẽ tự nhận diện và tự bootstrap bộ quy tắc từ kho này.
- **Trên Antigravity Desktop / Local IDE (`~/.gemini/config/`):** Chạy 1 lần duy nhất để áp dụng toàn cục cho mọi thư mục trên máy:
  ```bash
  # macOS / Linux
  curl -fsSL https://raw.githubusercontent.com/nguyenbaodanh/markdown-skills/main/install.sh | bash -s -- --global
  ```
  ```powershell
  # Windows PowerShell
  .\install.ps1 -Global
  ```

## 4. Kiểm tra nhanh sau khi cài vào dự án

```bash
node scripts/audit-starter-hygiene.mjs
npx unslop-anything@4.0.0 detect --fail-on noticeable src/
```
