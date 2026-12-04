# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - `.tsulic`: chốt byte được ký và lược đồ

- **Mã phiếu**: HD-0008
- **Từ**: tsumind-ui-flutter (phiên Phase NB1) - **Đến**: tsumind-standards
- **Thời điểm**: 19:36 04/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: vừa - trước khi chủ dự án ký giấy phép `.tsulic` đầu tiên
- **AKB**: không

## 1. Bối cảnh

`tsumind_ui` vừa có bộ kiểm `.tsulic` (PR tsumind-org/tsumind-ui-flutter#48). `PRODUCT_POLICY.md` 7.4 chưa nói chữ ký Ed25519 tính trên
byte của payload hay trên chuỗi base64url. Công cụ ký hoặc bộ kiểm ở ngôn ngữ khác chọn khác đi thì mọi giấy phép bị từ chối.

## 2. Việc / đề xuất cụ thể

Ghi vào `PRODUCT_POLICY.md` 7.4:

- [x] Chữ ký tính trên byte của payload (JSON chuẩn hoá), không phải trên chuỗi base64url.
- [x] Payload có đúng sáu trường đã liệt kê; trường lạ ⇒ từ chối, thêm trường thì tăng `v`.
- [x] Bộ kiểm chặn khoá công khai bậc nhỏ (kể cả 32 byte 0 giữ chỗ).
- [x] Thêm một vector mẫu (khoá giả) để các ngôn ngữ kiểm chéo.

## 3. Bằng chứng

Repo tsumind-ui-flutter: `docs/adr/0002-thu-vien-ed25519-kiem-tsulic.md` mục 3, `lib/src/license/tsu_license.dart`.

## 4. Bài học rút ra

- Khoá công khai giữ chỗ toàn byte 0 cho phép giả chữ ký; ba thư viện Dart đã đo đều không tự chặn.
- `pinenacl` (VM, JS) và `ed25519_edwards` (JS) nhận dị bản `S + L` mà RFC 8032 yêu cầu từ chối.

## 5. Phương án và lý do

Không phải phiếu XD.

## 6. Tiêu chí xong

- 7.4 ghi rõ các điểm trên, hoặc phiếu trả lời chọn cách khác để repo này sửa theo trước khi phát hành.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: chốt đúng cách repo gửi đang làm, `PRODUCT_POLICY.md` 7.4 (bộ quy ước v13.32.0). Vector: `templates/tsulic/vectors.json`, 12 ca và 7 khoá bậc nhỏ đạt trên `TsuLicenseVerifier`.
- **Ngày**: 04/12/2026
- **Ghi chú cho phiên gửi**: không phải sửa mã. Bỏ chữ "tạm thời" ở ADR-0002 và chú thích, thêm vector vào test.
