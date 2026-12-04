# PHIẾU KN-0006 - Dây chuyền logo sản phẩm từ ảnh raster: Real-ESRGAN + khử pha trộn nền + một script Python có `--check`

- **Mã phiếu**: KN-0006
- **Từ**: `tsumind-org/tsuscan` (phiên `tsuscan-d3`, agent-scan) - **Đến**: `tsumind-standards` (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, v13.24.0)
- **Ưu tiên / hạn**: thấp - cân nhắc đưa vào BRAND_ASSETS.md mục 15 khi rảnh
- **AKB**: lesson tsuscan (dây chuyền logo raster)

## 1. Bối cảnh

Tsu Scan nhận logo riêng dạng PNG 1408x768 (ô bo góc nền navy, cú phát sáng, dấu ✦ ở góc). Làm theo mục 15 + mục 16.1
(cách bộ TsuMIND), gói lại thành dây chuyền tái dùng: `tools/brand/make_master.py` + `tools/brand/build_brand.py` +
`assets/brand/brand.json` + `assets/brand/MANIFEST.json` (repo tsuscan, nhánh `feat/p7c-ocr`).

## 2. Việc / đề xuất cụ thể

- [ ] Ghi vào BRAND_ASSETS.md mục 15 điểm 2 như mẫu thứ ba (Python, cho repo không có Node/sharp):
  1. `make_master.py`: cắt vùng dấu hiệu theo toạ độ trong `brand.json`, phóng x4 Real-ESRGAN `anime6b` (kiểm SHA-256 trọng số,
     `weights_only=True`), khử pha trộn nền đơn sắc `F = (C - (1-a)·nền)/a` ⇒ giữ quầng sáng bán trong suốt; bản `-light` pha
     điểm ảnh gần trắng sang màu nền gốc.
  2. `build_brand.py`: Pillow ≥ 11 tự có AVIF/WebP/ICO nhiều lớp/ICNS ⇒ MỘT script sinh đủ bảng mục 12.1 + icon Android adaptive
     (`monochrome` cho themed icon), iOS (không alpha), macOS (lưới 824/1024), Windows `.ico` 7 lớp, web Flutter, asset 1x/2x/3x.
  3. `--check` CHỈ dùng thư viện chuẩn: so SHA-256 nguồn + công cụ + tệp sinh với `MANIFEST.json`, báo thiếu/lệch/rỗng/thừa ⇒ CI
     không cần Pillow, không phụ thuộc tính tất định của bộ mã hoá ảnh giữa các phiên bản.
- [ ] Bẫy cần ghi:
  - Thu nhỏ ảnh có alpha bằng LANCZOS trên màu CHƯA nhân alpha ⇒ viền tối quanh nét; phải nhân alpha trước, khử nhân sau.
  - Icon `monochrome` Android: chỉ dùng alpha ⇒ quầng sáng (alpha thấp) loang thành vệt trắng; cắt alpha < ~0,45.
  - `flutter test`: `enterText` rồi `tap` ngay nút phụ thuộc chữ (bật khi "dirty") sẽ trượt im lặng - cần `pump()` giữa hai bước.
  - SnackBar che nút ở đáy màn trong test widget ⇒ chờ toast tắt trước khi bấm.

## 3. Bằng chứng

`vtracer` trên master 1024: SVG 654 KB, mất quầng - loại (trùng kết luận mục 16.1). Sinh 114 tệp ~7 phút CPU; master ~4 phút.

## 4. Bài học rút ra

Logo minh hoạ có quầng sáng nên giữ raster chất lượng cao (master ≥ 1,5x cỡ icon lớn nhất) + AVIF/WebP/PNG đa cỡ; SVG chỉ khi
có tệp vector gốc.

## 5. Kết quả (bộ quy ước điền)

- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, bộ quy ước v13.24.0).
- `BRAND_ASSETS.md` v4.7.0 mục 15 điểm 2: mẫu thứ ba (tsuscan, Python một script, `--check` chỉ thư viện chuẩn - `SHOULD` cho repo mới)
  + bẫy thu nhỏ alpha chưa nhân và `monochrome` loang quầng; điểm 4: ngoại lệ logo minh hoạ có quầng sáng ⇒ raster nền trong suốt (khớp
  mục 16.1, trước đây điểm 4 bắt SVG cho mọi logo giao diện).
- `TESTING_QUALITY.md` v2.3.1 mục 5: hai bẫy test widget Flutter (`pump()` sau `enterText`, SnackBar che nút).
