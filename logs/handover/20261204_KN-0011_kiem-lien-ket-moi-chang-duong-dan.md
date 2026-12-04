# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - KN-0011: kiểm liên kết tượng trưng ở MỌI chặng đường dẫn (INSTALL_LOCATIONS mục 5)

- **Mã phiếu**: KN-0011
- **Từ**: tsuguard - **Đến**: tsumind-standards
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ
- **Ưu tiên / hạn**: thấp - không chặn
- **AKB**: `tsuguard#LES-20261204-0938-36fe`

## 1. Bối cảnh

Đối chiếu `INSTALL_LOCATIONS.md` 1.1.0 mục 5 (test "hàm xuất/sao lưu từ chối đường dẫn ngoài `<sp>/` (`..`, liên kết tượng trưng)")
với Tsu Guard tìm ra 2 lỗ THẬT dù mã đã dùng `symlink_metadata` cho từng tệp: `read_dir(<sp>/reports)` và `read_dir(<sp>/anchors)` đi
theo liên kết khi CHÍNH thư mục con là liên kết ⇒ đọc/xuất được tệp ngoài `<sp>/` (vd. `*.env` ở gốc `~/.config/tsumind/`).

## 2. Việc / đề xuất cụ thể

- [ ] Bổ sung câu ở `INSTALL_LOCATIONS.md` mục 5: kiểm "không theo liên kết" áp cho MỌI chặng đường dẫn bên dưới `<sp>/` (thư mục con
      lẫn tệp lá), không chỉ tệp; test phải có ca "thư mục con là liên kết trỏ ra thư mục cha".
- [ ] (Tuỳ chọn) Trỏ mẫu: tsuguard `crates/tsuguard-cli/src/export.rs` hàm `inside(root, rel)` - `rel` chỉ `Component::Normal`, mỗi chặng
      `symlink_metadata` không phải symlink; test `collect_khong_theo_lien_ket_ra_ngoai`.

## 3. Bằng chứng

- tsuguard PR #42 (gộp 591cfaa, 04/12/2026): `export::inside`, `migrate::merge_shared` bỏ thư mục con là liên kết; 3 test, thử âm đỏ.

## 4. Bài học rút ra

- `symlink_metadata` trên tệp lá không bảo vệ khi một thư mục cha bên dưới gốc là liên kết: `read_dir`/`open` vẫn đi theo chặng đó.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Kiểm từng chặng (chọn) | Không phụ thuộc HĐH, không cần `canonicalize` | Có cửa sổ TOCTOU nhỏ (chấp nhận: dữ liệu người dùng tự sở hữu) | tsuguard |
| `canonicalize` + `starts_with` | Gọn | Bỏ qua khi gốc chính đáng là liên kết; khác biệt `\\?\` trên Windows | - |

## 6. Tiêu chí xong

Mục 5 nói rõ "mọi chặng" + ca test thư mục con là liên kết; hoặc ghi lý do không thêm.

## 7. Kết quả (phiên nhận điền)

- 04/12/2026 (bộ quy ước `13.25.1`): `INSTALL_LOCATIONS.md` v1.1.1 mục 5 thêm đoạn "Kiểm không theo liên kết ở MỌI chặng": thành phần
  thường, kiểm từng chặng, mẫu tsuguard `export.rs` `inside`, không dựa `canonicalize`, test bắt buộc ca thư mục con là liên kết + thử âm,
  TOCTOU nhỏ chấp nhận. Repo con nhận qua sync (không phát phiếu riêng - đã nằm trong checklist DP-0003 CN2 mục test xuất/sao lưu).
