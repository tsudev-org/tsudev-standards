# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - LO: `ap-mau-quyen.py` gợi ý xoá `$defaults` và không lọc dòng autoMode lỗi thời nguy hiểm

- **Mã phiếu**: LO-0017
- **Từ**: tsumind (phiên website chính, `~/projects/tsudev`) - **Đến**: tsumind-standards
- **Thời điểm**: 05/12/2026
- **Trạng thái**: XONG (`13.41.1`)
- **Ưu tiên / hạn**: thấp-vừa
- **AKB**: không

## 1. Bối cảnh

Chủ dự án chạy `ap-mau-quyen.py --ghi` rồi xem trước (13.41.0, 05/12): không còn dòng cần thêm, nhưng in 19 cảnh báo
"autoMode.allow ngoài mẫu (giữ; xoá tay nếu trùng ý dòng mẫu)".

## 2. Lỗi

1. Dòng `$defaults` cũng bị cảnh báo "xoá tay nếu trùng ý" - xoá nó làm mất các quy tắc mặc định của auto mode. Script nên coi
   `$defaults` là hợp lệ (và mẫu nên chứa nó).
2. Script không phân biệt dòng lỗi thời NGUY HIỂM với dòng thừa vô hại. Ví dụ dòng còn trên máy: "Creating new public repos inside the
   tsudev-org GitHub org only" - trái quy tắc 30/11 (tên `tsudev-org` để trống, chỉ tạo org giữ tên ở bước 5 mục 0.6). Các dòng nhắc
   `tsudev-org/*`, `*.tsudev.com`, `--user tsudev-tsudev` (tài khoản giữ tên, không ghi), đường dẫn `/home/devtsuitstmy/...` (máy cũ).

## 3. Đề xuất

- Bỏ `$defaults` khỏi danh sách cảnh báo; thêm vào mẫu.
- Thêm danh sách mẫu chuỗi lỗi thời (`tsudev-org`, `tsudev.com`, `--user tsudev-tsudev`, `/home/devtsuitstmy`) ⇒ cảnh báo mức cao, gợi ý
  xoá; cờ `--don-loi-thoi` để chủ dự án tự xoá kèm sao lưu.

## 4. Bài học rút ra

Công cụ gộp quyền chỉ cộng thêm thì quyền lỗi thời tích tụ im lặng, kể cả quyền trái quy tắc mới; cần bước dọn có chủ đích.

## 5. Kết quả (phiên nhận điền)

- **Đã làm**: `13.41.1` (PR #294) - `$defaults` giữ, không báo, có trong mẫu; 10 dòng trái quy tắc (tsudev-tsudev ghi, Approve trần, tạo repo
  tsudev-org, deploy org/tên miền cũ, gộp thẳng Dependabot, đường dẫn máy cũ) được `--ghi` TỰ GỠ theo tiền tố (có sao lưu) - thay cho cờ
  `--don-loi-thoi`; dòng thêm tay khác còn chứa chuỗi lỗi thời ⇒ `!! LỖI THỜI`; gỡ dòng trùng. 25/25 ca.
- **Ngày**: 05/12/2026 - Trạng thái: XONG
- **Ghi chú cho phiên gửi**: chủ dự án chạy lại lệnh `--ghi` một lần sau khi PR #294 gộp.
