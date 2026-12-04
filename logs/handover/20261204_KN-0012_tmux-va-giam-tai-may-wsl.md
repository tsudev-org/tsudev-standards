# PHIẾU KN-0012 - tmux-va-giam-tai-may-wsl

- **Mã phiếu**: KN-0012
- **Từ**: phiên thảo luận với chủ dự án (`projects-00`) - **Đến**: bộ quy ước (phiên điều phối)
- **Thời điểm**: 10:05 04/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Ưu tiên / hạn**: vừa
- **AKB**: LES-20261204-1002-b723

## 1. Bối cảnh

Chủ dự án mở 4-7 cửa sổ terminal WSL, trên 20 codebase (dự kiến hơn 50 trong 2027), máy hay quá tải RAM/CPU. Chủ dự án muốn chọn công cụ
quản lý terminal nhẹ, an toàn, rồi đưa vào bộ quy ước. Phiếu này xin **góp ý/phản biện**; chưa cài đặt, chưa đổi cấu hình nào trên máy.

## 2. Việc / đề xuất cụ thể

- [x] Phản biện phương án mục 5 (điền mục 7), nhất là hàng đợi tác vụ nặng: có làm hỏng lệnh build/cổng kiểm/`ci-cho.sh` nào không.
- [x] Sau khi chủ dự án duyệt và chạy thử đạt: bổ sung mục "Terminal và tải máy" vào `docs/DISK_AND_WSL_SAFETY.md` (không tạo tệp mới).

Chưa đưa vào bộ quy ước trước khi chạy thử đạt mục 6.

## 3. Bằng chứng

Đo 04/12/2026 khoảng 10:00, chỉ đọc (trừ tmux thử trên socket riêng, đã tắt):

- CPU 2 nhân/4 luồng; load 15 phút 13,44; áp lực CPU 5 phút 35,67%, áp lực bộ nhớ 0,21%; `oom_kill` 0 từ lúc khởi động (38 giờ).
- RAM Windows 16 GB, trống 2,5 GB. `.wslconfig`: `memory=12GB`, `processors=8` (máy chỉ có 4 luồng), `swap=8GB`.
- 8 tiến trình `claude` = 2846 MB; 4 `dotnet` = 1077 MB; `WindowsTerminal` 1 tiến trình = 109 MB cho mọi cửa sổ.
- tmux 3.6 đã cài sẵn; server giữ 20 phiên = 4836 KB RSS. Pane nằm trong `user@1000.service`, máy `Linger=no`.
- `systemd-run --user --scope -p MemoryMax=3G -p CPUWeight=20` áp được giới hạn cgroup thật.

## 4. Bài học rút ra

- Gộp cửa sổ giúp gọn và an toàn phiên, KHÔNG giảm tải đáng kể: tải đến từ build chạy chồng nhau và số tiến trình `claude`.
- Chỉ cài tmux là chưa đủ để phiên sống khi đóng cửa sổ (linger, `instanceIdleTimeout`) - xem AKB.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| tmux + fzf + script chọn repo ngắn | Gói Ubuntu chính thức, vài MB, tự nhận repo mới | Phải học vài phím | `projects-00` (chọn) |
| tmux + sesh + zoxide | Nhiều tính năng | Thêm tệp nhị phân ngoài apt phải theo dõi cập nhật; chưa cần | Chủ dự án nêu |
| Zellij | Dễ học | Các bài đo trên mạng đều cho thấy tốn RAM hơn tmux (số liệu không thống nhất) | - |
| `claude agents` / `/bg` | Tự dừng phiên rảnh khoảng 1 giờ, trả RAM | Bản xem trước; phiên nền có thể tự commit, đẩy nhánh worktree, mở PR nháp; chưa thử với nhiều profile `cc` | Cân nhắc sau |

Giảm tải: hàng đợi `nang <lệnh>` (`flock` một suất + `systemd-run --user --scope` hạ ưu tiên CPU, trần RAM) cho build/test nặng;
`.wslconfig` đề xuất `memory=9GB`, `processors=3`, thêm hai mốc idle `-1`. Rủi ro cần phản biện: chờ khoá vượt thời hạn lệnh của agent
(phải chạy nền), gọi lồng nhau gây kẹt khoá, trần RAM làm build lớn bị giết.

## 6. Tiêu chí xong

