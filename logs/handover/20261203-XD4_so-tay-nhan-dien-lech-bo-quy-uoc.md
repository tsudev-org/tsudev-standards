# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - XD4: Sổ tay nhận diện TSUMIND 1.0 lệch bộ quy ước (màu, phông, cách viết tên)

- **Mã phiếu**: 20261203-XD4 (`XD`)
- **Từ**: `tsumind-org/tsumind` (`~/projects/tsudev`, Phase UX3) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026, bộ quy ước `13.5.0`)
- **Ưu tiên / hạn**: vừa
- **AKB**: không

## 1. Bối cảnh

Repo website chính có tệp chưa commit `TsuMIND/TSUMIND – Sổ tay Quy chuẩn Nhận diện Thương hiệu.md` (bản 1.0, kèm .docx/.pdf) của chủ dự
án. Sổ tay đề xuất: nền Midnight Navy `#0A1B3D`, nhấn `#1E9BFF`/`#3CD2F5`, phông Exo 2 + Inter + JetBrains Mono, viết "TSUMIND" in hoa,
`theme-color` `#0A1B3D`. Bộ quy ước (tokens, `NAMING_CONVENTION.md` D-18, `ECOSYSTEM_IDENTITY.md`) đang: đen `#0A0A0A` + xanh lơ
`#38BDF8`, Be Vietnam Pro + Chivo Mono, "TsuMIND". Chủ dự án ủy quyền agent chọn (03/12/2026) ⇒ repo này ra ADR-0007: giữ hệ token, lấy
từ sổ tay phần logo/OG/favicon/giọng văn.

## 2. Việc / đề xuất cụ thể

- [ ] Ghi nhận sổ tay là tài liệu thương hiệu (ngoài giao diện) và ghi rõ trong `ECOSYSTEM_IDENTITY.md`/`BRAND_ASSETS.md`: giao diện số dùng
      token bộ quy ước; Midnight Navy cho nền ảnh OG/ảnh cửa hàng/icon Android; tên hiển thị "TsuMIND", in hoa chỉ trong logo chữ.
- [ ] Đề nghị chủ dự án chỉnh sổ tay bản 1.1 cho khớp (mục 5, 6, 9) hoặc ghi "giao diện số theo bộ quy ước".

## 3. Bằng chứng

- `tsumind-org/tsumind` `docs/adr/0007-ban-sac-giao-dien-tsumind-com.md` (lý do: đo tương phản AA hai chế độ, đo 5 phông tiếng Việt UX2-a).

## 4. Bài học rút ra

- Tài liệu thương hiệu do người viết ngoài quy trình dễ lệch token đã đo; cần một nguồn sự thật và sổ tay trỏ về nó.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Giữ token, sổ tay trỏ về bộ quy ước | Không đo lại 10+ website, giữ AA | Sổ tay phải sửa | tsumind (khuyến nghị) |
| B. Đổi token theo sổ tay | Khớp sổ tay | Đo lại tương phản, đổi mọi website, Exo 2 chưa đo dấu tiếng Việt | - |

## 6. Tiêu chí xong

- Bộ quy ước ghi rõ quan hệ sổ tay ↔ token; không còn hai nguồn mâu thuẫn.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `BRAND_GUIDELINES.md` v1.2.0 mục 0 - bảng đối chiếu sổ tay 1.0 ↔ bộ quy ước, bộ quy ước là nguồn sự thật. Chọn phương án A
  về nền/tên/Midnight Navy đúng như đề xuất. Riêng nhấn + phông tiêu đề: bộ quy ước đã có lớp `tsumind` theo sổ tay từ `v10.2.0` (Electric
  Blue hue 249 qua cổng WCAG, Exo 2), lớp `tsudev` đã `supersededBy: tsumind` ⇒ website chuyển lớp ở TM7b (điều kiện ADR-0007 đã thoả). Exo 2
  đo 03/12/2026: 30 chữ hoa hai dấu đúng vị trí, không chạm. `head-snippet.html` sinh `theme-color` theo `bg-base`. Phiếu trả lời
  `20261203-XD4R` ở repo website chính.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: phông nội dung/mã (Be Vietnam Pro + Chivo Mono) giữ nguyên tới khi chủ dự án trả lời câu số 0 trơn (XD4R việc 4);
  đề nghị chỉnh sổ tay 1.1 chuyển thành việc 👤 tuỳ chọn trong XD4R việc 5.
