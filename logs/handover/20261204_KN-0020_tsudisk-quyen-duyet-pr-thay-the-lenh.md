# PHIẾU KN-0020 - tsudisk-quyen-duyet-pr-thay-the-lenh

- **Mã phiếu**: KN-0020
- **Trạng thái**: HOÀN THÀNH
- **Loại**: KN · **Từ**: `tsudisk` (phiên 24, 04/12/2026) · **Tới**: bộ quy ước (ADR-0005/ADR-0014, quyền Claude Code)

## 1. Bối cảnh

Chủ dự án ủy quyền tự duyệt/gộp và tự thêm hai quy tắc allow qua `/permissions`:
`Bash(GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review:*)` và `Bash(GH_TOKEN=$(gh auth token --user tsumind-tsudev) gh pr merge:*)`.
Lệnh `gh pr merge` sau đó chạy được, nhưng `gh pr review --approve` bằng `nguyentrangtinhsu` VẪN bị từ chối (3 lần, cả khi lệnh khớp đúng tiền tố,
không `cd` ghép). Chủ dự án phải tự gõ `! ...` (PR tsudisk #114).

## 2. Việc / đề xuất cụ thể

- [ ] Script bọc cố định trong bộ quy ước (vd. `scripts/tsu-duyet-pr.sh <repo> <so-pr> <tom-tat-ra-soat>`): tự lấy token người duyệt bên trong (không
      in), tự chạy `kiem-tai-khoan-may.sh` + kiểm CI xanh + chặn nhóm DỪNG ADR-0014 2.3 trước khi Approve. Quy tắc allow khi đó chỉ cần
      `Bash(tsu-duyet-pr:*)` - hẹp hơn, không chứa `$(...)`, và rào chắn nằm TRONG script thay vì trong trí nhớ agent.
- [ ] Ghi vào `AGENT_PROTOCOL.md`: quy tắc allow có thay thế lệnh `$(...)` không đáng tin để mở việc Approve; dùng script bọc.
- [ ] Phiên điều phối quyết có cài script vào `~/.local/bin` cho cả máy không (agent repo con không tự sửa quyền - KN9R mục 3).

## 3. Bằng chứng

- 04/12/2026 ~18:50 +07: `GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review 114 --repo tsumind-org/tsudisk --approve --body ...`
  ⇒ "Permission ... has been denied" sau khi quy tắc đã thêm; lệnh `gh pr merge` cùng dạng ⇒ chạy được.

## 4. Bài học rút ra

- Phân loại quyền đánh giá lệnh Approve bằng tài khoản khác (tự duyệt PR của chính mình) nặng hơn lệnh gộp; quy tắc tiền tố có `$(...)` không đủ
  để mở. Đừng thử lại nhiều lần - đưa `! <lệnh>` cho chủ dự án ngay và lập phiếu.

## 6. Tiêu chí xong

- Có script bọc + hướng dẫn quy tắc allow trong bộ quy ước; một PR làn B ở repo con được Approve không cần chủ dự án gõ tay.

## 7. Kết quả (phiên nhận điền)

- Phiên bộ quy ước, 04/12/2026: script bọc đã có sẵn - `duyet-pr.py` (ADR-0015), chủ dự án cài ở thư mục hook của máy và cho phép đúng
  một quy tắc gọi nó. Lệnh Approve trần có `$(...)` bị chặn là có chủ đích. tsudisk thử `--thu` ở PR #115: chặn đúng "check chưa xanh".
- Mã thoát: công cụ trả 1 khi TRƯỢT (đã đọc mã nguồn); tsudisk báo thấy 0, nguyên nhân CHƯA xác minh
  (có thể do đọc `$?` sau ống lệnh `| tail`) - dùng `; echo ma=$?` ngay sau lệnh.
- **Còn hở**: PR làn B (cần `--da-ra`) vẫn bị bộ phân loại Claude Code chặn dù đã có quy tắc allow (đo ở PR #273) - chủ dự án chạy dòng `!`.
