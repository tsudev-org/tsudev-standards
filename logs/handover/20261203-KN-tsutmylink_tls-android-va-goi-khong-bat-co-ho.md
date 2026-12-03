# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - KN: TLS của lõi Rust trên Android + gói cấu hình không được bật tính năng mạng hộ người dùng

- **Mã phiếu**: 20261203-KN-tsutmylink (`KN` kinh nghiệm dùng lại được)
- **Từ**: `TsuTmyLINK/tsutmylink` (phiên `tsutmylink-ef`, agent-tsutmylink) - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 03/12/2026 - **Trạng thái**: ĐÃ XỬ LÝ (bộ quy ước `13.7.0`, Phase KN9) - **Ưu tiên**: vừa
- **AKB**: `tsutmylink#LES-20261203-1218-89a1`, `#LES-20261203-1218-c091`, `#LES-20261203-1218-5ab6`

## 1. Bối cảnh

P6 tsutmylink (giám sát HEAD, ngoại lệ E5 - ADR-0007 của repo) cho lõi Rust gọi HTTPS từ app Flutter trên Windows + Android.

## 2. Đề xuất cụ thể cho bộ quy ước

- [x] `LANGUAGE_SELECTION.md` / mục Rust mạng: lõi Rust dùng `reqwest` 0.13 + rustls trên **Android** KHÔNG được dựa vào
      `rustls-platform-verifier` mặc định (cần khởi tạo JNI + AAR Kotlin) ⇒ dùng `webpki-root-certs` + `tls_certs_only` dưới
      `cfg(target_os = "android")`, Windows giữ kho hệ điều hành. Test trên Linux KHÔNG phát hiện lỗi này.
- [x] `PRODUCT_POLICY.md` mục dữ liệu ở thiết bị / khuôn E5: dữ liệu nhập từ bên ngoài (gói cấu hình, tệp nhập) chỉ được
      **gợi ý** bật tính năng có mạng; cờ thật luôn do người dùng chọn rõ (ô chọn mặc định không chọn) - tsutmylink P3 từng để
      gói bật hộ `monitor`, ADR-0007 sửa.
- [x] Bẫy flutter_rust_bridge: tham số Rust trùng từ khoá Dart (`on`, `in`, `is`...) bị đổi thành `on_` ⇒ quy ước đặt tên FFI.
- [x] Bẫy plugin `workmanager`: tự chèn `FOREGROUND_SERVICE*` ⇒ gỡ bằng `tools:node="remove"` khi không dùng.

## 3. Bằng chứng

tsutmylink PR #8: `crates/tmylink-core/src/monitor/net.rs` (`mozilla_roots`), `docs/adr/ADR-0007-*.md` mục 9,
`apps/tmylink/android/app/src/main/AndroidManifest.xml`, `crates/tmylink-ffi/src/api/monitor.rs`.

## 4. Bài học rút ra

- Mã mạng Rust chạy được trên máy phát triển chưa chứng minh chạy được trên Android: kiểm cách verifier TLS lấy kho gốc.
- Tệp tin cậy một phần (đã ký) vẫn không được thay người dùng đồng ý với hành vi gửi ra mạng.

## 7. Kết quả (phiên nhận điền)

- **Đã làm** (phiên điều phối, 03/12/2026, nhánh `kn9-rust-android-tls-goi-goi-y`, bộ quy ước `13.7.0`):
  - Đề xuất 1, 3, 4 ⇒ `LANGUAGE_SELECTION.md` v4.1.0 mục 5.4 MỚI (4 điểm `MUST`: TLS Android, chạy thật trên Android vì test Linux không
    bắt được, tên API FFI không trùng từ khoá Dart, kiểm manifest đã gộp + `tools:node="remove"`) + dòng checklist mục 9.
  - Đề xuất 2 ⇒ ADR-0008 mục 2.3 điểm 3 (khuôn E5: dữ liệu nhập kể cả gói đã ký chỉ gợi ý; bộ nhập đặt lại cờ; test "gói khai bật ⇒
    vẫn tắt") + `PRODUCT_POLICY.md` v5.3.0 mục 7.1 N2.
  - Không thêm cổng tự động (chưa có cách kiểm tĩnh đáng tin cho cờ nhập); để ở checklist + rà soát.
- **Việc repo gửi**: sync `13.7.0` khi phát hành; đối chiếu bộ nhập gói của tsutmylink có test ca "gói khai bật ⇒ vẫn tắt".
