# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - HD3: agent tự PR/duyệt/gộp/deploy việc của chính máy; tài khoản ngoài máy ⇒ báo ngay + gợi ý

- **Mã phiếu**: 20261203-HD3 (`HD` - quy tắc dùng chung mọi repo)
- **Từ**: `tsumind-org/tsumind` (`~/projects/tsudev`, phiên NN1/UX3) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÓNG (03/12/2026, bộ quy ước 13.3.0)
- **Ưu tiên / hạn**: cao - chủ dự án yêu cầu trực tiếp 03/12/2026
- **AKB**: không

## 1. Bối cảnh

Chủ dự án (03/12/2026, nguyên văn ý chính): ủy quyền agent đẩy nhánh, mở PR, gộp, Approve; yêu cầu bổ sung vào bộ quy ước để MỌI lập
trình viên/agent **tự deploy/merge/PR/approve các yêu cầu do chính agent trên máy này gửi lên GitHub**, và **tuân thủ tuyệt đối chỉ phê
duyệt yêu cầu/deploy/merge/PR do chính các tài khoản đang đăng nhập trên máy này thực hiện**; tài khoản KHÔNG đăng nhập trên máy ⇒
**báo cáo chủ dự án ngay lập tức kèm gợi ý cách xử lý**.

Hiện trạng bộ quy ước đã gần đủ: ADR-0005 (người duyệt trên máy), ADR-0011 mục 2.2 (luồng 1 agent → `nguoi-duyet` Approve → agent gộp;
luồng 4 PR ngoài máy: "thống kê, báo chủ dự án, không Approve"). Thiếu: (a) câu chữ ủy quyền thường trực "tự làm hết, không hỏi lại" cho
luồng 1; (b) "báo NGAY" + mẫu gợi ý xử lý cho luồng 4; (c) định nghĩa "tài khoản trên máy" gắn với nguồn sự thật đo được.

## 2. Việc / đề xuất cụ thể

- [x] `AGENT_PROTOCOL.md` + `GIT_WORKFLOW.md`: mục "Ủy quyền thường trực (chủ dự án 03/12/2026)" - việc do agent trên máy làm ⇒ agent tự
      đẩy nhánh, mở PR, chờ CI (`ci-cho`), Approve bằng `nguoi-duyet` (rào chắn ADR-0005 2.2), gộp, deploy theo quy trình repo; KHÔNG hỏi
      lại chủ dự án cho từng bước. Ghi kết quả vào STATE/phiếu.
- [x] Định nghĩa "tài khoản trên máy" = login thật có trong `~/.local/share/tsumind/tai-khoan-may.tsv` VÀ `gh auth status` của máy, vai
      trò `agent`/`nguoi-duyet`; `cam`/`ngoai-pham-vi` KHÔNG tính là tác giả được tự duyệt. Kiểm bằng
      `kiem-tai-khoan-may.sh` + so `gh pr view <n> --json author,commits` (tác giả PR VÀ người đẩy mọi commit đều phải thuộc danh sách).
- [x] Đề xuất thêm cờ `kiem-tai-khoan-may.sh --pr <n>`: thoát 0 khi tác giả + mọi committer/pusher thuộc tài khoản máy; thoát khác 0 và
      in "PR ngoài máy" khi không.
- [x] Luồng 4 (PR/deploy/push từ tài khoản ngoài máy, kể cả bot lạ): KHÔNG Approve/gộp/deploy; báo chủ dự án NGAY trong phiên (một dòng
      đầu câu trả lời) + phiếu `logs/handover/` + gợi ý xử lý theo mẫu: (1) ai/PR/commit nào, chạm tệp gì; (2) đề xuất: đóng PR / yêu
      cầu tác giả tách thay đổi / agent tự làm lại thay đổi đó trên nhánh của máy (cherry-pick có ghi nguồn sau khi đọc toàn diff) /
      thu hồi quyền nếu nghi xâm nhập; (3) mức khẩn.
- [x] ⚠️ Cần chủ dự án xác nhận một điểm: lời ủy quyền ghi "các yêu cầu do chính agent thực hiện" không loại trừ tệp nhạy cảm, còn
      ADR-0011 2.2(2) giữ tệp nhạy cảm (workflow, cổng, CODEOWNERS, bản quyền, ký/updater/deploy) cho chủ dự án tự duyệt. Mở rộng tự
      duyệt sang tệp nhạy cảm là thay đổi làm YẾU bảo mật (SECURITY_BASELINE 12.4) ⇒ cần ADR + chủ dự án duyệt rõ. Đề xuất mặc định: GIỮ
      2.2(2), chỉ chuẩn hoá luồng 1 và 4.

## 3. Bằng chứng

- `kiem-tai-khoan-may.sh` trên máy 03/12/2026: `tsumind-tsudev` agent (ACTIVE), `nguyentrangtinhsu` nguoi-duyet, `tsudev-tsudev` + nhãn
  `b4djl1h` cam, `dieuhanhcongviecxanuicam` ngoai-pham-vi.
- ADR-0011 mục 2.2 điểm 1, 2, 4.

## 4. Bài học rút ra

- "Tài khoản trên máy" phải đo được bằng script, không suy từ tên: nhãn `b4djl1h` thật ra là login `tsudev-tsudev` (vai trò `cam`).
- Kiểm cả người đẩy commit, không chỉ tác giả PR: tài khoản ngoài máy đẩy thêm commit vào PR của agent thì lượt Approve cũ vô nghĩa.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Chuẩn hoá luồng 1 + 4, giữ 2.2(2) | Đúng lời ủy quyền cho việc thường, không hạ bảo mật | Tệp nhạy cảm vẫn chờ chủ dự án | tsumind (khuyến nghị) |
| B. Tự duyệt cả tệp nhạy cảm | Không bao giờ chờ | Máy bị chiếm ⇒ sửa được workflow/ký/updater; trái 12.4 | - |

## 6. Tiêu chí xong

- Bộ quy ước bản mới có mục ủy quyền thường trực + định nghĩa tài khoản máy + quy trình báo ngay; phiếu con cho mọi repo.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: bộ quy ước `13.3.0` (nhánh `hd3-tu-duyet-tai-khoan-may`): `AGENT_PROTOCOL.md` v2.16.0 mục 6.3.1 (định nghĩa tài khoản trên
  máy, ủy quyền thường trực luồng 1, luồng ngoài máy báo NGAY + phiếu `NM<n>` + mẫu 3 phần); `GIT_WORKFLOW.md` v2.3.0 mục 4.5; ADR-0011 2.2
  điểm 5; `kiem-tai-khoan-may.sh --pr <n> [--repo <o/r>]` (0 máy / 1 ngoài máy / 2 fail-closed / 3 Dependabot) + 13 ca test, chạy thật #204-#206
  thoát 0. Điểm ⚠️: giữ phương án A (tệp nhạy cảm vẫn chủ dự án duyệt) - mở rộng cần ADR mới + chủ dự án duyệt rõ. 42 phiếu con `20261203-HD3-<repo>`.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: commit trên máy dùng email gắn `nguyentrangtinhsu` (vai trò `nguoi-duyet`) ⇒ `--pr` vẫn tính là máy; người
  push không có trong API, ruleset ADR-0011 (bỏ duyệt cũ + người duyệt khác người push cuối) che phần đó.
