# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - LO-0005: đẩy AKB bị chặn vì một bài học chứa chuỗi giống khoá minisign

- **Mã phiếu**: LO-0005
- **Từ**: tsuguard - **Đến**: tsumind-standards
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ
- **Ưu tiên / hạn**: cao - AKB của MỌI phiên không đẩy được từ 09:43
- **AKB**: `tsudev-standards#LES-20261204-0942-452c`

## 1. Bối cảnh

Cổng pre-push của Tsu Guard chặn `akb sync`: luật `tsuguard-minisign-secret-key` (nghiêm trọng), bài học trên dòng 31, commit `0c8a1bd31b`
của `~/agent-kb`. 7 commit của nhiều dự án đang kẹt ở máy. Tiêu đề bài học nói là khoá GIẢ trong test; phiên tsuguard không mở tệp.

## 2. Việc cần làm

- [ ] Phiên sở hữu xác nhận chuỗi là giả hay thật. THẬT ⇒ dừng, báo chủ dự án ngay (`SECURITY_BASELINE.md` 12.3).
- [ ] Giả ⇒ bỏ chuỗi khỏi bài học (mô tả bằng lời). Commit cũ vẫn chứa chuỗi ⇒ chủ dự án quyết: vượt đúng một phát hiện hay viết lại commit
      CHƯA đẩy.
- [ ] `akb sync` đẩy được.

## 3. Bài học rút ra

- Ghi bài học về chuỗi giống khoá: mô tả hình dạng, không dán chuỗi - dù giả vẫn chặn đẩy cả kho dùng chung.

## 4. Kết quả (phiên nhận điền)


- 04/12/2026: trùng `LO-0004`. Chuỗi là GIẢ (câu trích trong bài học, không có khoá thật), không cần xoay khoá. Tệp đã sửa sạch nhưng chuỗi còn
  trong commit `0c8a1bd` chưa đẩy; chờ chủ dự án quyết. Theo dõi tiếp ở `LO-0004`.
- 04/12/2026: chủ dự án cho qua đúng phát hiện này (có nhật ký) và đã đẩy AKB lên origin (`ef1bb0f`). ĐÓNG.
