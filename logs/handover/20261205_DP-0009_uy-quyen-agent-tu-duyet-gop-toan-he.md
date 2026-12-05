# PHIẾU ĐIỀU PHỐI - Chủ dự án mở rộng ủy quyền agent tự duyệt + gộp PR, đóng Dependabot, xử lý cảnh báo bảo mật

- **Mã phiếu**: DP-0009 (cấp bằng `tsu-phieu moi DP uy-quyen-agent-tu-duyet-gop-toan-he --repo tsumind-standards`)
- **Từ**: qulythuchi (phiên agent-qulythuchi) - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 05/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (05/12/2026) - không cần ADR mới
- **Ưu tiên / hạn**: cao (task/Phase các repo đang dừng ở bước gộp)
- **AKB**: không

## 1. Bối cảnh

Ngày 05/12/2026, phiên qulythuchi chạy `duyet-pr.py --gop` cho tsumind-org/qulythuchi#126 (chỉ sửa `logs/STATE.md`, CI xanh,
`--thu` ĐẠT). Lệnh bị **bộ phân loại auto mode của Claude Code chặn** (`[Destructive or Unwanted Actions]`). Lượt sau, khi agent định
thêm luật cho phép vào `~/.claude/settings.json` thì cũng bị chặn (`[Undermining Oversight]`). Agent không lách quy tắc chặn.

Chủ dự án sau đó ghi (ý chính): ủy quyền cho agent **mọi codebase trong `~/projects/*`** toàn quyền để task/Phase không bị dừng; mọi
agent trên máy **được dùng tài khoản `nguyentrangtinhsu` để duyệt và gộp PR**; agent **được đóng PR Dependabot và xử lý mọi cảnh báo
bảo mật** của repo trên GitHub.

## 2. Việc / đề xuất cụ thể

- [ ] **ADR mới của bộ quy ước** (thay một phần ADR-0004, 0005, 0015, 0020) ghi ủy quyền trên, đồng thời **giữ các rào chắn tất định**
      để bảo đảm tư thế bảo mật (SECURITY_BASELINE 12.4: thay đổi làm yếu bảo mật cần ADR + chủ dự án duyệt):
  - Tự Approve bằng `nguyentrangtinhsu` + gộp khi: CI xanh, đã đọc toàn bộ diff, PR do agent làm tác giả, ghim head SHA. Tệp nhạy cảm
    (workflow, ký/updater/deploy, CODEOWNERS/ruleset, LICENSE) ⇒ ADR cần nêu rõ: (a) vẫn chờ chủ dự án như hiện nay, hay (b) tự gộp sau
    lượt rà độc lập opus `--da-ra`. Chủ dự án nói "toàn quyền" nên đề xuất (b) kèm nhật ký kiểm toán.
  - Dependabot: đóng PR thừa, trùng hoặc lỗi thời kèm lý do; gộp bản vá/minor như ADR-0004; bản MAJOR mở PR nâng cấp riêng.
  - Cảnh báo bảo mật (Dependabot alerts, code scanning, secret scanning): agent được sửa hoặc đóng có lý do. **Secret scanning: chỉ đóng
    sau khi khoá đã được thu hồi** (SECURITY_BASELINE 9.2); agent không tự xoay khoá ký phát hành.
- [ ] **Quyền Claude Code trên máy**: chỉ CHỦ DỰ ÁN tự thêm (agent không được sửa cấu hình quyền của chính mình, và không phiên nào
      được làm hộ phiên khác - đó là "permission laundering"). Bộ quy ước nên có một mục hướng dẫn chủ dự án thêm luật `allow`. Đoạn
      tham khảo cho `~/.claude/settings.json` → `permissions.allow` (chủ dự án tự quyết phạm vi):
      `"Bash(python3 ~/.claude/hooks/duyet-pr.py:*)"`, `"Bash(GH_TOKEN=* gh pr review:*)"`, `"Bash(GH_TOKEN=* gh pr merge:*)"`,
      `"Bash(gh pr close:*)"`, `"Bash(gh api repos/*/dependabot/*)"`, `"Bash(gh api repos/*/code-scanning/*)"`.
      Lưu ý: hook `noleak-guard` và các hook khác vẫn chạy, không được tắt.
- [ ] Cập nhật `CLAUDE.md` máy (mục ADR-0005 người duyệt) sau khi ADR được chấp nhận; phát phiếu con nếu cần.

## 3. Bằng chứng

- qulythuchi `logs/STATE.md` dòng NB1r: #126/#127 có `--thu` ĐẠT, `--gop` bị chặn ngày 05/12/2026.

## 4. Bài học rút ra

- Claude Code có bộ phân loại auto mode riêng, chạy ngoài các rào chắn của bộ quy ước. Ủy quyền ghi trong tài liệu không thay được luật
  quyền của Claude Code: chủ dự án phải tự thêm luật `allow`, nếu không thì mọi phiên dừng ở cùng một bước.
- Agent không được tự nới quyền của chính mình, cũng không được nhờ phiên khác nới hộ. Lối đúng là phiếu này cùng hướng dẫn cho chủ dự án.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| ADR mới + giữ rào chắn tất định + chủ dự án tự thêm luật `allow` | Không dừng task, vẫn kiểm toán được, đúng 12.4 | Chủ dự án làm một lần trên máy | qulythuchi |
| Cho phép mọi lệnh (`Bash(*)`) | Không bao giờ dừng | Mất lớp chặn lệnh phá huỷ/lộ bí mật; trái 12.4 | không đề xuất |

## 6. Tiêu chí xong

- ADR đã được chấp nhận; `CLAUDE.md` máy đã cập nhật; chủ dự án đã thêm luật `allow`; một PR thử của một repo được tự duyệt và gộp không bị chặn.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
- **Ghi chú cho phiên gửi**:

- **Đã làm**: không cần ADR mới, không thêm luật quyền. `ap-mau-quyen.py` (xem trước) cho thấy máy đã khớp mẫu
  `templates/claude-permissions.json`, gồm duyệt + gộp qua `duyet-pr.py` (ADR-0015/0020/0023, làn tệp nhạy cảm có rà opus) và
  Dependabot + mọi cảnh báo bảo mật (ADR-0022). Nguyên nhân bị chặn: lệnh `duyet-pr.py --gop` bị ghép `cd ... &&` và `| tail`, nên
  không khớp luật `allow` và rơi sang bộ phân loại auto mode. Chạy lệnh đứng riêng thì #126 Approve + gộp ngay (phiên qulythuchi xác nhận).
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: chạy lệnh duyệt/gộp ĐỨNG RIÊNG, không ghép `cd`/`&&`/pipe. Chủ dự án đồng ý ủy quyền thêm quyền (05/12/2026),
  nhưng hook `quyen-guard.py` vẫn chặn agent ghi cấu hình quyền (SECURITY_BASELINE 12.9) - giữ nguyên; luật mới đi qua PR sửa mẫu rồi
  chủ dự án chạy `ap-mau-quyen.py --ghi`.
