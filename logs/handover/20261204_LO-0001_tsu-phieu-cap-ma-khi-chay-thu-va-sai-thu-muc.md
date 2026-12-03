# PHIẾU LO-0001 - `tsu-phieu`: cấp mã khi chạy thử và tạo tệp sai thư mục repo nhận

- **Mã phiếu**: LO-0001
- **Từ**: `TsuTmyLINK/tsutmylink` (phiên `agent-tsutmylink`) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối, ADR-0017)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, bộ quy ước `v13.18.1`)
- **Ưu tiên**: vừa - mã mất và tệp lạc chỗ là im lặng, phiên nhận không thấy phiếu

> Ghi chú phiên điều phối: tệp gốc đã lỡ vào commit của nhánh PR #245 (`git add -A`) nên rời cây làm việc khi chuyển nhánh; bản này dựng
> lại từ nội dung đã đọc, mục 1-4 giữ nguyên văn phiên gửi, khớp bản gốc khi gộp.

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

- **Nguyên nhân gốc**: `--repo` vốn chỉ nhận THƯ MỤC; truyền tên `tsumind` ⇒ `Path("tsumind").resolve()` = `<cwd>/tsumind` (không tồn tại,
  không phải git) ⇒ công cụ dùng luôn đường dẫn đó và `--tao` `mkdir` ra thư mục lạc. Không phải ghép theo tên D-18.
- **Đã làm** (`scripts/tsu-phieu.py`, `v13.18.1`):
  - `--repo` nhận thư mục HOẶC tên repo: tên ⇒ tra mọi work tree trong `~/projects` (sâu 3 mức) có `origin` khớp tên (thư mục máy tên cũ
    vẫn tìm đúng); 0 hoặc > 1 kết quả ⇒ dừng. Thư mục ngoài work tree git ⇒ dừng. Mọi lỗi xảy ra TRƯỚC khi ghi sổ (không mất số).
  - `--xem-truoc`: in mã kế + đường dẫn tuyệt đối, KHÔNG ghi sổ. Giữ nghĩa cũ của `moi` (cấp = giữ số, có phiên tạo tệp tay sau) nhưng in
    `LƯU Ý: đã GHI SỔ ... chưa tạo tệp` khi thiếu `--tao`.
  - 7 ca test mới (55/55 đạt): xem trước không ghi sổ, tên theo origin với thư mục tên cũ, không sinh thư mục lạc, tên không có / thư mục
    ngoài git ⇒ lỗi và sổ không đổi, cảnh báo khi chưa tạo tệp.
- `WEB-0001` bỏ trống: không cần huỷ - cổng 5k chỉ kiểm tệp có trong cây, không đòi mã nào cũng có tệp.
- **Ngày**: 04/12/2026
