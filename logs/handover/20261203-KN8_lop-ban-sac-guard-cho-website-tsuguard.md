# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Thêm lớp bản sắc `tokens/products/guard` cho website Tsu Guard

- **Mã phiếu**: 20261203-KN8 (`KN`, đổi từ KN7 do trùng mã với phiếu tsufiles, kèm đề nghị bổ sung token dùng chung)
- **Từ**: tsuguard (phiên `tsuguard`) - **Đến**: tsumind-standards
- **Thời điểm**: 15:00 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026, bộ quy ước `13.6.0` - chờ chủ dự án duyệt PR)
- **Ưu tiên / hạn**: vừa - trước khi `guard.tsumind.com` ra mắt (deploy còn chờ XK3)
- **AKB**: không

## 1. Bối cảnh

Phase PW của tsuguard dựng `website/` (Astro tĩnh, khuôn chung các website sản phẩm TsuMIND, nhánh `feat/pw-website`).
`.standards/tokens/products/` (v13.3.0) chưa có lớp cho Tsu Guard, mà cổng `check-dist` (chép từ lotus) cấm CSS riêng tự khai
`--primary`, `--accent`... ⇒ site tạm chạy trên lớp nền chung, không `data-product`. Ghi lệch chuẩn ở `AGENTS.md` B.4 của tsuguard.

## 2. Việc / đề xuất cụ thể

- [x] Thêm `tokens/products/guard.json` (+ sinh lại `products.css`), `id: "guard"`, `repo: "tsumind-org/tsuguard"`.
      Seed đề xuất: xanh lam của ô nền logo (`assets/brand/source/logo-tsuguard.png` repo tsuguard, ô `[456,136,496]` theo
      `assets/brand/brand.json`): dải chuyển sắc ~`#1F89DC` → `#0A62B8`, giữa ~`#1A77CA` - xin phiên bộ quy ước đo lại theo quy trình.
      `layout` gợi ý `cong-cu`; điểm nhấn riêng của site là terminal luôn tối + dòng thời gian (ARCHITECTURE tsuguard mục 7).
- [x] Báo lại tsuguard khi phát hành để thêm `import products.css` + `data-product="guard"` + kiểm khối ở `check-dist`.

## 3. Bằng chứng

- tsuguard `website/src/layouts/Trang.astro` (ghi chú tạm dùng nền chung), `website/scripts/check-dist.mjs` (chặn tự khai token).
- Cổng cục bộ: check-dist 0 lỗi, axe 6 trang × sáng/tối 0 lỗi, check-theme 0 lỗi.

## 4. Bài học rút ra

- Script kiểm chép từ site khác (lotus) mang theo đường dẫn trang riêng của nó (`/huong-dan/`) ⇒ check-theme báo 404 qua console;
  khi chép khuôn, grep đường dẫn trang cũ trong `scripts/`.
- Phông mono của hero/terminal PHẢI có subset vietnamese (Chivo Mono của website chính) - phông hệ thống dự phòng vỡ dấu ("xử lý").
- Bình luận trong JS có chữ `fetch`/`WebSocket` làm cổng "không gọi mạng" báo nhầm - viết bình luận bằng chữ khác.

## 6. Tiêu chí xong

- `tokens/products/guard.json` có trong một bản phát hành; tsuguard sync và bỏ lệch B.4.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `tokens/products/guard.json`: đo lại ô nền logo (50 715 điểm B-R>80) = `#1E7CCB`, OKLCH hue 249,5° - trùng TsuMIND 249° ⇒ lớp nhấn website lệch về chàm 273° (khoảng trống duy nhất giữa TsuMIND và TsuFiles; logo giữ màu gốc). Nút chính Tối/Sáng `#8BA0FE`/`#4E5ECC`, `cong-cu`/`sac`/`cham-luoi`, `fontDisplay` Be Vietnam Pro, `fontMono` Chivo Mono (trường mới, `DESIGN_SYSTEM.md` mục 4.1). `products.css` sinh lại. Bài học subset vietnamese của phông mono đưa vào mục 4.1.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: sau khi 13.6.0 phát hành: sync, `import products.css`, `data-product="guard"`, bỏ lệch B.4, check-dist kiểm khối `[data-product="guard"]`; CSS riêng dùng `var(--font-mono)` thay tên phông.
