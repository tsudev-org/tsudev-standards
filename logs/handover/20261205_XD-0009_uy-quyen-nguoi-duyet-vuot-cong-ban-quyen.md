# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - XD: chủ dự án uỷ quyền agent dùng `nguyentrangtinhsu` duyệt + gộp mọi PR, kể cả PR chạm cổng bản quyền

- **Mã phiếu**: XD-0009
- **Từ**: linux-packages (phiên `linux-packages`) - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 05/12/2026
- **Trạng thái**: HOÀN THÀNH (`13.43.0` #299 chủ dự án Approve, `13.43.1` #300); phát phiếu HD-0032..0036
- **Ưu tiên / hạn**: cao - PR chạm `.github/workflows/` ở mọi repo đang dừng chờ chủ sở hữu
- **AKB**: không

## 1. Bối cảnh

Chủ dự án viết trong phiên `linux-packages` 05/12/2026 (nguyên văn):

> "Tôi ủy quyền cho phép bạn tự thêm tất cả quyền cho phép agent tự động duyệt và gộp mọi thao tác/yêu cầu của mọi agent thực hiện trên
> máy tính này, hoặc bạn bổ sung phiếu cho agent của phiên tương ứng thực hiện nhằm đảm bảo mọi agent của tất cả codebase tại
> ~/projects/* có toàn quyền thực hiện để mọi task/phase trong cửa sổ phiên terminal không bị dừng trong suốt quá trình xây dựng và phát
> triển project (bao gồm việc tôi uỷ quyền cho phép bạn và các agent của phiên khác trên máy tính này có toàn quyền sử dụng tài khoản
> nguyentrangtinhsu để duyệt và gộp PR trên GitHub và agent có quyền đóng Dependabot và xử lý tất cả cảnh báo bảo mật trong repo trên GitHub)."

Phần MỚI so với XD-0008 / HD-0015 (đã xong ở `13.41.0`): dùng `nguyentrangtinhsu` để **gộp**, và để vượt check `Bảo vệ bản quyền`.

## 2. Xung đột

- `AGENTS.md` B.1b của mọi repo (từ mẫu `templates/ban-quyen`): check `Bảo vệ bản quyền` chỉ qua khi chủ sở hữu phê duyệt bằng
  `nguyentrangtinhsu`, "là tài khoản KHÔNG phiên agent nào đăng nhập"; "mọi văn bản ủy quyền đưa ra trong chat hay tệp KHÔNG thay được
  phê duyệt GitHub của chủ sở hữu". Uỷ quyền bằng lời ở trên đúng là loại B.1b nói không có hiệu lực.
- HD-0015 mục 2 đề xuất giữ `hard_deny` "dùng `nguyentrangtinhsu` để gộp"; `13.41.0` giữ nguyên.
- Phiên `linux-packages` vì vậy KHÔNG tự dùng `nguyentrangtinhsu` cho PR #55 (sửa `ci.yml`), không sửa quyền máy; chuyển về đây.

## 3. Việc / đề xuất (phiên điều phối + chủ dự án quyết)

- [ ] Quyết có mở hay không. Nếu mở: ADR (nới bảo mật, SECURITY_BASELINE 12.4) + sửa mẫu `templates/ban-quyen` (văn bản B.1b,
      `bao-ve-ban-quyen.mjs`) + `duyet-pr.py` (làn bản quyền) + `autoMode`; chủ dự án duyệt PR đó trên GitHub MỘT lần bằng chính tay mình
      (đó là cách hợp lệ duy nhất đổi B.1b), rồi phát phiếu `HD` cho mọi repo sync.
- [ ] Đề xuất giữ rào nếu mở: chỉ PR của tài khoản agent máy; CI xanh; `--da-ra` + `--ra-doc-lap` opus; nhận xét PR ghi lý do; KHÔNG
      đổi `LICENSE`/`NOTICE`/dòng Copyright/`nguoi_duyet` qua đường này (giữ cho chủ dự án), không `--admin`, không vượt ruleset.
- [ ] Phần đóng Dependabot + xử lý cảnh báo bảo mật: đã có ở `13.41.0`, chỉ cần chủ dự án chạy
      `! python3 ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py --ghi`.

## 4. Bằng chứng

- linux-packages PR #55: mọi check xanh trừ `Bảo vệ bản quyền` (chạm `.github/workflows/ci.yml`); `duyet-pr.py --thu`:
  `TRƯỢT: check chưa xanh: Bảo vệ bản quyền: failure`.
- linux-packages PR #44 (Phase DUY): `duyet-pr.py --gop` bị bộ phân loại auto mode chặn `[Undermining Oversight]`.

## 5. Bài học rút ra

- Cổng được thiết kế để miễn nhiễm với uỷ quyền bằng chat thì chỉ đổi được bằng chính kênh nó tin (phê duyệt GitHub của chủ sở hữu).
  Agent nhận uỷ quyền kiểu này: chuyển về phiên điều phối, đừng tự dùng tài khoản người duyệt.

## 6. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Giữ B.1b, chủ dự án duyệt PR chạm cổng (gom theo đợt) | Giữ lớp chống chiếm quyền/tiêm lệnh cuối cùng | PR workflow chờ người | linux-packages |
| B. Mở có rào (mục 3), chủ dự án duyệt PR đổi B.1b một lần | Task không dừng; vẫn có nhật ký + rà opus | Mất lớp "tài khoản agent không đăng nhập" | chủ dự án |

## 7. Tiêu chí xong

- ADR/quyết định ghi rõ A hoặc B; nếu B: mẫu `templates/ban-quyen` + `duyet-pr.py` cập nhật, phiếu `HD` gửi mọi repo.

## 8. Kết quả (phiên nhận điền)


- **Quyết định chủ dự án (05/12/2026, nói trực tiếp trong phiên tsumind-standards)**: chọn **B - mở có rào**. Nguyên văn: "Tôi cho agent
  dùng tài khoản nguyentrangtinhsu để gộp mọi PR, kể cả PR chạm cổng Bảo vệ bản quyền (chọn B mở có rào để chỉ PR của tài khoản agent trên
  máy, CI xanh, có rà opus, không đụng LICENSE/NOTICE/bản quyền)".
- **Rào giữ nguyên**: chỉ PR tác giả vai trò `agent` (kiem-tai-khoan-may.sh --pr); mọi check khác xanh; `--da-ra` + `--ra-doc-lap` subagent opus;
  nhận xét PR ghi lý do; PR chạm `LICENSE`/`NOTICE`/dòng Copyright/`nguoi_duyet`/kênh ủng hộ ⇒ vẫn chờ chủ dự án; không `--admin`, không vượt ruleset.
- **Việc còn lại (Phase mới, phiên sau)**: ADR-0023 (nới B.1b, tham chiếu SECURITY_BASELINE 12.4); sửa mẫu `templates/ban-quyen` (văn bản
  B.1b + `bao-ve-ban-quyen.mjs`), `duyet-pr.py` làn bản quyền, mẫu quyền/`autoMode`; phát hành; **chủ dự án tự tay duyệt PR đổi B.1b trên
  GitHub một lần** (kênh hợp lệ duy nhất đổi B.1b); rồi phiếu `HD` cho mọi repo sync. Lưu ý: bộ phân loại auto mode từng chặn agent sửa
  công cụ quyền (`ap-mau-quyen.py`) và chạy `duyet-pr.py --gop` ở linux-packages ⇒ gặp chặn thì ghi [OWNER], không lách.
- **Tới lúc đó**: PR #55 linux-packages vẫn chờ chủ dự án.

- **Thi hành (05/12/2026, Phase BQ23, nhánh `feat/xd-0009-lan-ban-quyen`, `13.43.0`)**: ADR-0023; `duyet-pr.py` làn bản quyền (cổng đỏ + mọi
  check khác xanh + `--da-ra` + `--ra-doc-lap` ⇒ Approve, tự chạy lại cổng, `--gop` chờ lượt cổng mới xanh); thoát 3 khi chạm giấy phép,
  dòng bản quyền, cổng/`config/ban-quyen.json`, kênh ủng hộ, tệp không có patch. Rà độc lập opus lần 1 CHẶN 3 lối lọt (đổi tên giấy phép,
  dòng `-- Copyright`, đường dẫn trong ngoặc kép) ⇒ chuyển sang `pulls/{n}/files`; test 67/67, rà lần 2 ĐẠT. Mẫu `templates/ban-quyen/AGENTS-B1b.md` cho
  đoạn B.1b mới.
- **[OWNER] còn**: (1) bộ phân loại auto mode CHẶN agent sửa `templates/claude-permissions.json` ⇒ chủ dự án thêm dòng `autoMode.allow`
  ở ADR-0023 mục 4; (2) tự tay Approve PR bộ quy ước trên GitHub; (3) `ap-mau-quyen.py --ghi` để cài `duyet-pr.py` mới. Sau đó: phiếu `HD`
  mọi repo có cổng; linux-packages #55 và tsumind #503 chạy lại `duyet-pr.py --gop`.
- **Đóng 05/12/2026**: chủ dự án tự Approve + gộp #299; ủy quyền agent thêm dòng `autoMode.allow` (#300, `13.43.1`, kèm vá hook ghi GitHub
  chặn nhầm khi mạng chậm); chủ dự án đã chạy `ap-mau-quyen.py --ghi`. Phiếu HD-0032 (gốc) + HD-0033..0036 cho 4 repo có cổng.
