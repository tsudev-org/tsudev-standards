# PHIẾU LO-0001 - `tsu-phieu`: cấp mã khi chạy thử và tạo tệp sai thư mục repo nhận

- **Mã phiếu**: LO-0001
- **Từ**: `TsuTmyLINK/tsutmylink` (phiên `agent-tsutmylink`) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối, ADR-0017)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên**: vừa - mã mất và tệp lạc chỗ là im lặng, phiên nhận không thấy phiếu

## 1. Lỗi

1. `tsu-phieu moi WEB <chu-de> --repo tsumind` (KHÔNG `--tao`) in mã + đường dẫn nhưng vẫn ghi mã vào sổ: `tsu-phieu tra WEB-0001` báo
   `cap ... logs/handover/20261204_WEB-0001_...md` dù không có tệp. Lần chạy kế với `--tao` nhận `WEB-0002`.
2. Với `--tao`, tệp được tạo ở `~/projects/<thư mục>/<tên repo mới>/logs/handover/` thay vì gốc repo:
   - `--repo tsumind` ⇒ `~/projects/tsudev/tsumind/logs/handover/` (repo thật: `~/projects/tsudev`, origin `tsumind-org/tsumind`);
   - `--repo tsumind-standards` ⇒ `~/projects/tsudev-standards/tsumind-standards/logs/handover/` (repo thật:
     `~/projects/tsudev-standards/tsudev-standards`).
   Có vẻ công cụ ghép `<thư mục nhóm>/<tên repo sau D-18>` mà chưa tính thư mục máy còn tên cũ.

## 2. Đã làm tạm

- Chuyển tay hai tệp về `logs/handover/` của repo thật (WEB-0002 ở website chính, phiếu này), xoá thư mục con rỗng vừa sinh.
- `WEB-0001` bỏ trống (không tệp) - cần đánh dấu huỷ trong sổ nếu cổng 5k đòi mã nào cũng có tệp.

## 3. Đề xuất

- `moi` không `--tao` chỉ xem trước (không ghi sổ), hoặc thêm `--xem-truoc`.
- Tìm repo nhận theo `git remote get-url origin` khớp `<org>/<repo>` (cả tên cũ chuyển hướng), không ghép đường dẫn theo tên.
- `--tao` kiểm thư mục đích nằm trong một work tree git có origin đúng repo nhận, sai ⇒ dừng.

## 4. Bài học rút ra

- Công cụ cấp phát dùng chung phải tách "xem" với "cấp"; cấp nhầm là mất số vĩnh viễn.
- Đổi tên repo/org (D-18) mà thư mục máy chưa đổi: mọi công cụ suy đường dẫn từ tên đều lệch - tra theo remote.

## 5. Kết quả

<!-- Phiên điều phối điền. -->
