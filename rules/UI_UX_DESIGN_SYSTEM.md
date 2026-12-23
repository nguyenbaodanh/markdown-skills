# UI_UX_DESIGN_SYSTEM.md — Taste Skill v2.6 × Unslop-Anything v4.0

> **Chuẩn giao diện bắt buộc:** Mọi màn hình mới hoặc chỉnh sửa UI phải kết hợp **Taste Skill v2.6** (nghệ thuật bố cục rõ mục đích, chống giao diện AI rập khuôn) và **Unslop-Anything v4.0** (`0` findings mức `noticeable`).

## 1. Bố Cục Thích Ứng & Chống Vỡ Khung (Anti-Crush Laws)
- **Ma trận kiểm thử bắt buộc:** `360px`, `390px`, `640px`, `768px`, `1024px`, `1440px`, `1920px` ở 3 cỡ chữ (`100%`, `115%`, `130%`).
- **Header & Thanh công cụ:** Tránh `sm:flex-row` / `md:flex-row` cạnh cụm nút dài; ưu tiên `flex-col xl:flex-row`, thêm `min-w-0 flex-1` cho khối chữ và `flex-wrap` trên tiêu đề `h1–h4`.
- **Vùng chạm Mobile (`>= 44×44px`):** Mọi nút bấm, link tương tác, nút đóng modal, toggle mật khẩu/ngôn ngữ và input chính trên màn hình nhỏ phải đạt tối thiểu `min-h-[44px]` (hoặc `min-w-[44px] min-h-[44px]` cho nút icon).
- **Chống tràn ngang:** Root shell dùng `overflow-x-clip` (không dùng `overflow-x-hidden` làm hỏng `position: sticky`).
- **Chuyển động tiết chế:** Chỉ animate thuộc tính GPU-composited (`transform`, `opacity`); luôn tôn trọng `prefers-reduced-motion`.

## 2. Chống AI-Slop (Unslop-Anything v4.0)
- **Cấm `nested-cards`:** Không bọc card trong card tạo 3–4 lớp viền/bóng chồng nhau.
- **Cấm `slop-gradient`:** Không lạm dụng gradient tím/indigo mặc định (`from-indigo-500 to-purple-600`) hoặc hiệu ứng phát sáng trang trí vô nghĩa.
- **Cấm `status-dot` trang trí:** Không gắn chấm tròn nhấp nháy `animate-ping` vô nghĩa khi icon ngữ nghĩa hoặc nhãn rõ chữ truyền đạt tốt hơn.
- **Cấm `clickable-div`:** Mọi phần tử bấm được phải là `<button type="button">` hoặc `<a href>` chuẩn A11y có `focus-visible:ring`; backdrop modal chỉ là phần tử hỗ trợ (`aria-hidden="true"` nếu có nút đóng tường minh).

## 3. Ngôn Ngữ, Kiểu Chữ & Trải Nghiệm Tiếng Việt Thực Chiến
- **Không dùng `font-mono` cho chữ tiếng Việt:** Monospace làm giãn và lệch dấu tiếng Việt; chỉ dùng `font-mono` cho mã chứng từ, SKU, mã số thuế, hash kỹ thuật.
- **Chống rớt đơn vị tiền & pill tháp dọc:** Mọi giá trị tiền tệ (`₫`, `VND`, `$`) và badge đếm ngắn phải gắn `whitespace-nowrap shrink-0 tabular-nums`.
- **Nhập số & ngày chuẩn Việt Nam:**
  - Ô nhập tiền tệ hiển thị định dạng có dấu phân tách nghìn (`1.000.000`).
  - Ô nhập ngày chứng từ dùng định dạng hiển thị `DD-MM-YYYY` (đồng bộ state nội bộ chuẩn ISO `YYYY-MM-DD`, tính ngày mặc định theo múi giờ `Asia/Ho_Chi_Minh`).
- **Tương thích bộ gõ tiếng Việt (IME Safety):** Không ép `value.replace(...)` hay di chuyển con trỏ cưỡng bức ngay trong `onChange` làm gãy quá trình ghép dấu Telex/VNI trên Android/iOS; xử lý chuẩn hóa khi `onCompositionEnd` hoặc `onBlur`.
- **Smart Search & Smart Address:** Danh sách chọn thực thể lớn dùng combobox tìm mờ không dấu (debounce `300ms`); ô địa chỉ hỗ trợ gợi ý địa điểm và bản đồ/GPS khi ứng dụng có yếu tố hiện trường.
