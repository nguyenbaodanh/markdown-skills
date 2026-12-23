# SECURITY_COMPLIANCE.md — Zero-Trust, Fail-Closed & `/ship-check` Standard

> **Tiêu chuẩn áp dụng chung:** Zero-Trust Architecture, OWASP Top 10, Default-OFF Fail-Closed Integrations, Zero-Leakage Policy.

## 1. Nguyên Tắc Phân Quyền 3 Lớp (Defense-in-Depth RBAC)
1. **Không bao giờ tin UI:** Ẩn nút trên frontend chỉ phục vụ UX. Mọi mutation nhạy cảm bắt buộc kiểm tra lại vai trò (`role`/`roles`) và quyền sở hữu (`activeUserId`) tại **Server API** và **Store/Domain Engine**.
2. **Định danh diễn viên chính xác:** Luôn truy vấn tác nhân theo `activeUserId` / session token thực tế; **cấm** dùng `users.find(u => u.role === currentRole)` vì sẽ gán nhầm người khi có nhiều tài khoản cùng vai trò.
3. **Cô lập dữ liệu nhạy cảm (Anti-IDOR):** Dữ liệu cá nhân (lương, thưởng, hồ sơ) chỉ trả đúng bản ghi gắn `userId`/`employeeId` của người gọi trừ khi có vai trò quản trị được cấp phép rõ ràng.

## 2. Chính Sách Tích Hợp Ngoại Vi (Default-OFF Fail-Closed)
- Mọi webhook, bot chat, cổng thanh toán, chữ ký số, tra cứu API ngoài, magic link công khai mặc định ở trạng thái **TẮT** (`enabled: false`, trả HTTP `503 Service Unavailable`).
- Khi bật: bắt buộc xác thực chữ ký HMAC/secret header trên server; thiếu secret hoặc sai chữ ký trả `403` (fail-closed), không bao giờ fallback cho qua.

## 3. Danh Sách Cấm Tuyệt Đối (Security & Hygiene Blacklist)

| Hành vi cấm | Mức độ | Giải pháp chuẩn |
|---|---|---|
| `window.alert()`, `window.confirm()`, `window.prompt()` | **CẤM** | Modal/Toast nội bộ có a11y |
| `eval()`, `new Function()` | **CẤM** | Parser tường minh / logic thuần |
| `dangerouslySetInnerHTML` trên dữ liệu người dùng | **CẤM** | Render JSX an toàn hoặc sanitizer nghiêm ngặt |
| Nối chuỗi SQL / truy vấn không tham số hóa | **CẤM** | Parameterized query (`?` / `$1`) 100% |
| Nhúng API key / DB password / Bot token vào `src/` client | **CẤM** | Chỉ dùng biến server-only; `VITE_*` chỉ chứa khóa công khai |
| Fallback số ảo / mock data khi chạy LIVE | **CẤM** | Trả trạng thái trống minh bạch & cô lập storage DEMO ≠ LIVE |

## 4. Checklist `/ship-check` 12 Điểm Trước Phát Hành

- [ ] **1. Authentication:** 100% route `/api/*` nghiệp vụ có middleware `requireAuth` / `requireAdminAuth`.
- [ ] **2. Authorization & Anti-IDOR:** Endpoint đọc/tải/xóa tài nguyên xác minh vai trò + quyền sở hữu ở server.
- [ ] **3. Rate Limiting:** Áp dụng bộ giới hạn tần suất (bounded window map, chống memory leak) cho login, upload file, time/public endpoints và tác vụ nặng (AI/webhook).
- [ ] **4. Zero Secret Leakage:** Không có secret, private key, hoặc sourcemap `.map` lọt vào `dist/` client.
- [ ] **5. Parameterized SQL & Strict Schema:** 100% truy vấn DB dùng tham số hóa; kiểm tra số hữu hạn (`Number.isFinite(v) && v >= 0`), cắt `.trim()` & giới hạn độ dài chuỗi.
- [ ] **6. Path Traversal & Upload Guard:** Đường dẫn file kiểm tra chặt trong thư mục đích, lọc tên file, giới hạn dung lượng và kiểm MIME/hash.
- [ ] **7. Webhook Fail-Closed:** Webhook từ chối `403`/`503` khi thiếu secret hoặc sai chữ ký.
- [ ] **8. Anti-Brute-Force:** Lockout/cooldown + rate-limit cho các luồng đăng nhập & khôi phục mật khẩu.
- [ ] **9. XSS & Unsafe URL Guard:** Cấm `javascript:` URLs, `eval`, `dangerouslySetInnerHTML`.
- [ ] **10. DB / Storage Rules Parity:** Security rules (`firestore.rules` / RLS / RBAC) khớp 1:1 với payload client/server và có unit test khóa.
- [ ] **11. Safe Headers & Storage:** Phản hồi nhạy cảm trả `Cache-Control: no-store`; không bật wildcard CORS `*` kèm credentials; `localStorage` có bảo vệ `QuotaExceededError`.
- [ ] **12. Clean Gate & `1 Fix = 1 Guard`:** `lint`, toàn bộ unit tests, audit scripts và production build đều exit code `0`.
