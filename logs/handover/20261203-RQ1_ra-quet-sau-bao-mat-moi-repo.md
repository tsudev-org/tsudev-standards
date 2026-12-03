# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - RQ1: phát phiếu rà quét sâu + dọn sạch cảnh báo bảo mật cho MỌI repo trên máy

- **Mã phiếu**: 20261203-RQ1 (`KN` kinh nghiệm + yêu cầu chủ dự án)
- **Từ**: `tsumind-org/tsudisk` (phiên `tsudisk-83`, agent-tsudisk) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 03:10 03/12/2026
- **Trạng thái**: ĐANG XỬ LÝ - phần bộ quy ước xong (v13.0.0), chờ 39 phiếu con báo về + áp ruleset (Phase RQ1)
- **Ưu tiên / hạn**: cao - chủ dự án yêu cầu trực tiếp 03/12/2026
- **AKB**: `tsudisk#LES-20261203-0154` (Actions outage, bẫy `gh pr create`)

## 1. Bối cảnh

Chủ dự án (03/12/2026, nguyên ý): "bổ sung phiếu bàn giao cho agent của phiên điều phối TsuMIND thực hiện tạo/bổ sung phiếu yêu cầu
agent của tất cả dự án/project trên máy tính này tiến hành rà quét sâu repo ... nhằm xử lý/khắc phục/cấu hình và giải quyết/dọn sạch các
cảnh báo an ninh/bảo mật của từng repo nhằm làm sạch repo và vá/chặn mọi lỗ hổng đang tồn tại của tất cả repo". Cùng lúc chủ dự án ủy
quyền agent mỗi repo **tự xử lý PR Dependabot và cảnh báo bảo mật** của repo mình (không cần chủ dự án thao tác).

Phiếu `20261127-GH1` (rà quét GitHub toàn hệ) đã có; RQ1 mở rộng GH1 thành đợt **rà sâu + dọn sạch đến 0**, kèm quy trình đã chạy thật
ở tsudisk (mục 3).

## 2. Việc đề nghị phiên điều phối

- [ ] Phát phiếu con `YYYYMMDD-RQ1-<repo>` vào `logs/handover/` của MỌI repo trong `~/projects` (kể cả repo khách `ubnd*`, `wedding-sumy`
      - chỉ phần repo, không chạm tài khoản khách), nội dung theo mục 2.1, rồi `SendMessage` phiên đang chạy.
- [ ] Ghi vào bộ quy ước (`SECURITY_BASELINE.md` hoặc `GITHUB_REPO.md`) **mục "Dọn sạch cảnh báo"** + cổng định kỳ (mục 2.2).
- [ ] Quyết định toàn hệ (mục 5): có bật "bắt buộc >= 1 người duyệt" trên ruleset `main` không.
- [ ] Theo dõi bảng tiến độ (repo × số cảnh báo trước/sau) trong `logs/` của bộ quy ước.

### 2.1. Nội dung phiếu con (mỗi repo tự làm, chỉ repo mình)

1. **Kiểm kê chỉ đọc**: `scripts/gh-ra-quet.sh <owner/repo>` (mẫu ở `tsudisk/scripts/gh-ra-quet.sh` - nên đưa vào `.standards/scripts/`):
   workflow đỏ trên nhánh mặc định, code scanning mở, Dependabot alerts, secret scanning (chỉ đếm), PR/issue mở, `security_and_analysis`.
   Thêm: `npm audit` / `cargo audit` / `dotnet list package --vulnerable --include-transitive` / `flutter pub outdated` theo stack;
   `gitleaks detect` toàn lịch sử (binary ghim sha256); `tsuguard scan`.
2. **PR Dependabot**: bản vá/minor đủ rào chắn ADR-0004 (kiem-tai-khoan-may OK, lockfile chỉ registry chính thức, không install script mới,
   action ghim SHA, check xanh) ⇒ gộp. Ruleset bắt nhánh cập nhật + nhiều PR ⇒ **gom vào MỘT PR của máy** (`git cherry-pick -x` từng commit
   bot) để chạy một vòng CI thay vì N vòng, rồi đóng PR bot kèm liên kết. MAJOR ⇒ PR nâng cấp riêng + sửa mã.
3. **Lỗ hổng phụ thuộc bắc cầu** mà gói cha chưa nâng (vd. `wrangler` → `miniflare` ghim `ws@8.21.0`, GHSA-37g9-w4hg-h9qr):
   `overrides` (npm) / `resolutions` / `[patch]` (cargo) lên bản vá, ghi lý do trong PR, `audit` = 0; gỡ ghi đè khi gói cha đã nâng.
4. **Code scanning**: sửa nguyên nhân thật (CodeQL, Scorecard Pinned-Dependencies: không `curl | sh/node/python`, action/Docker ghim
   digest; Token-Permissions: `permissions:` tối thiểu từng job). Cảnh báo quy trình KHÔNG sửa được ở mức repo (Maintained < 90 ngày,
   Code-Review/Branch-Protection theo quy ước tự merge, Fuzzing với stack Scorecard chưa nhận) ⇒ ghi lý do vào `docs/THREAT_MODEL.md`
   mục rủi ro chấp nhận rồi mới dismiss "won't fix" kèm trích dẫn - KHÔNG dismiss im lặng, KHÔNG dismiss cảnh báo có thể sửa.
