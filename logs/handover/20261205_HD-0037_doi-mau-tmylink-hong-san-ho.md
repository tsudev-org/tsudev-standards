# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Đổi màu lớp `tmylink` từ đồng thau trầm sang hồng san hô

- **Mã phiếu**: HD-0037
- **Từ**: TsuTmyLINK/tsutmylink (phiên `agent-tsutmylink`) - **Đến**: tsumind-standards
- **Thời điểm**: 05/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (05/12/2026, `13.44.0`)
- **Ưu tiên / hạn**: vừa - gom vào bản phát hành bộ quy ước kế tiếp
- **AKB**: không

## 1. Bối cảnh

Chủ dự án yêu cầu đổi toàn bộ màu chủ đạo của Tsu Tmy LINK (website `tmylink.tsumind.com` + app). Lý do: màu đồng thau/nâu hiện tại
(`#786740`, vòng trầm ADR-0016) làm giao diện trông không "sạch". Chủ dự án muốn tông tươi sáng, trẻ trung, nữ tính (theo ý tưởng của người
khởi xướng `Tmy156`). Ngày 05/12/2026, trong phiên `agent-tsutmylink`, chủ dự án đã **chọn hồng san hô** trong 4 phương án được đề xuất.

Repo tsutmylink không sửa `.standards/`: màu lấy từ `tokens/products/tmylink.json` ⇒ `products.css` của bộ quy ước.

## 2. Việc / đề xuất cụ thể

Sửa `tokens/products/tmylink.json` rồi chạy `scripts/build-tokens.mjs`:

| Khoá | Sáng (nền #FFFFFF) | Tối (nền #0A0A0A) |
| --- | --- | --- |
| `primary` | `#C9304F` | `#FF8FA3` |
| `primary-hover` | `#B02642` | `#FFA8B7` |
| `primary-active` | `#961D37` | `#F2758D` |
| `text-link` | `#B02642` | `#FFA8B7` |
| `on-primary` | `#FFFFFF` | `#0A0A0A` |
| `focus-ring` | `#C9304F` | `#FF8FA3` |
| `accent` | `#A81E3E` | `#FFC7D1` |
| `glow` | `rgba(201, 48, 79, 0.1)` | `rgba(255, 143, 163, 0.14)` |
| `icon-info` | `#C9304F` | `#FF8FA3` |
| `icon-nav` | `#B02642` | `#FFA8B7` |

`seed`: `hex #C9304F`, `source` "chủ dự án chọn 05/12/2026 (hồng san hô, ý tưởng nữ tính của Tmy156)"; `hue`/`chroma` theo đo OKLCH
(xấp xỉ H 14.8, C 0.188). Giữ nguyên `layout`, `shape`, `motif`, phông chữ, trừ khi bộ quy ước thấy cần đổi.
Nếu ADR-0016 (vòng sắc độ) không cho phép, đề xuất sắc gần nhất hợp lệ và báo lại tsutmylink trước khi phát hành.

## 3. Bằng chứng

- Tương phản (WCAG 2.x), sáng trên/dưới chữ trắng: primary 5.22, hover/link 6.56, active 8.31, accent 7.19.
  Tối trên `#0A0A0A`: primary 9.15, hover/link 10.88, active 7.26, accent 13.52 - tất cả >= 4.5:1 (AA).
- OKLCH primary sáng: L 0.556, C 0.188, H 14.8. Khoảng cách sắc độ: `contact` (#AB437B, H 349.8) 25°, `compass` (#AE4C05, H 47.2) 32.4°,
  `lotus` (#A03BB6, H 319.9) 55° ⇒ >= 18° (ngưỡng nêu trong `seed.note` hiện tại).
- Nguồn hiện tại: `tokens/products/tmylink.json` (`seed.hex #786740`, hue 87, chroma 0.06).

## 4. Bài học rút ra

- Màu sản phẩm nằm ở bộ quy ước ⇒ mọi yêu cầu đổi màu của chủ dự án phải đi qua phiếu `HD`; repo sản phẩm chỉ sync lại.
- Vòng trầm (ADR-0016) giải bài toán tách sắc độ nhưng dễ cho cảm giác "bẩn" trên web; sản phẩm hướng người dùng phổ thông nên ưu tiên
  chroma cao ở vùng còn trống của vòng sắc độ (vùng hồng-đỏ quanh H 0-30 còn đủ chỗ).

## 6. Tiêu chí xong

- `products.css` có lớp `tmylink` mới (sáng + tối), cổng màu/tương phản của bộ quy ước ĐẠT, ghi CHANGELOG + số phiên bản.
- Nhắn phiên `agent-tsutmylink` số phiên bản để sync (Phase MAU-0001 của tsutmylink).

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: hồng san hô `#C9304F` trượt cổng `check-products.mjs` (Tối cách `danger` `#F87171` 13° < 15°; cách TsuContact sát 20°). Quét
  H 0-15, C 0.06-0.26 bằng `gen-product-palette.mjs`: chỉ H 7 C 0.06 đạt. Chủ dự án chọn **hồng phấn trầm**: Sáng `#8A5D66`, Tối `#CA98A1`
  (bảng màu đầy đủ trong `tokens/products/tmylink.json`, sinh tự động, không chọn tay). Bố cục/hình/hoạ tiết/phông giữ nguyên.
  Sửa `tokens/products.css`, `DESIGN_SYSTEM.md` mục 1.2, ADR-0016, CHANGELOG `13.44.0`. Cổng màu + tương phản + `check-standards.sh` ĐẠT.
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: sync bộ quy ước `v13.44.0` khi thẻ có (Phase MAU-0001); các khoá trong bảng mục 2 của phiếu KHÔNG dùng - lấy
  theo `products.css`. Nút Xoá vẫn dùng `danger` chung.
