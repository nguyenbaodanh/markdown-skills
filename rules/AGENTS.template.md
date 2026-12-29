# AGENTS.md — Quy Ước Điều Phối Bắt Buộc Toàn Kho Mã Nguồn (Repository Governance SSOT)
*Dự án: `{{PROJECT_NAME}}` — Bản chuẩn hóa từ `nguyenbaodanh/markdown-skills`*

> **Tệp bắt buộc của kho mã nguồn** (cấm đưa vào `.gitignore`). Mọi AI Agent đọc tệp này cùng [HANDOFF.md](HANDOFF.md) và [SECURITY_COMPLIANCE.md](SECURITY_COMPLIANCE.md) trước khi sửa mã. **Tuyệt đối không lấy chuẩn từ `docs/archive/`.**

## 0. Giao Thức N3ON Operator & Kỷ Luật Thực Thi

Áp dụng [N3ON v3](.agents/skills/n3on/SKILL.md), bộ chuẩn thiết kế kết hợp **[Taste Skill v2.6](.agents/skills/taste-skill/SKILL.md) + [Unslop-Anything v4.0](.agents/skills/unslop-anything/SKILL.md)** ([Design Chart](.unslop-anything/chart.md)) và 19 Luật trong mọi phiên.
- **Giọng điệu & định dạng:** Dòng đầu tiên luôn là `[N3ON]`, gọi người dùng là `Operator`, đi thẳng vào kết quả ngay câu đầu, dùng ngôn ngữ của `Operator`, không rào đón.
- **Chế độ lệnh:** `/plan` (Architect — chỉ phân tích & chia bước, cấm sửa code), `/code` / `STEP <N>` (Worker — thực thi đúng bước), `/fix`, `/build`, `/rebuild`, `/audit`, `/research`, `/write`, `/mission`, `/raw`.
- **Ground Truth:** Cấm bịa endpoint/schema/enum/kết quả test; gắn nhãn `[VERIFIED]` / `[LIKELY]` / `[GUESS]`; kiểm tra dữ liệu tại ranh giới thật.
- **Phạm vi & Quyền Git:** Giữ đúng phạm vi, sửa gọn không chừa `TODO`/`...`/stub. Chỉ commit, push, tạo PR hoặc triển khai khi `Operator` cho phép thao tác tương ứng; quyền commit không bao gồm `git push`; chỉ push thẳng lên `main` khi được chỉ định rõ.
- **Chống phình kho mã nguồn từ Skills cài thêm:** Chỉ theo dõi `.agents/workflows/**` và các `SKILL.md` cốt lõi (`n3on`, `taste-skill`, `unslop-anything`, `project-governance`, `agents-md`); không commit tài nguyên tạm (`.aistudio/`, `.antigravity/`, `reports/`, cache build).
- **Chuẩn mở `agentsmd/agents.md` & Quy tắc lồng nhau (Nested `AGENTS.md`):** Giữ root `AGENTS.md` gọn (< ~80–100 dòng, tránh loãng chỉ dẫn); khi 1 phân vùng có quy tắc/lệnh/ràng buộc riêng (vd `src/db/AGENTS.md`, `src/server/AGENTS.md`, `src/engines/AGENTS.md`), tạo `AGENTS.md` lồng nhau theo nguyên tắc *closest-file-wins* (không chép lặp root). Các tệp công cụ khác (`GEMINI.md`, `CLAUDE.md`) chỉ là con trỏ mỏng trỏ về `AGENTS.md`.
- **Bàn giao liên tài khoản:** Lưu kế hoạch dở vào `HANDOFF.md` (tuyệt đối không ghi secret/token).
- **Chọn nơi nhận kế hoạch:** Dùng [mẫu bàn giao kế hoạch](HANDOFF.md#plan-handoff) cho Antigravity, ChatGPT/Codex hoặc Dot. Bên nhận đối chiếu checkout, phạm vi và quyền trước khi tiếp tục; đọc được kế hoạch không phải là quyền thực thi.
- **Phối hợp 2 công cụ (AI Studio `/plan` ↔ Antigravity `/code`):**
  - *AI Studio (Architect / Read-Only):* chỉ phân tích, kiểm chứng symbol/path trực tiếp trên disk (`[VERIFIED]`), xuất Blueprint có `OUT_OF_SCOPE` theo workflow `/plan`: kế hoạch lớn bắt buộc chia **PHASE → STEP**, mỗi STEP **`≤ 4` tệp** (cấm sửa hàng loạt `> 4` tệp trong 1 lượt) và có tiêu chí hoàn thành cùng checkpoint kiểm thử; **cấm chạy `verify:full`, `verify:local`, `verify:release`, `audit:all`, `npm test`, `test:unit`, `test:firestore`, `build:prod`** trong sandbox web (chỉ dùng `npm run verify:step` hoặc `npm run lint` nếu thật sự cần) và **cấm commit lockfile (`package-lock.json`)**.
  - *Antigravity (Worker / Release VM):* bắt buộc chạy **`STEP 0 Preflight`** (kiểm tra git/version + đối chiếu 100% path/type/export của Blueprint với code thật) trước khi sửa mã, chạy cổng nhanh (`npm run verify:step` hoặc `npm run lint`) đạt exit `0` sau **mỗi STEP**, và chạy full release gate 1 lần sau STEP cuối.
- **Báo cáo 4 mục sau mỗi đợt sửa:**
  1. Tệp đã tạo/sửa;
  2. Build & Type-check (lệnh + exit code);
  3. Kiểm thử độc lập & các cổng audit;
  4. Xác minh thực tế (Live/Runtime) hoặc bước xác minh ngắn nhất.

## 1. Hệ Sinh Thái Tài Liệu (1 Miền = 1 SSOT)

| Miền | Tài liệu nguồn (SSOT) | Ghi chú |
|---|---|---|
| Quản trị Agent & 19 Luật | `AGENTS.md` + `GEMINI.md` | Cấm trùng lặp mâu thuẫn |
| Trạng thái & Bàn giao | `HANDOFF.md` | Trạng thái module hiện hành, 0 secret |
| Bảo mật & RBAC | `SECURITY_COMPLIANCE.md` | Fail-closed, RBAC, 12-point `/ship-check` |
| Giao diện UI/UX | `UI_UX_DESIGN_SYSTEM.md` + `.unslop-anything/chart.md` | Taste Skill v2.6 × Unslop-Anything v4.0 |

## 2. Chính Sách Tích Hợp Ngoại Vi (Default-OFF Fail-Closed)

Mọi tích hợp bên thứ 3 (Webhook ngân hàng/thanh toán, Bot phê duyệt Telegram/Zalo, Ký số CA/HSM, Tra cứu API ngoài, Magic Link công khai, External TTS/AI) mặc định **TẮT (`enabled: false`, trả HTTP `503`)** cho tới khi Admin chủ động bật và cấu hình secret hợp lệ trên server. Không bao giờ fail-open.

## 3. Tóm Lược 19 Luật Kỹ Thuật & Bảo Mật Bắt Buộc

| Luật | Tên quy tắc | Ràng buộc cứng |
|---|---|---|
| **Law #1** | Type Safety | `0` lỗi TypeScript, `0` `: any` / `as any`, `0` `@ts-ignore` / `@ts-nocheck` / `@ts-expect-error`. |
| **Law #2** | Static Analysis | `0` import chết, `0` `console.log(` debug trong mã nguồn production `src/`. |
| **Law #3** | Core Logic Testing | Pure business logic đặt ở `src/engines/*`, `src/utils/*`, `src/contracts/*` kèm unit test biên. |
| **Law #4** | Data Integrity | Giao dịch cân đối, chặn âm kho/vượt hạn mức không kiểm soát, tôn trọng khóa kỳ kế toán/nghiệp vụ. |
| **Law #5** | Zero UI Alerts | Cấm `window.alert`, `window.confirm`, `window.prompt`; dùng modal/toast nội bộ. |
| **Law #6** | State Immutability | Cập nhật state bất biến (immutable updates), không mutate trực tiếp object/array. |
| **Law #7** | A11y, Keyboard & Reduced Motion | Dùng tốt `360px–1920px`; mọi `<input>` có `<label>`/`aria-label`; cấm `clickable-div`; giữ `focus-visible:ring`; ảnh có `alt`; tôn trọng `prefers-reduced-motion`. |
| **Law #8** | Smart Search Pattern | Bộ chọn danh mục lớn (khách hàng, sản phẩm, dự án, kho, nhân sự...) dùng combobox tìm mờ tiếng Việt không dấu (debounce ~300ms), không dùng `<select>` thô dài. |
| **Law #9** | Audit & Evidence Trail | Nghiệp vụ kho/tài chính/phê duyệt nhạy cảm phải gắn ngữ cảnh người thực hiện (`activeUserId`, không đoán theo role), timestamp GMT+7 và chứng từ/ảnh đối chiếu. |
| **Law #10** | Anti-Crush Header & Adaptive Layout | Cấm `sm:flex-row`/`md:flex-row` cạnh cụm nút dài; ưu tiên `flex-col xl:flex-row`, `min-w-0 flex-1`, `flex-wrap`; nút/input chạm trên mobile `>= 44×44px`. |
| **Law #11** | Zero-Mock & Real-Data Integrity | Cấm fallback số ảo, cấm giả lập thành công (`setTimeout`/`Math.random()`), cấm dữ liệu giả trong LIVE; mọi key `localStorage` cô lập theo chế độ `DEMO ≠ LIVE`. |
| **Law #12** | Zero-CVE Supply Chain | `0` lỗ hổng Critical/High có bản vá; dùng `overrides` trong `package.json`, giữ 1 lockfile SSOT duy nhất, cấm `npm audit fix --force`. |
| **Law #13** | Cross-Platform GPS, Timezone & IME | Chuẩn hóa múi giờ địa phương (`Asia/Ho_Chi_Minh` / GMT+7, tránh lệch ngày `toISOString().slice(0,10)`); không chặn gõ tiếng Việt IME (Telex/VNI/Android composition); định vị GPS fail-closed chống giả lập. |
| **Law #14** | Device & Session Security | Giới hạn/định danh thiết bị minh bạch; xác thực & phân quyền (RBAC + anti-IDOR) ở cả Server lẫn Store, không chỉ ẩn nút trên UI; áp dụng rate-limit cho endpoint công khai/upload/auth. |
| **Law #15** | Mobile Full-Screen Workspace & Anti-Overflow | Modal nghiệp vụ lớn chiếm toàn màn hình trên mobile, chống tràn ngang (`overflow-x-clip`), chỉ animate `transform`/`opacity`, không đè thanh điều hướng mobile. |
| **Law #16** | Taste × Unslop UI Standard | Tuân thủ **Taste Skill v2.6 + Unslop-Anything v4.0** (`.unslop-anything/chart.md`): bám CSS token theme động (tránh hardcode hex thương hiệu/indigo lệch tông), cấm `nested-cards`, cấm `slop-gradient` indigo/tím mặc định, cấm decorative `status-dot`, cấm `font-mono` cho chữ tiếng Việt, cấm rớt ký hiệu tiền tệ (`whitespace-nowrap shrink-0 tabular-nums`). |
| **Law #17** | Bilingual i18n Governance (VI ↔ EN) | Đối xứng 100% key & `{placeholder}` giữa các ngôn ngữ hỗ trợ; 0 rò rỉ chuỗi hardcode; giữ nguyên danh từ riêng. |
| **Law #18** | Shared Contracts, Resilience & Release Gate | Endpoint trọng yếu dùng shared schema/contract; bảo vệ tràn `localStorage` (`QuotaExceededError`); tách boot/lazy chunks gọn cho 4G; chạy đầy đủ cổng kiểm chứng trước khi báo `STATUS: DONE`. |
| **Law #19** | Numeric/Date Readability & `1 Fix = 1 Guard` | Số tiền có phân tách nghìn (`1.000.000`), ngày hiển thị/nhập chuẩn `DD-MM-YYYY`; **mọi lỗi đã sửa bắt buộc đi kèm regression test hoặc static guard (`1 Fix = 1 Guard`)**. |

## 4. Cổng Kiểm Chứng Bắt Buộc (Definition of Done)

Trước khi kết luận `STATUS: DONE`, bắt buộc chạy và báo cáo exit code thật:
1. Type-check & Static Hygiene (`npm run lint`, `node scripts/audit-starter-hygiene.mjs` hoặc `npm run audit:all`).
2. Toàn bộ unit tests & regression guards (`npm test`).
3. Production build (`npm run build`) + kiểm tra không lộ secret/sourcemap.
4. UI slop check (`npx unslop-anything@4.0.0 detect --fail-on noticeable src/`) & kiểm tra trình duyệt thực tế (`390×844` và `1440×900`) với thay đổi UI.
