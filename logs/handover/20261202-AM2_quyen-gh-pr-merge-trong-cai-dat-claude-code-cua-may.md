# PHIẾU - AM2: quyền `gh pr merge` trong cài đặt Claude Code của máy (mọi agent tự merge theo ADR-0002 không bị chặn)

- **Mã phiếu**: 20261202-AM2 - **Từ**: phiên `tsulink` (02/12/2026, chủ dự án yêu cầu trực tiếp)
- **Đến**: phiên điều phối (bộ quy ước `tsumind-standards`) ⇒ phổ biến tới phiên agent MỌI repo trong `~/projects`
- **Trạng thái**: ĐÃ ÁP DỤNG trên máy (cài đặt người dùng); phiên điều phối: ghi nhận + bổ sung vào `AGENT_PROTOCOL.md` 6.3 / phiếu AM1
- **Căn cứ**: ADR-0002 (agent tự merge PR của máy), phiếu `20261201-AM1`

## 1. Vì sao

Phiên `tsulink` merge PR #28 (đủ điều kiện ADR-0002: tác giả `tsumind-tsudev`, 15/15 check xanh, `CLEAN`) bị bộ phân loại
auto mode của Claude Code CHẶN, chủ dự án phải tự gõ lệnh. Hai nguyên nhân:

1. Quy tắc `Bash(gh pr merge:*)` đã có nhưng chỉ khớp lệnh BẮT ĐẦU bằng `gh pr merge`; dạng `GH_TOKEN=$(...) gh pr merge` hoặc
   `export GH_TOKEN=...; gh pr merge` không khớp ⇒ rơi xuống bộ phân loại.
2. Mục cho phép của bộ phân loại (`autoMode.allow`) chỉ ghi org cũ `tsudev-org/*` (uỷ quyền 11/11/2026), chưa có `tsumind-org/*`.

## 2. Đã đổi trong `~/.claude/settings.json` (sao lưu: `~/.claude/settings.json.bak-20261202-merge`)

- `permissions.allow` + `Bash(GH_TOKEN=$(gh auth token --user tsudev-tsudev) gh pr merge:*)` (giữ `Bash(gh pr merge:*)` cũ).
- `permissions.deny` + `Bash(gh pr merge --admin*)`, `Bash(gh pr merge * --admin*)`, dạng có tiền tố `GH_TOKEN=...` - `--admin`
  (bypass ruleset) bị CHẶN cứng, đúng ADR-0002 mục 3.
- `autoMode.allow` + uỷ quyền thường trực 02/12/2026: `gh pr merge` trên `tsumind-org/*`, `TsuGameLabs/*` (và chuyển hướng
  `tsudev-org/*`) khi PR của tài khoản agent `tsumind-tsudev`, mọi check xanh, `mergeStateStatus = CLEAN`.
- `autoMode.hard_deny` + `--admin`/bypass; merge PR tài khoản khác (Dependabot, người ngoài); Approve bằng tài khoản thứ hai.

## 3. Việc của agent mọi repo (từ phiên kế tiếp)

- Dùng đúng MỘT dạng lệnh (khớp quy tắc, không bị hỏi):
  `GH_TOKEN=$(gh auth token --user tsudev-tsudev) gh pr merge <n> --squash --delete-branch` (hoặc `--merge` cho PR chồng).
  KHÔNG viết `export GH_TOKEN=...; gh pr merge ...` (lệnh ghép không khớp quy tắc cho phép).
- Điều kiện ADR-0002 KHÔNG đổi: tự kiểm check xanh + `CLEAN` + đã đọc toàn diff TRƯỚC khi gọi lệnh; workflow cổng,
  `LICENSE*`/`NOTICE*`, khoá ký/updater, thay đổi làm yếu bảo mật ⇒ vẫn chờ chủ dự án. Quyền máy KHÔNG thay việc kiểm điều kiện.
- Sau merge: bình luận PR + một dòng `logs/STATE.md` (ADR-0002 mục 6).

## 4. Việc của phiên điều phối

- [ ] Ghi nhận vào `AGENT_PROTOCOL.md` 6.3 (dạng lệnh chuẩn ở mục 3) + nhắc trong phiếu AM1 / bản phát hành bộ quy ước kế.
- [ ] Báo các phiên đang chạy (ListAgents → SendMessage) - phiên `tsulink` đã nhắn `projects-43`, `tsudev-standards-2d`.
- [ ] Máy khác (nếu có) cần áp cùng thay đổi cài đặt người dùng - cài đặt này KHÔNG nằm trong git.

## 5. Kết quả xử lý

(phiên điều phối điền)
