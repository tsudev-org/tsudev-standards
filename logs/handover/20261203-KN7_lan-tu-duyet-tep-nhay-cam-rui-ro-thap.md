# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - KN7: làn tự duyệt có điều kiện cho tệp nhạy cảm rủi ro thấp (đề xuất sửa ADR-0005 mục 2.3)

- **Mã phiếu**: 20261203-KN7 (`KN` - đề xuất quy ước từ thực tế; cần ADR vì chạm rào chắn bảo mật, SECURITY_BASELINE 12.4)
- **Từ**: `tsumind-org/tsufiles` (phiên `tsufiles`) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026, bộ quy ước `13.6.0` - chờ chủ dự án duyệt PR)
- **Ưu tiên / hạn**: cao - chủ dự án yêu cầu 03/12: "bổ sung vào bộ quy ước để lập trình viên/agent có thể tự thực hiện mà không cần
  tôi thao tác nhằm tiết kiệm thời gian" (tăng tốc build/duyệt)
- **AKB**: LES-20261203-1438-9e50 (định danh git ⇒ PR "ngoài máy" giả)

## 1. Bối cảnh

Sau HD3, mọi PR của máy tự làm trọn được - TRỪ khi `--tep-nhay-cam` thoát 1. Ở tsufiles 03/12, 4/4 PR đang mở đều kẹt chờ chủ dự án,
dù phần lớn rủi ro thấp:

| PR | Tệp khớp danh sách nhạy cảm | Thực chất thay đổi |
| --- | --- | --- |
| #198 | `docs/CODE_SIGNING_POLICY.md` | Markdown, khớp vì tên có `sign`; không chạm bước ký |
| #200 | `ci.yml`, xoá `magick-native-macos.yml` | thu hẹp ma trận còn win-x64, thêm job `format` song song + cache NuGet (ADR-0010) |
| #206 | `ci.yml`, `release.yml` | chia UI test 3 mảnh song song (ước 65 ⇒ ~22 phút) - không chạm bước ký/đẩy bản |
| #207 | `.gitleaksignore` | chỉ THÊM 8 dòng `commit:tệp:luật:dòng`, dương tính giả đã phân loại (RQ1) |

Danh sách 2.3 hiện là "khớp tên ⇒ chờ người". Tối ưu CI (TG2, CI1, KN2, KN5) gần như luôn chạm `.github/workflows/**`, nên mọi việc
tăng tốc build đều phải chờ chủ dự án - đúng chỗ chủ dự án muốn bỏ.

## 2. Đề xuất cụ thể

- [x] 1. **Chia 2.3 thành làn A (tự duyệt có điều kiện) và làn B (giữ nguyên chờ chủ dự án)**, quyết định bằng script tất định -
      vd. `kiem-tai-khoan-may.sh --lan-a --pr <n> --repo <o/r>` (thoát 0 ⇒ mọi tệp nhạy cảm của PR đều thuộc làn A).
- [x] 2. **Làn A - workflow "chỉ hiệu năng"**: diff `.github/workflows/*.yml` đạt TẤT CẢ:
      - không thêm/sửa khoá `permissions`, `secrets.*`, `environment`, `id-token`, `GITHUB_TOKEN`, `env` mang bí mật;
      - `on:` không thêm `pull_request_target`, `workflow_run`, `issue_comment`, không mở rộng nhánh của job có `environment`;
      - dòng `uses:` chỉ được XOÁ hoặc giữ nguyên SHA (thêm action/đổi SHA ⇒ làn B, Dependabot vẫn đi ADR-0004);
      - không chạm job/bước phát hành-ký-updater-deploy (job có `environment:`, bước gọi signtool/SignPath/minisign/wrangler/`gh release`);
      - `actionlint` + `zizmor` (ghim sha256) đạt trên tệp mới; mọi check bắt buộc xanh, có ít nhất một lần chạy thật của job bị đổi;
      - được phép: ma trận, `needs`, `concurrency`, `timeout-minutes`, cache, `paths`/`paths-ignore` của PR, chia mảnh test, xoá workflow
        của nền tảng đã dừng (ADR-0009).
- [x] 3. **Làn A - tài liệu khớp vì tên**: `*.md` dưới `docs/` khớp chỉ do từ khoá `sign/release/publish/deploy/updater` trong tên ⇒
      không nhạy cảm (không thực thi). Giữ làn B cho `LICENSE*`, `NOTICE*`, `CODEOWNERS`, `FUNDING.yml`, mọi tệp `ban-quyen`.
- [x] 4. **Làn A - `.gitleaksignore` chỉ thêm**: mọi dòng mới đúng dạng `<sha>:<tệp>:<luật>:<dòng>`, `<sha>` có trong lịch sử, luật thuộc
      nhóm chung (`generic-*`, `tsuguard-generic-*`), không xoá/sửa dòng cũ, PR kèm bảng phân loại từng dòng (chỉ bản che); có dòng nào
      thuộc luật nhà cung cấp cụ thể (khoá AWS, GitHub, Cloudflare...) ⇒ làn B + phiếu XK.
