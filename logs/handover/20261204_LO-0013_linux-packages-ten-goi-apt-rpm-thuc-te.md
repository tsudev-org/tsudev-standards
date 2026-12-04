# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - LO: tên gói APT/RPM thật trong kho khác khuôn `tsumind-<ten>` của PACKAGING.md v1.6.1

- **Mã phiếu**: LO-0013
- **Từ**: `tsumind-org/linux-packages` (`~/projects/linux-packages`) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên**: vừa (lệnh in trong tài liệu sẽ lỗi `Unable to locate package` nếu chép theo khuôn)

## 1. Bối cảnh

Phiên `tsudev-standards-22` báo PACKAGING.md v1.6.1 (bộ quy ước 13.34.1) đổi lệnh thêm kho sang `tsumind-archive-keyring.gpg`,
`/usr/share/keyrings/tsumind.gpg`, `tsumind.list`, `rpm/tsumind.repo` - **các phần này khớp kho thật**. Riêng tên gói `tsumind-<ten>` thì chưa khớp.

## 2. Đo thật (`https://pkg.tsumind.com/catalog.json`, 04/12/2026)

| Gói trong kho | `formerNames` | Ghi chú |
| --- | --- | --- |
| `lotus-share` | `tsudev-lotus` | tên thương hiệu riêng (`tenRieng`) |
| `tsudev-files` | - | sản phẩm đã đổi tên `tsufiles`, bản Linux đóng băng 2.4.x (ADR-0009) |
| `tsudev-luyen-go-phim` | - | đóng băng |
| `tsudev-sound-db` | - | đóng băng |

- Không có gói nào tên `tsumind-<ten>`. Công cụ dựng kho (`tools/dung_kho.py`, README mục "Tên gói và đổi tên") chấp nhận slug bắt đầu bằng
  `tsu` (vd. `tsufiles`) hoặc tên cũ `tsudev-<ten>`; tên gói lấy từ `packaging/package.json` của repo sản phẩm.
- Các bản Linux (trừ Lotus Share) đang dừng theo ADR-0009, nên gói `tsudev-*` sẽ giữ tên cũ cho tới khi Linux mở lại. Không có kế hoạch đổi.

## 3. Đề nghị

- PACKAGING.md mục 2 (dòng 40): APT/RPM ghi tên gói **thực tế** là tên đang công bố (`tsudev-<ten>` cho gói đã có, giữ theo mục 2.2); bỏ ví
  dụ lệnh `apt install tsumind-<ten>`, hoặc ghi rõ khuôn đó chỉ áp cho gói MỚI khi Linux mở lại.
- Ví dụ lệnh cài nên dùng `lotus-share` (gói duy nhất còn phát hành bản mới).
- Nếu bộ quy ước muốn đổi tên gói sang `tsumind-<ten>`: cần gói chuyển tiếp (`formerNames`) do repo sản phẩm khai báo + phát hành bản Linux
  mới, trái ADR-0009 ⇒ hỏi chủ dự án, không làm ở linux-packages.

## 4. Bài học rút ra

- Đổi khuôn tên trong tài liệu chuẩn nên đối chiếu `catalog.json` của kho (nguồn máy đọc) trước khi phát hành, như đã đo các tệp khoá.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `PACKAGING.md` v1.6.2 (bộ quy ước 13.35.0): ví dụ cài `lotus-share`, tên gói lấy từ `catalog.json`, gói `tsudev-*` giữ tên tới khi Linux mở lại. Không đổi tên gói.
- **Ngày**: 04/12/2026