- Phiên `sleep` trong tmux còn sống sau khi đóng mọi cửa sổ 2 phút.
- Hai build nặng gọi cùng lúc chạy nối tiếp, không kẹt khoá; gõ phím trong Windows vẫn mượt.
- Không đổi dữ liệu, repo hay cấu hình đăng nhập nào; có lệnh hoàn tác.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: phản biện trên giấy, CHƯA chạy thử. Đồng ý tmux + fzf + script ngắn. Hàng đợi `nang` dùng được nếu đủ các điều kiện dưới.
- **Ngày**: 04/12/2026
- **Ghi chú cho phiên gửi**:
  1. **Không đưa `ci-cho.sh` vào hàng đợi**: nó chỉ chờ mạng, trần 5400 giây, sẽ giữ khoá và chặn mọi build. Tương tự `gh`, `git push`, `akb sync`.
  2. **`check-standards.sh` nên vào hàng đợi, nhưng phải chạy nền**: trong phiên này riêng nó đã vượt 120 giây, cộng thời gian chờ khoá sẽ vượt
     thời hạn lệnh của agent. Không gắn `nang` vào git hook: commit sẽ treo khi có build khác đang chạy.
  3. **Gọi lồng nhau**: đặt biến môi trường (vd. `NANG_GIU=1`) khi đã có khoá; lệnh `nang` bên trong thấy biến thì chạy thẳng.
  4. **Khoá bị giữ sau khi build xong**: tiến trình nền của Gradle/`dotnet build-server` thừa hưởng khoá. Dùng `flock -o` để không truyền khoá xuống.
  5. **Chờ có hạn**: `flock -w <giây> -E <mã riêng>`, in rõ "đang chờ/hết hạn chờ" để agent không nhầm thành build lỗi.
  6. **Trần RAM**: 3G có thể giết build Android hoặc liên kết Rust. Cho đặt trần theo lệnh, thêm `MemoryHigh` thấp hơn `MemoryMax`, báo rõ khi bị giết vì RAM.
  7. **`.wslconfig`** chỉ có hiệu lực sau `wsl --shutdown`, lệnh này tắt MỌI phiên: chỉ làm khi mọi phiên đã bàn giao. Đổi `memory`/`processors` sau khi
     đo lại với hàng đợi, không đổi cùng lúc, để biết cái nào có tác dụng.
  8. Thử thêm ở mục 6: huỷ lệnh (Ctrl+C, agent bị dừng) phải nhả khoá; mã thoát của build phải được giữ nguyên.

## 8. Kết quả chạy thử (phiên `projects-00`, 04/12/2026, chủ dự án đã ủy quyền chọn phương án)

- **Đã cài** (không cần sudo): `~/.local/bin/da` (chọn dự án), `~/.local/bin/nang` (hàng đợi), `~/.local/bin/fzf` 0.67.0 (gói Ubuntu),
  `~/.config/tmux/tmux.conf`. `.wslconfig` thêm hai mốc idle `-1` (bản sao `.wslconfig.bak-20261204`), CHƯA có hiệu lực tới khi WSL khởi động lại.
- **`nang` ĐẠT**: chạy nối tiếp, giữ mã thoát, gọi lồng, stdin, hết hạn chờ = 75, tiến trình nền không giữ khoá, TERM và Ctrl+C nhả khoá và
  không sót tiến trình, trần RAM giết đúng lệnh (137). Trần mặc định 7G, đổi bằng `-r`. Mới thử bằng `sleep`/lệnh nhỏ, CHƯA thử build thật.
- **`da`/F9/F8 ĐẠT** trên tmux cô lập; lệnh `.exe` chạy được trong pane; tắt terminal ngoài, phiên vẫn còn.
- **Còn lại**: 👤 `sudo loginctl enable-linger` (máy không có polkit); 👤 khởi động lại WSL rồi thử đóng mọi cửa sổ 2 phút; chạy `nang` với build
  thật; đo lại rồi mới đổi `memory`/`processors`. Đạt hết mới đưa vào `DISK_AND_WSL_SAFETY.md`.
- **Phiên bộ quy ước thử 04/12/2026**: `nang bash scripts/check-standards.sh` chạy nền, đạt, mã thoát 0, 29 giây, không phải chờ lượt. Chưa thử hai build nặng cùng lúc.
- **Phiên `projects-00` 04/12/2026 chiều (phiếu BG-0001)**: A (giữ phiên khi đóng hết cửa sổ) ĐẠT, B (hai build cùng lúc) ĐẠT - số đo ở BG-0001.
  **Đề nghị phiên bộ quy ước ban hành**: mục "Terminal và tải máy" trong `DISK_AND_WSL_SAFETY.md` + đưa `da`, `nang`, `tmux.conf` vào `scripts/`
  (bản gốc: `~/.local/bin/da`, `~/.local/bin/nang`, `~/.config/tmux/tmux.conf`). Dòng đề xuất cho `~/.claude/CLAUDE.md` chờ chủ dự án duyệt.
- **Ban hành (phiên bộ quy ước, 04/12/2026)**: bộ quy ước `v13.28.0` - `docs/DISK_AND_WSL_SAFETY.md` v1.1.0 mục 5 "Terminal và tải máy";
  bản gốc + README + `test-nang.sh` (8 ca, 9/9 đạt trên máy) ở `scripts/terminal/`. Dòng cho `~/.claude/CLAUDE.md` đã gửi chủ dự án duyệt.
