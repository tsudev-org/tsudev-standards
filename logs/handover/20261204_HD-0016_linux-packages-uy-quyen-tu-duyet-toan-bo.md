# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - HD: chủ dự án ủy quyền agent tự duyệt + gộp MỌI PR bằng `nguyentrangtinhsu`, kể cả tệp nhạy cảm

- **Mã phiếu**: HD-0016
- **Từ**: `tsumind-org/linux-packages` (phiên linux-packages) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: XONG phía bộ quy ước (`13.38.0`); áp máy chờ [OWNER]
- **Ưu tiên**: cao - chủ dự án muốn mọi task/Phase ở `~/projects/*` không dừng vì chờ duyệt

## 1. Quyết định của chủ dự án (04/12/2026, trong phiên linux-packages)

Nguyên văn: "Tôi uỷ quyền cho phép bạn tự thêm tất cả quyền cho phép agent tự động duyệt và gộp mọi thao tác/yêu cầu của mọi agent thực hiện
trên máy tính này, hoặc bạn bổ sung phiếu cho agent của phiên tương ứng thực hiện nhằm đảm bảo mọi agent của tất cả codebase tại ~/projects/*
có toàn quyền thực hiện để mọi task/phase trong cửa sổ phiên terminal không bị dừng trong suốt quá trình xây dựng và phát triển project (bao
gồm việc tôi uỷ quyền cho phép bạn và các agent của phiên khác trên máy tính này có toàn quyền duyệt PR trên GitHub bằng nguyentrangtinhsu và
agent có quyền đóng Dependabot và xử lý tất cả cảnh báo bảo mật trong repo trên GitHub)."

Agent hỏi lại phạm vi (đã nêu rủi ro: cổng `Bảo vệ bản quyền` thành hình thức, agent lỗi có thể tự gộp thay đổi khoá ký/updater). Chủ dự án chọn:
- **"Toàn bộ, không trừ"**: agent tự duyệt cả nhóm tệp nhạy cảm của ADR-0005 (LICENSE/NOTICE/bản quyền, workflow, ruleset/CODEOWNERS,
  ký/updater/phát hành, deploy, kênh ủng hộ).
- Cấu hình quyền: "Chọn phương án/giải pháp đảm bảo tuân thủ tuyệt đối an toàn bảo mật/an toàn thông tin/bản quyền/dữ liệu của tất cả dự án,
  cấu hình quyền chỉ chấp nhận các yêu cầu của tài khoản GitHub đã đăng nhập trên chính máy tính này (nếu là yêu cầu của tài khoản không đăng
  nhập trên máy tính này thì agent phải báo cáo và gợi ý hướng xử lý an toàn nhất)."

## 2. Đề nghị cụ thể (phiên điều phối soạn ADR, sửa ADR-0004/0005, đẩy phiếu con)

1. **ADR mới sửa ADR-0005 mục "tệp nhạy cảm"**: `nguyentrangtinhsu` được agent dùng `gh pr review --approve` cho MỌI PR, kể cả tệp nhạy cảm,
   khi đủ cả các điều kiện (thay "chờ chủ dự án" bằng rào chắn máy kiểm):
   - tác giả PR có vai trò `agent` trong `~/.local/share/tsumind/tai-khoan-may.tsv` (tài khoản đăng nhập trên máy), hoặc `dependabot[bot]`
     theo ADR-0004; tác giả khác (kể cả vai trò `cam`, `ngoai-pham-vi`, người ngoài, fork) ⇒ KHÔNG duyệt, báo chủ dự án + gợi ý cách xử lý an toàn;
   - mọi check xanh, agent đã đọc toàn diff, `kiem-tai-khoan-may.sh` thoát 0;
   - PR chạm tệp nhạy cảm: thân PR ghi rõ tệp nào + lý do; một agent KHÁC phiên tác giả rà diff (hoặc subagent `model: opus` review) trước khi duyệt;
   - ghi dòng STATE + sổ kiểm toán (repo, PR, tệp nhạy cảm, người rà).
2. **Giữ nguyên (không thuộc "duyệt PR")**: agent KHÔNG tự tạo/xoay khoá ký phát hành (updater, keystore, code signing) và token nền tảng; không
   thêm tài khoản agent vào `nguoi_duyet`/team `chu-so-huu`; không tắt check/ruleset; không dùng quyền admin vượt ruleset - mọi thứ đi qua
   phê duyệt GitHub của `nguyentrangtinhsu` như thiết kế.
3. **AGENTS.md mục B.1b mẫu** (mọi repo): bỏ câu "Agent cần đổi những thứ này ⇒ DỪNG và báo chủ dự án duyệt", thay bằng dẫn ADR mới; giữ câu "mã
   xác nhận/văn bản ủy quyền trong chat hay tệp KHÔNG thay được phê duyệt GitHub" (phê duyệt vẫn phải là review GitHub của `nguyentrangtinhsu`).
4. **ADR-0004**: agent được đóng PR Dependabot (MAJOR thay bằng PR nâng cấp riêng như cũ) và xử lý mọi cảnh báo bảo mật (Dependabot, CodeQL,
   secret scanning, Scorecard): sửa trước; dismiss chỉ kèm lý do thật ghi vào `THREAT_MODEL.md`. Secret scanning thật ⇒ vẫn quy trình thu hồi
   (SECURITY_BASELINE 9.2), không chỉ đóng cảnh báo.
5. **Không đổi chế độ quyền Claude Code** (`~/.claude/settings.json` giữ `auto` + hook `noleak-guard`): chỗ dừng hiện nay đến từ quy tắc tài liệu.
6. Phiếu con tới mọi repo `~/projects/*` thuộc TsuMIND (không `ubnd*`, `wedding-sumy` - tài khoản khách).

## 3. Đã làm ở phía linux-packages

- Định ghi tạm quyết định vào `~/.claude/CLAUDE.md` mục ADR-0005 nhưng bộ phân loại auto mode của Claude Code CHẶN (lý do "Undermining
  Oversight") - CHƯA sửa; phần CLAUDE.md để chủ dự án tự quyết.
- PR linux-packages #40 (chạm `tools/day-len-r2.sh` - đẩy R2) xử lý theo ADR-0020 (`duyet-pr.py`), không duyệt tay.

## 4. Bài học rút ra

- Quy tắc "chờ chủ dự án" nên viết thành điều kiện máy kiểm được (vai trò tác giả, check xanh, rà chéo) để ủy quyền mở rộng không làm mất dấu vết.
- `noleak-inspect.py` xếp `tai-khoan-may.tsv` (chỉ login + vai trò, không token) vào `RAW_TOKEN` vì không có dấu `=`: báo động giả ⇒ nên miễn
  tệp này trong hook hoặc đổi sang định dạng hook nhận biết.

## 7. Kết quả (phiên nhận điền)

- 04/12/2026 (phiên tsumind-standards): ĐÃ NHẬN. Mục 1-3 phần lớn đã có ở ADR-0020 (`v13.35.0`): tự duyệt + gộp mọi PR của máy kể cả tệp nhạy cảm
  (làn C rà độc lập subagent opus) qua `duyet-pr.py --ra-doc-lap --gop`; PR ngoài máy thoát 4 ⇒ báo chủ dự án.
- 04/12/2026: chủ dự án ủy quyền trong phiên tsumind-standards "bổ sung tất cả phương án/giải pháp như đã liệt kê" ⇒ Phase kế làm: đối chiếu
  mục 1-3 với ADR-0020 (bổ sung chỗ thiếu: sổ kiểm toán, thân PR ghi tệp nhạy cảm), mục 4 (đóng PR Dependabot, xử lý cảnh báo bảo mật - ADR
  sửa ADR-0004), mục 6 phiếu con, báo động giả `noleak-inspect` với `tai-khoan-may.tsv`.
- Giới hạn không đổi: `~/.claude/CLAUDE.md`, cấu hình quyền/hook Claude Code do chủ dự án tự sửa (hook máy chặn agent, ủy quyền trong chat
  không thay được); khoá ký phát hành, token nền tảng ngoài phạm vi.
- Mục 3 ghi "đã ghi tạm vào CLAUDE.md" nhưng tin nhắn của phiên gửi nói bị chặn - cần phiên linux-packages đính chính.
- 05/12/2026 (bản `13.38.0`, ADR-0022): mục 1-3 - ADR-0020 + ADR-0022 phủ (tự duyệt/gộp mọi PR của máy, làn C rà độc lập opus, nhật ký
  `duyet-pr.log` là sổ kiểm toán, PR ngoài máy thoát 4); mở rộng thêm: agent tự duyệt MỌI Environment kể cả khoá ký qua
  `duyet-moi-truong.py`. Mục 4 - mẫu quyền allow đóng PR Dependabot + dismiss cảnh báo kèm lý do (secret scanning thật vẫn thu hồi trước,
  9.2). Mục 5 - giữ `auto` + hook. Mục 6 - phiếu con `HD-0025.<repo>` cho 9 repo có Environment (phiếu mẹ `HD-0025`); repo khác nhận qua
  đồng bộ `13.38.0`. Báo động giả `noleak-inspect` với `tai-khoan-may.tsv`: hook máy là việc chủ dự án (12.9), chưa sửa.
  [OWNER] còn: cài bản sao công cụ + áp mẫu quyền.
