# PHIẾU YÊU CẦU TM1b - Tsu Tramon: đường dẫn logo + tên sản phẩm trong bản sắc

- **Mã phiếu**: 20261125-TM1b - **Từ**: phiên tsudev-trafficmonitor (repo `tsudev-org/tsutramon`), 25/11/2026 - **Trạng thái**: MỞ
- **Liên quan**: phiếu `tsudev/logs/handover/20261124-TM1_tsu-tramon-doi-ten-repo.md` mục 3 (chưa làm); PR tsutramon #102.
- **Mức độ**: thấp (không gãy gì; `build_brand.py` của tsutramon chỉ đọc `colors` từ tệp này).

## Việc

1. `tokens/products/trafficmonitor.json`: `seed.source` đổi `assets/brand/source/logo-tsudev-trafficmonitor.png` →
   `assets/brand/source/logo-tsutramon.png` (repo tsutramon đổi tên tệp ngày 25/11/2026, #102). `name`/`repo` đã đúng.
2. Mục 3 của phiếu TM1 (chú thích `products.css`, bảng DESIGN_SYSTEM mục sản phẩm ghi "Tsu Tramon").
3. Giữ `id` `trafficmonitor` (website tsutramon dùng `data-product="trafficmonitor"`). Nếu muốn đổi `id` sang `tramon`
   cho thống nhất tên mới: báo trước để tsutramon đổi `data-product` + `check-dist.mjs` cùng đợt sync quy ước.

## Kết quả xử lý

- (chưa)
