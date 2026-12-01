# PHIẾU - PH1: ủy quyền các phiên tự trao đổi + ngưỡng ngữ cảnh chốt bàn giao

- **Mã phiếu**: 20261202-PH1 - **Từ**: chủ dự án (yêu cầu trực tiếp, 02/12/2026) - **Đến**: phiên điều phối (bộ quy ước)
- **Trạng thái**: XONG ở `v11.1.0`

## 1. Yêu cầu

1. Agent của các dự án được toàn quyền tự trao đổi, thảo luận, bắt lỗi, gợi ý, chọn phương án tối ưu bám sát task/Phase
   cùng phiên điều phối, để phiên không dừng giữa chừng.
2. Khi ngữ cảnh tới ngưỡng, agent phải ghi log/STATE/phiếu bàn giao cho phiên sau (hoặc phiên phù hợp) rồi dừng để chủ
   dự án `/clear` hoặc mở phiên mới, tiết kiệm token/hạn mức.

## 2. Đã làm

| Yêu cầu | Nơi ghi |
| --- | --- |
| 1 | `AGENT_PROTOCOL.md` v2.6.0 mục 7.1 (kênh, quyền tự làm, ranh giới, việc vẫn chờ chủ dự án, bất đồng, ghi nhận) |
| 2 | `AGENT_PROTOCOL.md` mục 4.3.1 (bảng ngưỡng 60% / 75% / 85%, cấm vòng chờ `echo`/`sleep`) |
| Áp ngay mọi phiên | `~/.claude/CLAUDE.md` khối "🤝 Phối hợp giữa phiên + ngưỡng ngữ cảnh" |

## 3. Kết quả

- PR + Release `v11.1.0` (điền số PR ở STATE).
