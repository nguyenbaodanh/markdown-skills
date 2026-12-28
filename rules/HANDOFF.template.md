# HANDOFF.md — Trạng Thái Dự Án & Bàn Giao Liên Phiên

> **Quy tắc bảo mật:** TUYỆT ĐỐI không ghi mật khẩu, API key, token, private key hoặc thông tin khách hàng thật vào tệp này.

## 1. Thông Tin Dự Án
- **Tên dự án:** `{{PROJECT_NAME}}`
- **Nhánh hiện tại:** `main`
- **Cập nhật lần cuối:** `YYYY-MM-DD`

## 2. Trạng Thái Các Phân Hệ
| Phân hệ | Trạng thái | Ghi chú / Bằng chứng kiểm thử |
|---|---|---|
| Khởi tạo & Governance | ✅ Sẵn sàng | Đã cài đặt `AGENTS.md`, `GEMINI.md`, `.agents/skills/` |

## 3. Việc Đang Làm Dở / Kế Hoạch Tiếp Theo
1. *(Chưa có tác vụ dở dang)*

## 4. Rủi Ro / Giới Hạn Môi Trường Đã Biết
- *(Ghi rõ công cụ/SDK/cổng mạng thiếu nếu có)*

---

<a id="plan-handoff"></a>
## 5. Bàn Giao Kế Hoạch Liên Công Cụ & Tài Khoản (`Plan Handoff`)

Dùng chung một kế hoạch Markdown ở mọi công cụ. `docs/plans/ACTIVE_PLAN.md` (hoặc tệp kế hoạch được nêu rõ) sở hữu phạm vi và thứ tự `STEP`; tệp này ghi nhận điểm dừng thực tế. Bản tóm tắt chat, tệp đính kèm hay artifact riêng của từng công cụ không phải là kế hoạch mới hơn nếu chưa kiểm tra revision và nội dung.

**Mẫu packet bàn giao (copy khi giao việc hoặc trả checkpoint):**

```text
Receiver / mode: <Antigravity | ChatGPT / Codex | Dot>; </plan review | approved /code STEP N>
Source: <repo, branch, full base SHA, plan path/revision>; <clean | exact dirty paths + reviewed diff/patch identity>
Resume: <PHASE if applicable, last verified STEP, next STEP and dependencies>; <owner, allowed files and exclusions>
Acceptance: <observable outcome>; <targeted command + expected result>; <per-step gate e.g. npm run verify:step / npm run lint> (exit 0)
Evidence: <actual commands, exit codes, first-run/retry log references>; <untested or blocked + next check>
Authority: <approved operations/branch or none>; <decision still needed>
```

- **Antigravity:** Giữ luồng AI Studio Blueprint → release VM theo `AGENTS.md` §0. Chạy `STEP 0` trên checkout nhận việc, sau đó thực thi `STEP` đã duyệt và các cổng kiểm chứng.
- **ChatGPT / Codex:** Phiên chat không có checkout chỉ review được packet, không được nhận là đã kiểm chứng disk hay sửa/test. Khi thực thi, trỏ tác vụ Codex đã cấp quyền vào đúng repo, nhánh và patch khả dụng; xác nhận đúng revision và `STEP` trước khi sửa. Trả về diff và exit code thực tế, không chỉ gửi link tác vụ.
- **Dot:** Nêu rõ tác vụ cần thiết bị kết nối hay chạy được trên Dot cloud. Trước khi tin cậy cloud, kiểm tra checkout, thay đổi cục bộ, toolchain và Git transport ở đó; quyền connector không phải là bằng chứng CLI `pull`/`push`. Tách riêng delegation nội bộ với việc mở tác vụ Work/Codex mới; không âm thầm đổi model, môi trường, quota hoặc billing path đã duyệt. Một đầu mối duy nhất tích hợp tệp dùng chung và chạy cổng trên diff hợp nhất.
- **Kiểm tra bên nhận (Receiver check):** Đọc `AGENTS.md`, đúng tệp kế hoạch và checkpoint này, rồi chỉ chạy `STEP 0` trong `/code` khi phần triển khai đã được duyệt. Báo rõ drift, tệp thiếu hoặc log riêng tư không truy cập được. Giữ nguyên thay đổi cục bộ; không reset, force-push, hoặc tự suy diễn quyền giải quyết xung đột. Các bước độc lập không liên quan chỉ tiếp tục trong phạm vi đã duyệt.
- **Trả bằng chứng (Return evidence):** Với mỗi lần chạy, ghi rõ lệnh, revision (và danh tính dirty diff), môi trường, exit code và tham chiếu log riêng tư. Lưu `stdout`/`stderr` từ lần lỗi đầu tiên trước khi retry; tách riêng log retry. Điều tra nguyên nhân và ghi bằng chứng hoặc `ROOT CAUSE UNKNOWN`; một lần retry xanh không chứng minh được nguyên nhân lỗi đầu. Tuyệt đối không đưa secret, dữ liệu production hoặc log nhạy cảm thô vào Git/chat.
- **Ranh giới chuyển giao (Transfer boundary):** Ghi rõ thay đổi nào chỉ nằm cục bộ và revision nào bên nhận fetch được. Nếu chưa có quyền commit/push, dùng chung checkout hoặc patch riêng tư đã duyệt đúng phạm vi tệp; kiểm tra base và patch khi nhận. Đọc được kế hoạch tự nó **không cấp quyền** sửa mã, commit, push, PR, release, deploy hay truy cập production.
