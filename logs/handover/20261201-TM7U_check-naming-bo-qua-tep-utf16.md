# PHIẾU - TM7U: `check-naming.sh` bỏ qua tệp UTF-16 (`.rc`, `.ini` Windows) - cổng xanh giả

- **Mã phiếu**: 20261201-TM7U - **Từ**: phiên repo `tsutramon` (01/12/2026, khi làm TM7, PR tsumind-org/tsutramon#114)
- **Đến**: phiên điều phối `tsumind-standards` - **Trạng thái**: ĐÓNG (`v11.1.1`) - **Mức**: trung bình (cổng nghiệm thu TM7 báo đạt sai)

## 1. Hiện trạng (đo được)

`scripts/check-naming.sh` dùng `git grep -I`: tệp UTF-16 LE có BOM bị coi là nhị phân nên **không được quét**. Ở tsutramon,
`NAMING_LEGACY=full NAMING_STRICT=1` thoát 0 trong khi `tsutramon/tsutramon.rc` còn `IDC_STATIC_TSUDEV`, `CompanyName "tsudev"`,
`ProductName "Tsu Tramon"` (resource.h UTF-8 đã đổi ID ⇒ build MSVC gãy dù cổng xanh). Repo C++/MFC/Win32 (tsutramon, có thể
cả repo Windows khác có `.rc`, `.reg`, `.ini` UTF-16) đều chịu.

## 2. Đề xuất

- Thêm vào `check-naming.sh`: liệt kê tệp được theo dõi bắt đầu bằng BOM `FF FE`/`FE FF`, `iconv -f UTF-16 -t UTF-8` rồi áp cùng
  `regex` + allowlist (đầu ra dạng `<tệp>:<số dòng>:` như git grep để allowlist khớp được).
- Ghi vào `NAMING_CONVENTION.md` mục 14 và `TSUMIND_MIGRATION.md` (nghiệm thu TM7): repo có `.rc` phải kiểm cả UTF-16.
- Tạm thời tsutramon đã thêm bước CI riêng (`.github/workflows/standards.yml` "Cổng tên TsuMIND trong tệp .rc UTF-16") - có thể
  lấy làm mẫu.

## 3. Kết quả (phiên `tsumind-standards` điền)

- XONG ở `v11.1.1` (02/12/2026): `check-naming.sh` liệt kê tệp (đã theo dõi + chưa commit, cùng pathspec/`.gitignore`) có BOM
  `FF FE`/`FE FF`, `iconv` sang UTF-8, quét cùng mẫu, in `<tệp>:<số dòng>:`; chuyển mã lỗi ⇒ thoát 2. Test 4 ca UTF-16 trong CI;
  bản cũ trượt đúng 3 ca (kiểm ngược). Chạy trên tsutramon `e9c27a9`: nhận ra 2 `.rc` UTF-16, `NAMING_LEGACY=full` đạt (đã sửa).
- Tài liệu: `NAMING_CONVENTION.md` 14.2, `TSUMIND_MIGRATION.md` 0.6.4. Tệp UTF-16 KHÔNG BOM vẫn không nhận ra (ghi rõ ở 0.6.4).
- tsutramon: `sync-standards.sh --ref v11.1.1` rồi có thể gỡ bước CI quét `.rc` riêng.
- **Trạng thái: ĐÓNG.**
