# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Bản kê thiếu SHA-256/tên gói cho cập nhật một chạm (2.7 bước 2)

- **Mã phiếu**: KN-0009
- **Từ**: tsutmylink (phiên `agent-tsutmylink`, Phase DP-0003) - **Đến**: tsumind-standards
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, v13.24.0)
- **Ưu tiên / hạn**: vừa - trước khi các repo khác làm Phase DP-0003
- **AKB**: không

## 1. Bối cảnh

`APP_INTEGRITY.md` v2.2.0 mục 2.7 bước 2 yêu cầu "SHA-256 trùng bản kê (mục 2.1) ⇒ chữ ký gói (khoá updater ghim)". Nhưng lược đồ bản kê
`versions.json` (mục 2.1/2.1.1) và bộ sinh ở tsumind.com (`services/content-service/src/versionsManifest.ts`) chỉ có `latest`/`url`/`recent`/
`platforms` - **không có trường SHA-256 hay tên tệp gói**. Repo nào làm DP-0003 cũng sẽ vấp chỗ này. App không có Authenticode (chi phí 0,
C6 `không áp dụng`) thì "chữ ký gói" cũng phải tự dựng.

## 2. Việc / đề xuất cụ thể

tsutmylink đã chọn (ADR-0011 trong repo tsutmylink): mỗi Release đính **mô tả gói** `<repo>_<V>_update-<nền tảng>-<kiến trúc>.json`
(`product`, `platform`, `arch`, `version`, `asset`, `size`, `sha256`) + `.sig` cùng định dạng JWS tách của bản kê, ký bằng **khoá updater
riêng sản phẩm** (Environment secret, chủ dự án tạo). App: bản kê ⇒ `latest`; mô tả gói (URL dựng từ hằng số + `latest`) ⇒ chữ ký,
`version == latest > bản chạy`, tên tệp chuẩn ⇒ tải ⇒ SHA-256. Đạt `DISTRIBUTION_TRUST` mục 2 điểm 5 ("SHA-256 từ nguồn đã ký").

- [ ] Sửa chữ nghĩa 2.7 bước 2 cho khớp thực tế: "SHA-256 từ nguồn đã ký (mô tả gói ký bằng khoá updater, hoặc bản kê khi có trường
      `sha256`)" - hoặc chuẩn hoá mẫu mô tả gói ở trên làm cách mặc định cho kênh không Authenticode (Flutter/.NET/Rust ngoài Tauri).
- [ ] (Tuỳ chọn) thêm trường tuỳ chọn `sha256` + `asset` vào `platforms.<nền tảng>` của bản kê (HD sang tsumind); app có thì kiểm thêm.
- [ ] Bảng 2.7 dòng Velopack: ghi chú Velopack không tự có chữ ký gói khi thiếu Authenticode - vẫn cần lớp mô tả gói ký.

## 3. Bằng chứng

- `tsutmylink`: `docs/adr/ADR-0011-cap-nhat-mot-cham-windows.md`, `crates/tmylink-core/src/integrity/update.rs` (test (a)-(e)), commit
  `5d7b3a6` nhánh `phase-dp-0003/cap-nhat-mot-cham`.
- tsumind: `services/content-service/src/versionsManifest.ts` kiểu `Entry = { latest; recent; url? }`.

## 4. Bài học rút ra

- Mô tả gói phải chứa `version` và app phải đòi `version == latest` của bản kê: chặn phát lại mô tả gói hợp lệ của bản CŨ dưới thư mục bản
  mới (tấn công hạ cấp dù chữ ký đúng).
- URL tải dựng từ hằng số + `latest` đã kiểm cú pháp, không lấy từ dữ liệu tải về; chuyển hướng GitHub Release nay đi qua
  `release-assets.githubusercontent.com` (đo 04/12/2026) - nhớ khai trong `network-egress.json`.
- Khoá updater ghim RỖNG khi chưa có khoá ⇒ fail closed (rơi về **Tải thủ công**), không bao giờ "tạm bỏ qua chữ ký".

- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, bộ quy ước v13.24.0).
- `APP_INTEGRITY.md` v2.3.0: mục 2.7 bước 2 sửa nguồn SHA-256 (bản kê không có trường băm); mục 2.7.1 mới chuẩn hoá **mô tả gói có chữ
  ký** theo đúng mẫu tsutmylink ADR-0011 (khoá updater riêng sản phẩm, `version == latest`, URL dựng từ hằng số, fail closed khi khoá
  ghim rỗng, khai `release-assets.githubusercontent.com`); dòng Velopack ghi rõ cần lớp mô tả gói; test (f) chống phát lại.
- KHÔNG thêm trường `sha256`/`asset` vào bản kê `versions.json` (không cần phiếu HD sang tsumind): băm gói ký bằng khoá của từng sản phẩm
  ⇒ cô lập khi lộ khoá một sản phẩm.
