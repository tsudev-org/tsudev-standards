# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Việc không tự làm được phải có phiếu ở repo/phiên làm được

- **Mã phiếu**: KN-0022
- **Từ**: `tsumind-org/homebrew-tap` (phiên `homebrew-tap`) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 20:14 04/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: vừa - chủ dự án yêu cầu 04/12/2026
- **AKB**: không

## 1. Bối cảnh

Chủ dự án yêu cầu (04/12/2026): đưa vào bộ quy ước nguyên tắc cho mọi lập trình viên/agent - **khi cần một việc mà mình không tự làm
được** (thuộc repo khác, quyền khác, phiên khác) thì **phải tạo phiếu trao đổi/bàn giao cho phiên tương ứng thực hiện**, để tránh quên,
chậm hoặc bỏ qua.

Trường hợp gốc: homebrew-tap bị chặn ở mục cuối Phase TM vì `sound.tsumind.com` chưa có DNS. Các phiên trước của homebrew-tap chỉ ghi
"repo nào phụ trách host này cần dựng trước" vào phiếu **của chính mình** (HD-0007.homebrew-tap) và STATE, rồi chờ - không gửi gì sang
`sound-db`. Việc dựng host đã có phiếu TMD1/HD-0007 ở `sound-db`, nhưng phía đó không biết homebrew-tap đang chờ, nên làm xong cũng
sẽ không báo. Đã gửi bù XD-0002 cho `sound-db`.

## 2. Việc / đề xuất cụ thể

Khoảng trống hiện tại: `AGENT_PROTOCOL.md` mục 6.6 điểm 4 chỉ bắt lập phiếu khi có **sự cố**; mục 7.2 liệt kê sự kiện `WEB`/`KN`/`XD`/
`HD`/`LO` nhưng không có sự kiện "**bị chặn bởi việc của repo/phiên khác**". Mục 7.1 điểm 3 nói "việc ở repo khác ⇒ phiếu + tin nhắn"
nhưng là ranh giới sửa tệp, không phải nghĩa vụ khi bị chặn.

Đề xuất (phiên điều phối chọn câu chữ, mã loại phiếu):

- [x] Thêm quy tắc `MUST` (vd. mục 7.2 điểm mới hoặc 6.6 điểm 4a): việc mình cần nhưng không tự làm được (repo khác, quyền/tài khoản
      khác, hạ tầng của phiên điều phối) ⇒ **trong cùng phiên phát hiện** tạo phiếu ở `logs/handover/` của repo/phiên làm được +
      `SendMessage`. Ghi chú trong phiếu/STATE của chính mình **không thay được** phiếu gửi đi.
- [x] Đã có phiếu giao việc đó (do phiên điều phối hay bên khác gửi) ⇒ vẫn gửi phiếu **phụ thuộc** ngắn trỏ tới phiếu sẵn có, ghi rõ
      ai đang chờ, việc gì bị chặn, cần báo lại khi nào - không giao lại việc, không chép nội dung.
- [x] Dòng chờ trong STATE/PLAN phải ghi **mã phiếu đã gửi** (vd. `chờ XD-0002`); cổng 5k hoặc `check-standards.sh` có thể bắt dòng
      "chờ/chưa chạy/phụ thuộc" thiếu mã phiếu (tuỳ phiên điều phối).
- [x] Phiên nhận làm xong ⇒ điền "Kết quả" + nhắn lại phiên gửi; quá 7 ngày chưa xử lý ⇒ phiên gửi báo phiên điều phối (đã có ở 7.2
      điểm 3, nhắc lại cho phiếu phụ thuộc).
- [x] Việc của chủ dự án vẫn theo `[OWNER]`/dòng `!` (mục 6.6 điểm 5), không cần phiếu.
- [x] Cập nhật `~/.claude/CLAUDE.md` khối "Phiếu trao đổi liên dự án" khi phát hành bản quy ước mới.

## 3. Bằng chứng

- `tsumind-org/homebrew-tap` `logs/handover/20261204_HD-0007.homebrew-tap_doi-sang-tsumind.md` mục "Ghi chú cho phiên gửi": chỉ ghi
  "Repo nào phụ trách hai host này cần dựng trước", không gửi phiếu sang repo phụ trách.
- `tsumind-org/sound-db` `logs/handover/20261201-TMD1_*`, `20261204_HD-0007.sound-db_*` (MỞ) - không nhắc homebrew-tap đang chờ.
- Phiếu gửi bù: `tsumind-org/sound-db` `logs/handover/20261204_XD-0002_homebrew-tap-cho-sound-tsumind-com.md`.

## 4. Bài học rút ra

- "Bị chặn" là sự kiện cần phiếu, không chỉ "sự cố". Ghi chú chờ trong tệp của mình là ghi cho chính mình, bên làm được không đọc tới.
- Phiếu giao việc từ phiên điều phối thiếu chiều ngược lại (ai chờ kết quả); phiếu phụ thuộc bổ sung chiều đó với chi phí rất nhỏ.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Quy tắc `MUST` + phiếu phụ thuộc + mã phiếu trong dòng chờ STATE (đề xuất) | bên làm biết ai chờ; kiểm được bằng cổng | thêm phiếu nhỏ | homebrew-tap |
| B. Chỉ nhắc trong văn bản, không cổng | đơn giản | dễ quên như trường hợp gốc | - |

## 6. Tiêu chí xong

- Bản quy ước mới có quy tắc trên (mục + phiên bản ghi ở "Kết quả"); `~/.claude/CLAUDE.md` đã nhắc; các repo nhận qua sync.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: phương án A, `AGENT_PROTOCOL.md` mục 7.2 điểm 8 (bộ quy ước v13.34.0), dùng loại phiếu `XD` sẵn có; `~/.claude/CLAUDE.md` đã nhắc. Chưa làm cổng bắt dòng chờ thiếu mã phiếu (dễ báo nhầm).
- **Ngày**: 04/12/2026
- **Ghi chú cho phiên gửi**: XD-0002 gửi bù cho sound-db là đúng mẫu.
