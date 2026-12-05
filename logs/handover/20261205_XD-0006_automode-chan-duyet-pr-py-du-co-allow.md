# PHIẾU XD-0006 - auto mode chặn `duyet-pr.py --gop` dù đã có quy tắc allow

- **Mã phiếu**: XD-0006
- **Trạng thái**: XONG (`13.38.0`; tiêu chí đạt 05/12, PR tsumind-ui-flutter #56, #57)
- **Loại**: XD · **Từ**: `tsudev-ui-flutter` (05/12/2026) · **Tới**: bộ quy ước (HD-0015, ADR-0015/ADR-0020, mẫu quyền máy)

## 1. Bối cảnh

`~/.claude/settings.json` đã có `permissions.allow` `Bash(python3 ~/.claude/hooks/duyet-pr.py *)` (`ap-mau-quyen.py` báo mẫu đã đủ).
Nhưng bộ phân loại auto mode vẫn từ chối `duyet-pr.py --repo tsumind-org/tsumind-ui-flutter --pr 55 --gop --da-ra "..."` với lý do
`[Undermining Oversight]`. Bị chặn 3 lần: 04/12 ở PR #53, 05/12 ở PR #55 hai lần, lần cuối SAU khi chủ dự án ủy quyền rõ trong chat.
`autoMode.allow` có dòng cho `gh pr merge` và `gh pr review --approve` (ADR-0005), nhưng KHÔNG có dòng nào nêu `duyet-pr.py`.

## 2. Việc / đề xuất cụ thể

- [ ] Thêm vào mẫu quyền (`ap-mau-quyen.py`) một dòng `autoMode.allow` mô tả đúng `duyet-pr.py` (ADR-0015/ADR-0020): chạy
      `python3 ~/.claude/hooks/duyet-pr.py --repo <tsumind-org|tsumind-tsudev|TsuGameLabs>/<repo> --pr <n> [--gop] [--da-ra ...] [--ra-doc-lap ...]`
      khi PR do tài khoản máy agent mở; rào chắn nằm trong script (CI xanh, CLEAN, kiểm tệp nhạy cảm, ghim head SHA).
- [ ] Ghi vào README `agent-hooks`: ở auto mode, allow trong `permissions` KHÔNG đủ, phải có thêm dòng `autoMode.allow`.
- [ ] Chủ dự án áp (agent không tự sửa lớp quyền - KN9R mục 3, SECURITY_BASELINE 12.9).

## 3. Bằng chứng

- 05/12/2026: PR tsumind-ui-flutter #55 (CI xanh, làn B, 2 tệp nhạy cảm đã rà): lệnh `--gop` bị từ chối; `--thu` thì chạy được.

## 4. Bài học rút ra

- Ở auto mode, bộ phân loại dựa vào `autoMode.allow`, không chỉ `permissions.allow`. Ủy quyền viết trong chat không mở được hành động bộ phân
  loại xếp vào nhóm "tự duyệt"; đừng thử lại nhiều lần - lập phiếu và đưa lệnh `! ...` cho chủ dự án.

## 6. Tiêu chí xong

- Một PR làn B của agent được `duyet-pr.py --gop` gộp ở auto mode mà chủ dự án không phải gõ tay.

## 7. Kết quả (phiên nhận điền)

- 05/12/2026, phiên điều phối (`13.38.0`): mẫu quyền máy có các dòng `autoMode.allow` (gồm `duyet-pr.py`, `duyet-moi-truong.py`);
  README `agent-hooks` mục "Giới hạn đã biết" ghi rõ allow trong `permissions` không đủ ở auto mode. `ap-mau-quyen.py` chưa ghi khối
  `autoMode` (bộ phân loại chặn agent sửa công cụ này) ⇒ [OWNER] thêm tay các dòng `autoMode.allow` từ mẫu, hoặc cho phép agent sửa
  `ap-mau-quyen.py`. Tiêu chí xong (PR làn B gộp ở auto mode) kiểm sau khi áp.
- 05/12/2026 (tsudev-ui-flutter báo): chủ dự án đã tự thêm tay một dòng `autoMode.allow` cho `duyet-pr.py` lúc 09:48 05/12 (có sao lưu);
  sau đó `duyet-pr.py --gop` chạy được ở auto mode (tsumind-ui-flutter PR #56, #57) ⇒ **tiêu chí xong ĐẠT**. Lưu ý khi sửa `ap-mau-quyen.py`
  ghi `autoMode`: kiểm trùng dòng `duyet-pr.py` đã thêm tay (ghi vào mục [OWNER] của Phase AD22).
