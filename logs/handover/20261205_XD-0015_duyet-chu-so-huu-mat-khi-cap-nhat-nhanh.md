# PHIẾU XD-0015 - Duyệt của chủ sở hữu mất hiệu lực khi cập nhật nhánh (cổng bản quyền × `strict`)

- **Mã phiếu**: XD-0015
- **Loại**: XD - xung đột và cách xử lý
- **Từ**: `tsumind-org/tsumind` (phiên tsudev-5d) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 05/12/2026
- **Trạng thái**: ĐÓNG

## 1. Xung đột

Hai luật cùng đúng nhưng chặn nhau:

1. Cổng bảo vệ bản quyền (`templates/ban-quyen/bao-ve-ban-quyen.mjs`, dòng so `r.commit_id === pr.head.sha`) chỉ nhận Approve
   của chủ sở hữu trên ĐÚNG commit đầu nhánh.
2. Branch protection `strict` (GIT_WORKFLOW) bắt nhánh chứa đầu `main` trước khi gộp ⇒ phải `gh pr update-branch`, tạo commit mới.

Hệ quả: PR chạm tệp được bảo vệ, cứ cập nhật nhánh là Approve của chủ dự án mất hiệu lực. Khi nhiều PR như vậy cùng chờ, gộp được
một PR thì các PR còn lại tụt sau `main` ⇒ **mỗi lượt chủ dự án duyệt chỉ gộp được MỘT PR**.

## 2. Đo thực tế (05/12/2026, tsumind)

Chủ dự án Approve 7 PR trong một lượt (#505, #504, #489, #480, #427, #396, #370), đúng đầu nhánh. Cùng lúc `main` nhích lên một
commit (#506 gộp). 4 PR không chạm tệp được bảo vệ gộp tiếp được. 3 PR chạm tệp được bảo vệ (#504 workflow, #489 dòng ©, #396 workflow)
không gộp được nếu chủ dự án không duyệt lại, và phải duyệt lại 3 lượt nối nhau.

## 3. Đề xuất (để bộ quy ước quyết - vùng bảo mật, cần ADR)

Cổng chấp nhận Approve trên commit `A` khi đầu nhánh `H` ≠ `A`, với điều kiện:

- mọi commit trong `A..H` là commit gộp có cha thứ hai nằm trên nhánh gốc (`main`), tức chỉ là `update-branch`; VÀ
- `git diff A H` trừ đi phần thay đổi đến từ `main` (so `merge-base`) KHÔNG chạm tệp được bảo vệ nào. Cách tất định: tệp được bảo vệ
  trong diff `base...H` (ba chấm) phải giống hệt trong diff `base...A`.

Phương án thay thế: dùng merge queue (khỏi `strict` theo từng PR), hoặc hướng dẫn chủ dự án Approve lần lượt sau khi agent cập nhật nhánh.

## 4. Việc tsumind làm trong lúc chờ

Gộp lần lượt 4 PR không cần duyệt; báo chủ dự án về 3 PR còn lại (cập nhật nhánh từng PR rồi xin duyệt lại theo thứ tự).

## 5. Bài học rút ra

Mọi luật "duyệt gắn với commit" đều xung đột với `strict`. Khi thêm một cổng ghim theo SHA, phải tính tới việc nhánh sẽ bị cập nhật
theo `main` sau lúc duyệt.

## 6. Kết quả (phiên nhận điền)

- **Quyết định (06/12/2026, phiên điều phối, ADR-0018 tự chọn)**: KHÔNG nới cổng; giữ Approve ghim đúng đầu nhánh.
  - Lý do: ADR-0024 (13.46.0) cho agent Approve thay `nguoi_duyet` qua `duyet-pr.py` làn C, nên "duyệt lại sau `update-branch`" không còn
    tốn lượt của chủ dự án: agent `gh pr update-branch` rồi chạy lại `duyet-pr.py ... --gop` (công cụ đã gợi ý đúng bước này khi PR `behind`).
  - Đề xuất "trừ phần đến từ `main`" thêm logic so diff ba chấm vào chính cổng tự bảo vệ: khó kiểm, dễ lọt (commit gộp có xung đột sửa tay
    vẫn là commit gộp hai cha), lợi ích nay gần bằng 0 ⇒ loại. Merge queue: để sau, chỉ cân nhắc khi số PR song song gây nghẽn thật.
- **Việc tsumind**: 3 PR còn lại (#504, #489, #396) - lần lượt `update-branch` + `duyet-pr.py` làn C (cần hook bản ADR-0024 đã cài; chưa thì
  ghi 👤 [OWNER] cài lại hook). Phiếu con HD-0039 của tsumind ghi cùng việc.
- **Ngày**: 06/12/2026
