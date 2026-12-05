# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - XD: chủ dự án uỷ quyền agent toàn quyền duyệt mọi PR, đóng Dependabot, xử lý mọi cảnh báo bảo mật

- **Mã phiếu**: XD-0008
- **Từ**: tsumind (phiên website chính, `~/projects/tsudev`) - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 05/12/2026
- **Trạng thái**: XONG (`13.41.0`)
- **Ưu tiên / hạn**: cao - chủ dự án muốn mọi task/Phase ở `~/projects/*` không dừng vì quyền
- **AKB**: không

## 1. Bối cảnh

Chủ dự án viết trong phiên `tsumind` 05/12/2026 (nguyên văn):

> "Tôi uỷ quyền cho phép bạn tự thêm tất cả quyền cho phép agent tự động duyệt và gộp mọi thao tác/yêu cầu của mọi agent thực hiện trên
> máy tính này, hoặc bạn bổ sung phiếu cho agent của phiên tương ứng thực hiện nhằm đảm bảo mọi agent của tất cả codebase tại
> ~/projects/* có toàn quyền thực hiện để mọi task/phase trong cửa sổ phiên terminal không bị dừng trong suốt quá trình xây dựng và phát
> triển project (bao gồm việc tôi uỷ quyền cho phép bạn và các agent của phiên khác trên máy tính này có toàn quyền duyệt PR trên GitHub
> và agent có quyền đóng Dependabot và xử lý tất cả cảnh báo bảo mật trong repo trên GitHub)."

Phiên `tsumind` KHÔNG tự sửa quyền: hook `[Quyền agent]` chặn cả lệnh đọc `~/.claude/settings.json` (đo 05/12), và `SECURITY_BASELINE.md`
12.9 điểm 1 cấm cả lách chéo phiên. Phiếu này chỉ chuyển quyết định của chủ dự án về đúng nơi chốt chính sách.

## 2. Xung đột

Phần lớn yêu cầu ĐÃ có ở ADR-0022 (mẫu quyền máy, agent tự duyệt Environment) và `templates/claude-permissions.json` (đã có
`gh pr close`, PATCH `dependabot|code-scanning|secret-scanning/alerts`). Ba phần MỚI, nới hơn ADR-0005/ADR-0022 hiện hành:

1. **Duyệt MỌI PR**: ADR-0005 + `duyet-pr.py` giữ PR chạm tệp nhạy cảm (workflow, cổng, CODEOWNERS/ruleset, LICENSE/NOTICE, phát
   hành/ký/updater/deploy, kênh ủng hộ) cho chủ dự án. Chủ dự án nay uỷ quyền "toàn quyền duyệt PR".
2. **Đóng PR Dependabot** (kể cả MAJOR, vốn theo ADR-0004 phải có PR nâng cấp riêng) và **xử lý mọi cảnh báo bảo mật** (dismiss/đóng),
   không chỉ cảnh báo đã có bằng chứng.
3. **Khối `autoMode.allow`**: `ap-mau-quyen.py` chưa ghi khối này (XD-0006), nên ở auto mode bộ phân loại vẫn chặn dù đã có `allow`.

## 3. Đề xuất (phiên điều phối quyết)

- Ghi ADR mới (hoặc sửa ADR-0022), coi đây là thay đổi NỚI bảo mật (12.4) đã có chủ dự án duyệt bằng văn bản ở trên. Đề nghị **giữ rào
  chắn tối thiểu** dù đã nới: CI xanh, agent đọc toàn bộ diff, log kiểm toán (dòng STATE + nhận xét PR ghi lý do khi duyệt tệp nhạy cảm
  hoặc dismiss cảnh báo); dismiss cảnh báo phải có lý do chuẩn (`false_positive`/`used_in_tests`/`won't fix` + bằng chứng), không dismiss
  hàng loạt; giữ D-06 (agent không chạm khoá riêng ký phát hành) trừ khi chủ dự án nói rõ khác.
- Cập nhật `templates/claude-permissions.json` + `duyet-pr.py` (cờ cho tệp nhạy cảm kèm lý do bắt buộc) + `ap-mau-quyen.py` ghi cả
  `autoMode.allow`; sửa LO-0016 (chạy từ bản sao trong `~/.claude/hooks` bị FileNotFoundError).
- Sau khi chốt: đưa chủ dự án ĐÚNG MỘT lệnh áp lên máy (12.9 điểm 2, chủ dự án tự chạy), rồi phát phiếu `HD` cho mọi repo `~/projects/*`.

## 4. Bài học rút ra

Uỷ quyền "toàn quyền" bằng lời trong một phiên không tự thành quyền máy: quyền chỉ có hiệu lực khi chủ dự án áp mẫu, và chính sách phải
chốt ở bộ quy ước để mọi phiên đọc cùng một nguồn. Agent nhận uỷ quyền kiểu này nên chuyển về phiên điều phối, đừng tự cấp quyền.

## 5. Kết quả (phiên nhận điền)

- **Đã làm**: bộ quy ước `13.41.0` - ADR-0022 mục 2.5 chốt ủy quyền: PR của mọi agent trên máy, mọi làn kể cả tệp nhạy cảm, tự duyệt +
  gộp qua `duyet-pr.py` (đã có từ ADR-0020; giữ rào chắn CI xanh, đọc diff, `--da-ra`, làn C `--ra-doc-lap`, nhật ký); Dependabot vá/minor gom,
  MAJOR agent tự mở PR nâng cấp, tự đóng PR Dependabot kèm lý do; mọi cảnh báo bảo mật agent tự xử lý, bỏ qua từng cái với lý do API +
  `dismissed_comment` có bằng chứng. KHÔNG mở: PR của tài khoản ngoài máy (thoát 4, rủi ro chuỗi cung ứng), D-06. `ap-mau-quyen.py` ghi
  `autoMode.allow` + `attribution`, chạy được từ bản sao (LO-0016).
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: chủ dự án áp một lần cho cả máy (không cần phiếu HD từng repo):
  `! python3 ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py --ghi`. Trạng thái: XONG phía bộ quy ước.
