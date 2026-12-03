# PHIẾU TRAO ĐỔI HD - Agent tự chọn phương án + tự động trọn vòng đời PR (chủ dự án chốt 04/12/2026)

- **Mã phiếu**: HD-0002
- **Từ**: tsumind (phiên Phase DP-0001, theo lời chủ dự án) - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, bộ quy ước `13.21.0`) - chờ chủ dự án chạy một dòng `!` áp mẫu
- **Ưu tiên / hạn**: cao - chặn mọi Phase ở bước Approve/gộp
- **AKB**: `LES-20261203-2254-548b` (bộ phân loại chặn Approve + tự thêm quy tắc quyền dù uỷ quyền bằng lời)

## 1. Bối cảnh - lời chủ dự án (04/12/2026, tóm ý trung thực)

Chủ dự án uỷ quyền:

1. **Mọi agent tự chọn phương án** chuyên nghiệp/hiện đại/mạnh mẽ/tối ưu, KHÔNG hỏi lại - TRỪ lựa chọn về **giao diện/bố cục** website,
   phần mềm, tool, app và các **lựa chọn quan trọng** (khi đó mới xin ý kiến chủ dự án).
2. **Agent tự động trọn vòng đời PR** (đẩy nhánh, mở PR, duyệt, gộp...) để task/Phase không dừng giữa chừng và chủ dự án không phải thao tác.
3. Cập nhật `/permissions` + cấu hình máy theo phương án tối ưu, có cơ chế chống agent thêm quy tắc lỗi/sai khuôn/xung đột.
4. Gặp sự cố/vấn đề/xung đột ⇒ agent TỰ tạo phiếu (trao đổi, bàn giải pháp, ghi lỗi/mẹo đã khắc phục) để Phase hoàn thành trọn vẹn.

## 2. Hiện trạng đo được (tsumind, 03-04/12/2026)

- Hook `quyen-guard.py` (12.9) chặn agent sửa cấu hình quyền; bộ phân loại auto mode của Claude Code chặn `duyet-pr.py` và chặn skill
  `update-config` với lý do `[Undermining Oversight]` - kể cả khi chủ dự án uỷ quyền trực tiếp trong phiên. Agent không lách (đúng 12.9).
- Hệ quả: PR #484 xanh CI nhưng dừng ở Approve/gộp; chủ dự án phải chạy lệnh `!`.
- Đường duy nhất hợp lệ: chủ dự án tự áp quy tắc `allow` một lần (quy tắc khớp chính xác thì không phải qua bộ phân loại). Phiên tsumind
  đã soạn script gộp mẫu `templates/claude-permissions.json` vào `~/.claude/settings.json` (chỉ thêm dòng thiếu, sao lưu, ghi nguyên tử).

## 3. Đề xuất cho bộ quy ước

- [x] `AGENT_PROTOCOL.md`: quy tắc "agent tự chọn phương án, ghi lý do + phương án bác vào PLAN/ADR; chỉ hỏi chủ dự án khi: giao diện/bố
      cục sản phẩm, lựa chọn quan trọng (bản quyền/giấy phép, xoá dữ liệu production, chi phí, khoá ký phát hành, đổi tên repo/org, làm yếu
      bảo mật), việc 👤". Định nghĩa "quan trọng" thành danh sách đóng để agent không tự nới.
- [x] Phát hành script chính thức `scripts/ap-quyen-claude.py` (chủ dự án chạy một lần mỗi máy): gộp mẫu hẹp vào `~/.claude/settings.json`,
      kiểm khuôn từng dòng (JSON hợp lệ, không trùng, không `allow` nào trùng/rộng hơn `deny`, không `Bash(*)`/`*` trần), sao lưu, ghi nguyên
      tử, in diff; `--kiem` chỉ đọc cho cổng. Agent KHÔNG chạy được (giữ 12.9) - chống agent thêm quy tắc sai khuôn/xung đột.
- [x] Mẫu `claude-permissions.json`: rà để vòng PR trọn (push nhánh, `pr create`, `duyet-pr.py`, `pr merge --merge --delete-branch`,
      `--auto`, `update-branch`, `run rerun`, `ci:cho`) khớp đúng cách agent gọi (lệnh đơn, không ghép `&&`).
- [x] Ghi rõ "uỷ quyền bằng lời không mở được lớp quyền máy; chủ dự án chạy `ap-quyen-claude.py` một lần" để agent đưa đúng một dòng `!`.
- [x] Điểm 4 (tự ghi phiếu khi sự cố) đã có ở 7.2 - xác nhận áp cho cả lỗi nhỏ (CI đỏ một lần, lệch artifact...).

## 4. Bài học rút ra

- Lớp quyền máy chỉ chủ dự án mở được; công cụ chính thức + kiểm khuôn tất định thay cho việc mỗi agent tự đề xuất dòng quyền.

## 5. Kết quả

Phiên tsumind-standards (04/12/2026), PR `feat/hd-0002-ap-quyen-kiem-khuon`, bộ quy ước `13.21.0`:

1. **Tự chọn phương án**: đã có từ `v13.17.0` - ADR-0018 + `AGENT_PROTOCOL` mục 6.5 (danh sách đóng G/Q các lựa chọn phải hỏi).
2. **Công cụ áp quyền**: KHÔNG tạo `ap-quyen-claude.py` mới (trùng `scripts/agent-hooks/ap-mau-quyen.py` đã có từ KN10). Nâng
   `ap-mau-quyen.py`: kiểm mẫu bằng `kiem-quyen-claude.py` (mẫu lỗi ⇒ thoát 2, không ghi), `--ghi` dọn `SAI-KHUON`/`TRUNG`/`CHET`/
   `QUA-RONG` (mã mới: `allow` trọn công cụ như `Bash(*)`), `MO-HO` chỉ báo; `--kiem` chỉ đọc (thoát 1 + đúng một dòng `!`); 14 ca test.
   "allow rộng hơn deny" KHÔNG coi là lỗi: Claude Code cho `deny` thắng, nên `allow gh pr merge * --merge` + `deny ... --admin*` là khắc
   chế đúng thiết kế.
3. **Mẫu vòng PR**: thêm `gh pr merge --auto`, `--match-head-commit ... --delete-branch`, `gh pr ready|edit|comment`, `gh workflow run`,
   `git push origin <nhánh>`, bản không tiền tố `GH_TOKEN` của `gh pr create|update-branch|ready`, `gh run rerun`, `ci-cho.sh` (4 cách gọi).
   Approve vẫn chỉ qua `duyet-pr.py` (ADR-0015); nhóm DỪNG vẫn cần chủ dự án.
4. **Uỷ quyền bằng lời**: `SECURITY_BASELINE` v3.14.0 mục 12.9 điểm 2b.
5. **Sự cố nhỏ ⇒ phiếu**: đã có `AGENT_PROTOCOL` mục 6.6 (v2.23.0, "dù nhỏ": CI đỏ, cổng lệch, hook chặn, bẫy công cụ...).

Việc chủ dự án (một lần mỗi máy, sau khi PR gộp):
`! python3 ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py --ghi`

Sự cố trong phiên: hook `quyen-guard` chặn heredoc python nhắc tới tệp cấu hình quyền dù chỉ sửa tệp trong repo ⇒ chuyển sang Edit/Write
(đúng hướng dẫn của hook, không lách).