5. **Secret scanning**: cảnh báo mở ⇒ HARD STOP mục 4(c) (coi là đã lộ, báo chủ dự án thu hồi trước), không tự xoá lịch sử.
6. **Cấu hình**: secret scanning + push protection + Dependabot security updates + private vulnerability reporting bật; CodeQL (default
   setup HOẶC workflow riêng, không cả hai); ruleset `main` 0 bypass, PR + check bắt buộc, cấm force-push/xoá.
7. **Báo về**: số cảnh báo trước/sau từng loại + PR, điền phiếu con, nhắn phiên điều phối.

### 2.2. Cổng định kỳ đề xuất

Workflow tuần (hoặc `--kiem` của điều phối) gọi `gh-ra-quet` cho mọi repo, mở issue khi: cảnh báo cao/nghiêm trọng mở > 7 ngày, PR
Dependabot mở > 7 ngày, workflow nhánh mặc định đỏ.

## 3. Bằng chứng (tsudisk, 03/12/2026)

- Trước: 4 PR Dependabot mở (#101-#104, #104 bị thay bằng #107), 6 cảnh báo Scorecard (1 lỗ hổng `ws` mức cao qua `wrangler`, 1
  Pinned-Dependencies do `curl | node` trong script deploy, 4 cảnh báo quy trình), 0 Dependabot alert, 0 secret scanning.
- Làm: #101 gộp thẳng; #102 + #103 + #107 gom vào #108 (cherry-pick -x) + `overrides.ws = 8.23.1` (`npm audit` 0) + sửa `deploy.sh` +
  `docs/THREAT_MODEL.md` mục 3.4 (lý do 4 cảnh báo quy trình).
- `secret_scanning_non_provider_patterns` / `secret_scanning_validity_checks`: `PATCH` trả về vẫn `disabled` - cần gói GitHub Secret
  Protection cho repo org (trả phí) ⇒ chủ dự án quyết; repo không tự bật được.

## 4. Bài học rút ra

- `gh pr create ... | tail -1` che thông báo "already exists" - luôn `gh pr list --head <nhánh> --state all` trước.
- PR không có lượt chạy CI nào sau push: kiểm `githubstatus.com` (03/12 Actions major outage ~1 giờ) trước khi đóng/mở PR hay đẩy commit rỗng.
- Repo chỉ cho squash: `gh pr merge --merge` bị từ chối ("Merge commits are not allowed") - đọc cài đặt repo trước (ADR-0002 điểm 4 nói
  "merge commit" cho PR chồng ⇒ cần sửa câu đó cho repo chỉ squash).
- Scorecard Pinned-Dependencies báo `downloadThenRun` cho cả `curl ... | node -e` chỉ để đọc JSON - giữ phản hồi trong biến rồi phân tích.
- knip báo phụ thuộc thừa khi CLI chỉ được gọi từ script bash ⇒ `ignoreDependencies` có ghi chú.

## 5. Phương án và lý do (quyết định toàn hệ: người duyệt trên `main`)

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Giữ 0 người duyệt (hiện tại), dismiss Code-Review/Branch-Protection có lý do | Agent tự merge khi xanh (ADR-0002) không nghẽn | Scorecard thấp hai mục; một tài khoản bị chiếm là đủ đẩy mã vào `main` | tsudisk (tạm thời) |
| Bắt buộc 1 người duyệt, tài khoản người duyệt ADR-0005 duyệt PR agent không chạm tệp nhạy cảm | Nâng Scorecard, thêm một lớp chống tài khoản bị chiếm | PR chạm workflow/phát hành phải chờ chủ dự án; cần cơ chế duyệt tự động an toàn | để phiên điều phối cân nhắc |

## 6. Tiêu chí xong

- Mọi repo trong `~/projects` có phiếu con RQ1 và báo về: 0 cảnh báo code scanning/Dependabot/secret mở chưa có lý do ghi trong
  `THREAT_MODEL.md`; 0 PR Dependabot mở > 7 ngày; workflow nhánh mặc định xanh.
- Bộ quy ước có mục "Dọn sạch cảnh báo" + quyết định mục 5.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: bộ quy ước `v13.0.0` (nhánh `rq1-ra-quet-sau-bao-mat`): `scripts/gh-ra-quet.sh` (mẫu tsudisk + audit theo stack, gitleaks ghim
  sha256 binary, tsuguard, `--tom-tat`/`--cong`, test 17 ca) đồng bộ xuống repo con; ADR-0011 (quyết định mục 5 + chi phí 0); `SECURITY_BASELINE.md`
  4.5 "Dọn sạch cảnh báo" + 11.1; ADR-0002 (kiểu gộp repo chỉ squash) + ADR-0004 (gom Dependabot). Phát 39 phiếu con `20261203-RQ1-<repo>`
  kèm số "trước"; theo dõi `logs/RQ1_TRACKER.md`. Cổng định kỳ: tuần, do điều phối chạy (workflow lịch cần token đọc chéo ⇒ 👤).
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: chủ dự án CHỐT 03/12/2026 - (1) mục 5: BẬT bắt buộc người duyệt trên `main` mọi repo (1 người duyệt,
  tài khoản ADR-0005; ADR sẽ ghi chi tiết); (2) KHÔNG mua GitHub Secret Protection - toàn hệ chi phí 0 đồng, dùng công cụ bảo mật miễn phí
  (`gitleaks`, `tsuguard scan`, CodeQL/Scorecard/Dependabot).
