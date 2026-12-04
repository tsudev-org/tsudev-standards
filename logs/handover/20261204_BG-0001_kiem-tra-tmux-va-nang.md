# PHIẾU BG-0001 - kiem-tra-tmux-va-nang

- **Mã phiếu**: BG-0001
- **Từ**: phiên `projects-00` - **Đến**: phiên kiểm tra kế tiếp, mở ở `~/projects`
- **Thời điểm**: 04/12/2026
- **Trạng thái**: HOÀN THÀNH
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
  - **A ĐẠT**: chủ dự án thấy ● trước `tsulink`; nhật ký systemd cho thấy pane tmux chạy liền 15:53-16:07 (14 phút) qua lúc đóng hết cửa sổ;
    `Linger=yes`; `.wslconfig` có hai mốc idle `-1`. Lúc 16:07 Windows khởi động lại (`LastBootUpTime` 16:07:39) nên tmux mất phiên - đúng
    giới hạn đã biết, không phải lỗi. Thêm: `claude --continue` báo "No conversation found" ở thư mục không còn tệp hội thoại (app-la-ban: 0 tệp
    `.jsonl`) - dùng `claude` mở phiên mới.
  - **B ĐẠT**: `nang cargo check --locked` cho bản sao `tsulink` và `tsuguard` gọi cách nhau 2 giây. Bản thứ hai in "đang chờ lượt"; 63/64 mẫu
    có đúng 1 build chạy, không lúc nào 2; cả hai mã thoát 0 (tsulink 137 s; tsuguard 195 s gồm khoảng 137 s chờ); load tối đa 4,10 (4 luồng),
    áp lực CPU avg10 tối đa 9%; khoá nhả sau cùng. Bản sao đã xoá. Ổ C: còn 35 GB. Ghi chú: `git clone --local` lỗi "Invalid cross-device link"
    vì /tmp khác hệ tệp - dùng `--no-hardlinks`.
  - **C**: đề xuất ban hành gửi phiên bộ quy ước (tin nhắn); `.wslconfig` đề xuất `memory=9GB`, `processors=3` (chừa 1 luồng cho giao diện Windows; giá trị 8
    hiện tại bị WSL cắt còn 4) - chủ dự án duyệt.
- **Ngày**: 04/12/2026
- **Ban hành (phiên bộ quy ước, 04/12/2026)**: `v13.28.0`, `docs/DISK_AND_WSL_SAFETY.md` mục 5 + `scripts/terminal/`. Công thức `.wslconfig`
  ghi ở mục 5.3 (máy 16 GB/4 luồng: `memory=9GB`, `processors=3`) - đổi trên máy này vẫn là việc 👤.
