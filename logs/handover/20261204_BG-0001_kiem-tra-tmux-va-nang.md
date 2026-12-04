# PHIẾU BG-0001 - kiem-tra-tmux-va-nang

- **Mã phiếu**: BG-0001
- **Từ**: phiên `projects-00` - **Đến**: phiên kiểm tra kế tiếp, mở ở `~/projects`
- **Thời điểm**: 04/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên / hạn**: vừa
- **AKB**: LES-20261204-1002-b723

## 1. Bối cảnh

Đọc `KN-0012` (cùng thư mục) trước: lý do chọn tmux + `da` + `nang` và kết quả đã thử. Chủ dự án đã bật `linger`, khởi động lại WSL, rồi thử
đóng hết cửa sổ terminal 2 phút. Việc của phiên này: kết luận đạt/không đạt, rồi thử hai build nặng cùng lúc.

## 2. Việc

**A. Giữ phiên khi đóng hết cửa sổ** (chỉ đọc)
- [ ] Chủ dự án cho biết có thấy dấu ● trước `tsulink` sau khi mở lại không. Thiếu câu trả lời này thì hỏi, không tự suy ra.
- [ ] Đối chiếu: `uptime -s` (sau lần khởi động lại), `loginctl show-user tsumind -p Linger` = yes, `.wslconfig` có hai mốc idle `-1`,
      `tmux ls` có `tsulink` với giờ tạo trước lúc đóng cửa sổ.

**B. Hai build nặng cùng lúc**
- [ ] Trước khi chạy: ổ C: trống ít nhất 25 GB (lúc lập phiếu còn 30 GB). Thiếu thì bỏ qua B và báo chủ dự án.
- [ ] Chép `tsulink` và `tsuguard` vào thư mục tạm của phiên bằng `git clone --local`; không build trong repo gốc vì có phiên khác đang làm.
- [ ] Chạy nền, cùng lúc, mỗi bản sao: `nang cargo check --locked`. Trong lúc chạy, ghi load và `/proc/pressure/cpu`.
- [ ] Đạt khi: bản thứ hai in "đang chờ lượt"; `systemctl --user list-units 'nang-*'` không bao giờ có hai build chạy chồng; cả hai mã
      thoát 0; xong thì khoá nhả (`nang -c 2 true`). Lỗi do mã nguồn hay thiếu gói không tính là lỗi của `nang`, nhưng phải nêu ra.
- [ ] Xoá đúng hai bản sao vừa tạo.

**C. Báo cáo và ban hành**
- [ ] Báo chủ dự án từng mục A, B: đạt / không đạt / chưa thử, kèm số đo.
- [ ] Ghi kết quả vào cuối phiếu này và nhắn phiên bộ quy ước (`ListAgents`).
- [ ] A và B đều đạt: đề nghị phiên bộ quy ước thêm mục "Terminal và tải máy" vào `docs/DISK_AND_WSL_SAFETY.md` và đưa mã nguồn `da`, `nang`,
      `tmux.conf` vào `scripts/`. Soạn sẵn một dòng về `nang` cho `~/.claude/CLAUDE.md` để chủ dự án duyệt.
- [ ] Đề xuất `memory`/`processors` trong `.wslconfig` dựa trên số đo (dự kiến 9GB và 3).

## 3. Giới hạn

- `wsl --shutdown` và `sudo` là việc của chủ dự án.
- Không đạt thì tìm nguyên nhân bằng lệnh chỉ đọc, rồi đề xuất cách sửa.
- Không tắt tiến trình theo tên (`pkill`): máy có nhiều phiên khác đang chạy.

## 4. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
