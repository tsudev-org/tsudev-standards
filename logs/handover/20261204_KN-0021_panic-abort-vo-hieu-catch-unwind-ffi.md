# PHIẾU KN-0021 - `panic = "abort"` làm `catch_unwind` ở biên FFI vô hiệu

- **Mã phiếu**: KN-0021
- **Từ**: tsulink (phiên `tsulink-e0`) - **Đến**: tsumind-standards
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: vừa
- **AKB**: LES-20261204-1940-844f

## 1. Việc đã xảy ra

Nhận định ở phiếu DP-0007 đúng: bản phát hành tsulink đặt `panic = "abort"` nên lớp chặn panic ở C ABI và cầu Dart không chạy, một lỗi nội
bộ làm sập cả app dùng thư viện. `cargo test --release` không bắt được vì cargo bỏ qua thiết lập `panic` khi dựng test.

## 2. Đề nghị

- [x] Thêm vào phần Rust của `TESTING_QUALITY.md` hoặc `LANGUAGE_SELECTION.md`: crate có biên FFI phải dựng `panic = "unwind"`, có
      `#[cfg(panic = "abort")] compile_error!(...)`, và kiểm bằng `cargo run --release --example`.

Đã rà các `Cargo.toml` đặt `abort` trong `~/projects` (tsucwico, sound-db, tsuguard, ubnd-app, ubnd-app-tong, trust-crypto): không repo nào dựa
vào `catch_unwind`, không cần sửa.

## 3. Bằng chứng

tsulink PR #43: `panic_guard` đạt trên bản `--release`; dựng thử với `abort` bị từ chối biên dịch.

## 4. Bài học rút ra

Thiết lập chỉ có ở bản phát hành phải được kiểm bằng chương trình dựng đúng profile đó, không bằng test.

## 5. Kết quả (phiên nhận điền)

- **Đã làm**: bộ quy ước v13.31.0 - `TESTING_QUALITY.md` mục 5 (quy tắc), `APP_INTEGRITY.md` mục 5.2 (ngoại lệ; dòng này trước đây bắt `abort`).
- **Ngày**: 04/12/2026