- [x] 5. **Rào chắn bù cho làn A** (giữ hoặc nâng tư thế bảo mật, 12.4): (a) agent đọc toàn diff + một subagent `model: opus` rà độc lập,
      kết luận đăng thành bình luận PR; (b) Approve bằng `nguoi-duyet` như ADR-0005 2.2; (c) **hậu kiểm**: mỗi PR gộp theo làn A ghi
      một dòng vào bản tin tuần (`logs/STATE.md` hoặc phiếu gom) để chủ dự án xem sau, phản đối ⇒ agent revert ngay; (d) ruleset/CODEOWNERS
      không đổi, không `--admin`.
- [x] 6. **Làn B giữ nguyên**: khoá/chứng thư, bước ký/updater/deploy production, `permissions`/bí mật, action bên thứ ba mới, CODEOWNERS/
      ruleset, bản quyền, kênh ủng hộ, mọi PR làm YẾU bảo mật.
- [x] 7. **Tăng tốc build dùng chung** (gom kinh nghiệm đã có KN2/KN5 + tsufiles TG2 #200/#206): đưa vào `TESTING_QUALITY.md`/`GIT_WORKFLOW.md`
      khuôn mẫu "CI PR <= 10 phút": một target chính (ADR-0010 tsufiles), job `changes` bỏ build cho PR tài liệu, chia mảnh UI test song
      song, cache gói theo lock file, `format` tách job song song, `concurrency` huỷ lần chạy cũ.

## 3. Bằng chứng

- tsufiles 03/12: `kiem-tai-khoan-may.sh --tep-nhay-cam` trên #198/#200/#206/#207 - mỗi PR thoát 1 chỉ vì các tệp ở bảng mục 1.
- Phiếu tsufiles `logs/handover/20261203-NM1_tsufiles-198-200-202-206.md` (PR "ngoài máy" giả do `user.email` gắn tài khoản `cam`;
  đã viết lại tác giả, `--pr` nay thoát 0; #202 mở lại thành #207).

## 4. Bài học rút ra

- Danh sách khớp theo tên là lớp lọc tốt nhưng thô: nó chặn cả việc tối ưu CI vô hại. Phân làn theo NỘI DUNG diff (khoá YAML bị chạm)
  giữ được an toàn mà bỏ được phần lớn lượt chờ người.
- Kiểm `user.email` mỗi repo theo ID noreply của tài khoản agent (`<id>+<login>@users.noreply.github.com`) - email cá nhân có thể đang
  gắn với tài khoản giữ tên ⇒ mọi PR thành "ngoài máy" (nên thêm vào `kiem-tai-khoan-may.sh` mặc định: so `git config user.email`).

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Làn A/B theo nội dung diff + hậu kiểm (khuyên) | bỏ phần lớn lượt chờ; giữ rào chắn cho ký/bí mật/quyền | cần viết + test script phân làn | tsufiles |
| B. Giữ nguyên 2.3 | không việc mới | mọi tối ưu CI chờ chủ dự án | - |
| C. Bỏ hẳn workflow khỏi 2.3 | nhanh nhất | hạ bảo mật (permissions, `pull_request_target`, action lạ) - không chấp nhận | - |

## 6. Tiêu chí xong

- ADR sửa ADR-0005 mục 2.3 được chủ dự án duyệt; script phân làn có test (cả mẫu làn A và mẫu phải rơi về làn B); phát hành bộ quy ước
  kèm phiếu con cho các repo. tsufiles sẽ áp ngay cho #200/#206/#207 nếu kịp.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: ADR-0013 (ĐỀ XUẤT, có hiệu lực khi chủ dự án duyệt PR 13.6.0) - đề xuất 1-6 theo phương án A, khác đề xuất ở: workflow MỚI và `.github/actions/**` vẫn làn B; `uses:` ở head phải ĐÃ CÓ nguyên văn ở base (chép checkout/cache sang job mới được); xoá job/tệp chỉ khi tên chứa macos/ios/darwin/apple; job có `environment` không sửa gì; đếm chuỗi nguy hiểm (secrets, token, sự kiện đặc quyền, lệnh đẩy/ký/phát hành, curl ghi, `github.event.`/`inputs.`, `GITHUB_ENV`) không được tăng; thiếu actionlint/zizmor ⇒ thoát 2. `scripts/kiem-lan-a.py --pr <n>` + `test-kiem-lan-a.sh` 45 ca (#198/#200/#206/#207 dạng tương ứng ở mẫu làn A). Đề xuất 7: `GIT_WORKFLOW.md` v2.4.0 mục 4.7 "CI PR <= 10 phút". Bài học `user.email` noreply: ghi nhận, chưa thêm vào `kiem-tai-khoan-may.sh` (việc sau).
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: tsufiles áp cho #200/#206/#207 SAU khi 13.6.0 gộp + sync và máy có actionlint/zizmor ghim sha256; #198 (tài liệu) thuộc nhóm 2. Chạy `kiem-lan-a.py --pr <n>` trong bản clone đủ lịch sử (nhóm 3 kiểm sha bằng `git cat-file`).
