# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - `sync-standards.sh` bản cũ bỏ sót script mới khi lên v12.x (cổng 5f trượt giả)

- **Mã phiếu**: 20261203-LO1
- **Từ**: tsuguard (phiên `tsuguard`) - **Đến**: tsumind-standards
- **Thời điểm**: 03/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Ưu tiên / hạn**: vừa - trước khi các repo khác lên v12.x
- **AKB**: không

## 1. Bối cảnh

Đồng bộ tsuguard từ v11.9.0 lên `v12.1.0` bằng `./scripts/sync-standards.sh --ref v12.1.0`: script sync CỦA REPO CON là bản
cũ, danh sách `SYNC_SCRIPTS` cũ không có `check-network-egress.sh` ⇒ `.standards/scripts/` thiếu tệp này. Script chỉ in cảnh báo
"scripts/sync-standards.sh khác bản trung tâm" SAU khi đã đồng bộ, và `check-standards.sh` mới (đã được chép đè) báo 5f TRƯỢT.
Repo nào có `network-egress.json` cũng sẽ gặp; dễ bị hiểu nhầm là lỗi khai báo.

## 2. Việc / đề xuất cụ thể

- [ ] `sync-standards.sh`: khi bản trung tâm có script sync khác bản của repo con ⇒ tự chép bản mới rồi `exec` lại chính nó với
  cùng tham số (hoặc chép mọi `scripts/*.sh` có trong MANIFEST thay vì danh sách cố định).
- [ ] Hoặc ít nhất: thông báo 5f thiếu script ghi rõ "cập nhật scripts/sync-standards.sh trước rồi sync lại".

## 3. Bằng chứng

- Lần 1 (script cũ): `.standards/scripts/` = check-central-login, check-naming, check-standards, kiem-tai-khoan-may, sync-standards;
  `check-standards.sh` báo `TRƯỢT có network-egress.json nhưng thiếu .standards/scripts/check-network-egress.sh`.
- Sau `cp .standards/scripts/sync-standards.sh scripts/` + sync lại: có `check-network-egress.sh`, cổng 5f/5g đạt (tsuguard commit 08d030d).

## 4. Bài học rút ra

- Công cụ tự cập nhật phải cập nhật CHÍNH NÓ trước khi làm việc, không phải sau.
- Cách xử lý tạm ở repo con: luôn chép `sync-standards.sh` mới rồi chạy sync hai lần khi nhảy MAJOR.

## 6. Tiêu chí xong

- Sync từ bản cũ lên bản có script mới chỉ cần chạy một lần là đủ tệp.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
- **Ghi chú cho phiên gửi**:

### Kết quả (phiên điều phối điền 03/12/2026)

- **Đã làm**: bộ quy ước `v12.1.1` - `sync-standards.sh` đọc thêm `scripts/sync-scripts.list` từ gói nguồn, nên cổng mới về sau được chép
  dù repo con chạy bản sync cũ (từ v12.1.1). KHÔNG làm "tự cập nhật rồi exec lại": thiết kế hiện tại cố ý không tự ghi đè công cụ bootstrap
  đang chạy; danh sách từ gói nguồn giải quyết cùng gốc lỗi mà không đổi công cụ giữa lúc chạy. Bản trước v12.1.1 không sửa ngược được ⇒
  CHANGELOG 12.1.1 ghi cách làm ba bước. Phiếu KN2 trùng nội dung (từ tin nhắn tsutmylink) đã gộp vào phiếu này.

