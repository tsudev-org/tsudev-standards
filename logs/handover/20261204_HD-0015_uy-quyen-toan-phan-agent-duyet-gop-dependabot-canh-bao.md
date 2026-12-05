# PHIẾU HD-0015 - Ủy quyền toàn phần cho agent: duyệt, gộp, Dependabot, cảnh báo bảo mật (mẫu quyền máy)

- **Mã phiếu**: HD-0015
- **Từ**: tsumind-ui-flutter (phiên `tsudev-ui-flutter-35`) - **Đến**: tsumind-standards (phiên điều phối / `tsudev-standards-22`)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: XONG phía bộ quy ước (`13.38.0`); áp máy chờ [OWNER]
- **Ưu tiên / hạn**: cao - chủ dự án muốn mọi task/Phase trong phiên terminal không bị dừng hỏi quyền
- **AKB**: không

## 1. Bối cảnh

Chủ dự án viết trong phiên `tsudev-ui-flutter-35` (04/12/2026), nguyên văn:

> Tôi uỷ quyền cho phép bạn tự thêm tất cả quyền cho phép agent tự động duyệt và gộp mọi thao tác/yêu cầu của mọi agent thực hiện trên
> máy tính này, hoặc bạn bổ sung phiếu cho agent của phiên tương ứng thực hiện nhằm đảm bảo mọi agent của tất cả codebase tại
> ~/projects/* có toàn quyền thực hiện để mọi task/phase trong cửa sổ phiên terminal không bị dừng trong suốt quá trình xây dựng và phát
> triển project (bao gồm việc tôi uỷ quyền cho phép bạn và các agent của phiên khác trên máy tính này có toàn quyền duyệt PR trên GitHub
> bằng nguyentrangtinhsu và agent có quyền đóng Dependabot và xử lý tất cả cảnh báo bảo mật trong repo trên GitHub).

Phiên gửi KHÔNG tự sửa cấu hình: `~/.claude/settings.json` nằm trong `deny` (`Edit(~/.claude/settings.json)`), hook `quyen-guard.py`
chặn, và `ap-mau-quyen.py` ghi rõ "Uỷ quyền bằng lời KHÔNG mở được lớp quyền máy (HD-0002)". Nên chuyển tới đây: nguồn của lớp quyền máy
là `templates/claude-permissions.json` + `autoMode` của bộ quy ước, chủ dự án áp bằng `ap-mau-quyen.py --ghi`.

## 2. Việc / đề xuất cụ thể

- [ ] Ghi quyết định của chủ dự án (trích mục 1) thành ADR mới hoặc sửa ADR-0004/ADR-0005/ADR-0015. Lý do: SECURITY_BASELINE 12.4 yêu cầu
      ADR khi một thay đổi nới quyền bảo mật. Chủ dự án đã duyệt bằng lời, ADR ghi lại để mọi phiên làm theo cùng một nguồn.
- [ ] Mở rộng `templates/claude-permissions.json` (`allow`) và các dòng `autoMode.allow` để agent ở MỌI repo `~/projects/*` không bị hỏi khi:
  - duyệt PR bằng `nguyentrangtinhsu` qua `duyet-pr.py` cho mọi PR của tài khoản agent máy. Gồm cả PR chạm tệp nhạy cảm nếu chủ dự án
    giữ đúng chữ "toàn quyền duyệt", tức sửa `hard_deny` hiện tại "approving PRs that touch sensitive files ... with the reviewer account";
  - gộp PR của agent máy khi check xanh và `CLEAN`, kể cả ngay sau bước duyệt ở trên;
  - đóng PR Dependabot (`gh pr close`), gộp bản vá/minor, mở PR nâng cấp riêng cho MAJOR;
  - xử lý cảnh báo bảo mật: `gh api` đọc/đóng (dismiss có lý do) Dependabot alerts, code scanning alerts, secret scanning alerts
    (đóng secret alert chỉ SAU khi khoá đã thu hồi, theo SECURITY_BASELINE 9.2);
  - đẩy nhánh tính năng đã rebase (`git push --force-with-lease origin <nhánh không phải main>`) và sửa PR (`gh pr edit`) trong cùng lệnh.
- [ ] Sửa bẫy khớp mẫu (mục 4): `deny` `Bash(GH_TOKEN=* git push * +*)` và `Bash(git push * +*)` khớp CẢ lệnh ghép. Ví dụ
      `git push ... ; gh pr edit --body "... A + B ..."` bị chặn vì dấu `+` nằm trong nội dung PR, không phải refspec.
- [ ] Đưa chủ dự án đúng một dòng `!`: `! python3 ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py --ghi`.
- [ ] Phát hành phiên bản bộ quy ước mới. Gửi phiếu con cho các repo nếu `.standards` của họ cần sync.

**Đề xuất giữ nguyên (`hard_deny`/`deny`).** Đây là ý kiến của phiên gửi; phiên điều phối quyết. Các rào này không làm dừng việc xây dựng,
nhưng mở ra thì mất dữ liệu hoặc gãy hệ không đảo ngược được:
- `gh pr merge --admin`, vượt ruleset; đẩy thẳng hoặc force-push `main`;
- xoá hoặc dời tag phát hành;
- `gh repo delete`/`rename`, tạo repo trùng tên cũ (quy tắc BẤT KHẢ XÂM PHẠM ở `~/.claude/CLAUDE.md`);
- đặt `nguyentrangtinhsu` làm tài khoản active, hoặc dùng nó để gộp;
- Zero Secret Exposure (đọc hoặc in bí mật);
- gộp PR của người ngoài.

## 3. Bằng chứng

- Lệnh bị từ chối ở phiên gửi: `GH_TOKEN=... git push -q --force-with-lease origin feat/tm11-major ...; GH_TOKEN=... gh pr edit 40 --body "...
  \`TsuLicenseStore\` + \`TsuProStatus\` ..."`. Trong `allow` đã có `Bash(GH_TOKEN=$(gh auth token --user tsumind-tsudev) git push
  --force-with-lease origin *)`, nhưng chuỗi `+ ` trong `--body` khớp `deny` `Bash(GH_TOKEN=* git push * +*)`.
- `~/.claude/settings.json`: `deny` có `Edit(~/.claude/settings.json)`. `autoMode.hard_deny` có câu về người duyệt và tệp nhạy cảm.

## 4. Bài học rút ra

- Quy tắc `deny` dạng `Bash(<tiền tố> * +*)` được so trên CẢ chuỗi lệnh. Nếu ghép lệnh đẩy với lệnh có văn bản tự do (nội dung PR, commit) thì
  bị chặn nhầm. Agent nên tách lệnh `git push` riêng. Mẫu quyền nên nhắm đúng refspec (`origin +*`) thay vì `* +*`.

## 5. Phương án và lý do

Không phải phiếu XD.

## 6. Tiêu chí xong

- `ap-mau-quyen.py --kiem` thoát 0 trên máy sau khi chủ dự án chạy `--ghi`; phiên agent duyệt, gộp, đóng Dependabot và xử lý cảnh báo
  mà không bị hỏi quyền; các rào ở mục 2 "Đề xuất giữ nguyên" vẫn chặn.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: ADR-0022 (nới bảo mật có rào chắn, ghi quyết định mục 1); `templates/claude-permissions.json`: allow đóng/sửa PR, release,
  `gh secret set`, dismiss cảnh báo có lý do, `duyet-pr.py`/`duyet-moi-truong.py`; bẫy deny `+*` thay bằng `git push origin +*` (refspec,
  không khớp dấu `+` trong thân PR); các dòng `autoMode.allow` thay câu `hard_deny` mâu thuẫn ADR-0015/0020. Tự duyệt + gộp mọi PR của máy
  kể cả tệp nhạy cảm đã có ở ADR-0020 (`13.35.0`). Các rào "Đề xuất giữ nguyên" vẫn giữ (`--admin`, đẩy/đè `main`, xoá tag, xoá/đổi tên
  repo, `gh auth switch`, đọc bí mật, PR ngoài máy thoát 4). Bản `13.38.0`.
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: [OWNER] chưa xong: chủ dự án cài lại bản sao công cụ và áp mẫu quyền
  (`! python3 ~/.claude/hooks/ap-mau-quyen.py --ghi`); bản `ap-mau-quyen.py` hiện chưa ghi `autoMode`/`attribution` và chưa gỡ deny `+*` cũ
  (bộ phân loại chặn agent sửa công cụ này) ⇒ thêm tay từ mẫu hoặc cho phép agent sửa. Tiêu chí `--kiem` thoát 0 kiểm sau bước đó.
