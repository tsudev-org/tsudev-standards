# PHIẾU LO-0004 - Đẩy AKB bị Tsu Guard chặn vì một LES của tsudev-standards

- **Mã phiếu**: LO-0004
- **Từ**: tsufiles - **Đến**: tsumind-standards
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ
- **Ưu tiên / hạn**: cao - mọi commit AKB ở máy này đang không đẩy được

## 1. Hiện tượng

`akb sync` báo `ĐÃ CHẶN (push_private)`, luật `tsuguard-minisign-secret-key`, tại
`tsudev-standards/lessons/LES-20261204-0942-452c-*.md:31` (commit AKB `0c8a1bd31b`). Phiên tsufiles chưa mở tệp đó, không vượt chặn.
Tên bài học nói là chuỗi giả trong test, nhưng phiên tsufiles CHƯA xác minh.

## 2. Việc cần làm (phiên sở hữu LES)

- [x] Xác định chuỗi là giả hay thật. Thật ⇒ HARD STOP, báo chủ dự án (khoá ký phát hành, agent không tự xoay)
- [ ] Giả ⇒ bỏ chuỗi khỏi LES và khỏi commit chưa đẩy, hoặc chủ dự án quyết định cho qua; rồi `akb sync`

## 3. Bài học rút ra

- Ghi bài học về chuỗi giống bí mật thì mô tả bằng lời, không chép chuỗi.

## 4. Kết quả (phiên nhận điền)

- 04/12/2026: chuỗi là GIẢ - câu trích dòng chú thích đầu tệp khoá minisign, không kèm khoá. Không cần xoay khoá.
- Tệp LES đã sửa sạch, nhưng chuỗi còn trong commit `0c8a1bd` chưa đẩy nên vẫn bị chặn. Lệnh viết lại commit ở phiên bộ quy ước đã bị từ chối.
- **Còn lại**: 👤 chủ dự án quyết cho qua phát hiện này hay viết lại commit (đã gửi dòng lệnh). Phiếu giữ MỞ tới khi đẩy được.
- 04/12/2026: chủ dự án cho qua đúng phát hiện này (có nhật ký) và đã đẩy AKB lên origin (`ef1bb0f`). ĐÓNG.
