# PHIẾU BÀN GIAO - Tài khoản cá nhân `tsudev-tsudev`: lộ trình đổi tên an toàn sang `tsumind-tsudev` + cập nhật bộ quy ước

- **Mã phiếu**: 20261130-ACC1
- **Từ**: phiên `projects` (Claude Code, ghi theo chỉ đạo trực tiếp của chủ dự án 30/11/2026 ~22:40) - **Đến**: phiên điều phối
  `tsudev-standards` (hiện `projects-40`, đang giữ PR #111 nhánh `docs/b11-huong-dan-thuc-te`)
- **Thời điểm**: 22:45 30/11/2026
- **Trạng thái**: XONG phần điều phối (`v10.8.0`, 01/12/2026); việc [OWNER]/repo con theo dõi ở `docs/PLAN.md` Phase ACC1
- **Ưu tiên**: CAO (tên cũ đang trống - rủi ro chiếm tên)

## 1. Yêu cầu của chủ dự án (nguyên ý)

> "Tôi đồng ý cho phép bạn bổ sung phiếu bàn giao cho agent điều phối tsudev-standards để agent của tsudev-standards thực hiện
> cập nhật bộ quy ước/nguyên tắc tối ưu nhất (bao gồm sau này sẽ thay đổi tsudev-standards thành tsumind-standards để thống
> nhất/đồng bộ với hệ sinh thái TsuMIND)."

Chủ dự án hỏi: đổi hẳn sang `tsumind-tsudev`, bỏ `tsudev-tsudev` có tối ưu hơn không. Phiên `projects` trả lời: **đích đến đúng
(khớp D-18), nhưng KHÔNG bỏ tên cũ ngay**; đề xuất lộ trình 4 bước ở mục 3. Chủ dự án đồng ý giao phiên điều phối đưa vào bộ quy ước.

## 2. Hiện trạng đo 30/11/2026

- Tài khoản cá nhân (id `291851597`) đã đổi tên `tsudev-tsudev` → **`tsumind-tsudev`** lúc 14:09 UTC, ngoài kế hoạch D-18
  (D-18 chỉ chuyển `app-la-ban` vào `tsumind-org`). `gh api users/tsudev-tsudev` = **404 (tên TRỐNG)** lúc 22:45.
- Chuyển hướng còn sống: `github.com/tsudev-tsudev/swico` → 301 `tsumind-org/tsuswico`. Còn sống tới khi tên bị chiếm.
- Phụ thuộc tên cũ KHÔNG sửa ngược được: updater Swico 26.8.18/26.8.18.2 (gọi `tsudev-tsudev/swico`), link tải tsutramon
  `tsudev-tsudev/tsudev-trafficmonitor/...`, manifest Scoop/winget cũ, `git remote` máy (`app-la-ban`: SSH `publickey` lỗi).
- `CODEOWNERS` mất hiệu lực vì `@tsudev-tsudev`: tsufiles, tsutramon, tsumind-standards, lotus-share (6 lỗi mỗi repo); tsumind 18
  lỗi vì `@tsudev-org/chu-so-huu` (PR tsumind#431 chờ chủ dự án). AKB `ISS-20261130-2201-5fe0` (phiên projects-40).
- `gh auth token --user tsudev-tsudev` vẫn chạy (nhãn cục bộ của gh, không phải tên trên GitHub).

## 3. Phương án đã chốt với chủ dự án (đề xuất ghi thành D-19)

1. **[OWNER] Ngay**: đổi tên ngược `tsumind-tsudev` → `tsudev-tsudev` (web GitHub, Settings → Account). Khôi phục nguyên trạng,
   4 repo `CODEOWNERS` tự hết lỗi. Agent KHÔNG làm được (không có API, không tạo tài khoản/org).
2. **Gỡ phụ thuộc tên cá nhân**: chuyển `app-la-ban` vào `tsumind-org`; `CODEOWNERS` dùng team org (`@tsumind-org/chu-so-huu`),
   KHÔNG dùng tên người; updater/manifest/tài liệu chỉ URL `tsumind-org` (B11).
3. **Chờ bản cũ hết dùng**: bản mới Swico/tsutramon (updater trỏ `tsumind-org`) + thời gian chờ; danh mục giống "trước bước 5"
   mục 0.6 (đo bằng `gh-url-audit.sh` mở rộng cho `tsudev-tsudev`).
4. **Khi danh mục đạt**: [OWNER] đổi tên `tsudev-tsudev` → `tsumind-tsudev` và tạo NGAY org trống `tsudev-tsudev` chặn chiếm tên
   (cắt chuyển hướng lúc này vô hại). Tên `tsudev-tsudev` sau đó vẫn BẤT KHẢ XÂM PHẠM (không tạo repo trong org giữ tên).

Nếu chủ dự án KHÔNG đổi ngược ở bước 1: ghi rõ rủi ro trong ADR (tên trống ⇒ có thể bị chiếm, giả repo `swico` cho updater cũ;
giữ tên bằng org trống ⇒ cắt chuyển hướng) và ưu tiên bước 2-3 ngay.

## 4. Việc cho phiên điều phối `tsudev-standards`

- [ ] `docs/TSUMIND_MIGRATION.md`: thêm **D-19** (mục 3 phiếu này) + mục 0.6 bổ sung bước riêng cho tài khoản cá nhân; ADR nếu
      quy ước repo yêu cầu.
- [ ] Nguyên tắc mới (AGENTS / SECURITY_BASELINE / GitHub): (a) KHÔNG đổi tên tài khoản/org khi còn URL công khai hoặc updater
      đã cài phụ thuộc - chỉ sau danh mục kiểm kê; (b) `CODEOWNERS`, ruleset bypass, link updater KHÔNG dùng tên người, chỉ team/org;
      (c) đổi tên xong phải giữ tên cũ bằng org trống cùng lúc.
- [ ] Cổng kiểm: `check-standards.sh` cảnh báo `CODEOWNERS` trỏ tên người / team không tồn tại (`gh api .../codeowners/errors`).
- [ ] `gh-url-audit.sh` (hoặc `scripts/b11`): thêm mẫu `tsudev-tsudev/` để đo danh mục bước 3.
- [ ] Phiếu sang repo con: tsuswico, tsutramon (updater/link tên cũ), tsufiles, lotus-share, tsumind-standards (`CODEOWNERS`),
      app-la-ban (chuyển vào org).
- [ ] Nhắc chủ dự án: cập nhật mục "tên repo cũ" trong `~/.claude/CLAUDE.md` + memory máy (`tsudev-tsudev` thành tên được bảo vệ
      cả ở cấp TÀI KHOẢN). Agent không tự sửa CLAUDE.md toàn máy nếu chủ dự án chưa duyệt nội dung.
- [ ] **TM-L - đồng bộ tên `tsumind-standards`**: repo GitHub đã là `tsumind-org/tsumind-standards` (v10.7.0); còn thư mục máy
      `~/projects/tsudev-standards/tsudev-standards`, `.standards-version`/`sync-standards.sh` các repo con, slug AKB, hook
      `~/.claude/hooks`, memory. Làm theo Phase TM-L trong `docs/PLAN.md` khi không còn phiên/worktree mở (sau B11).
- [ ] Ghi `logs/STATE.md`, CHANGELOG (bản MINOR), AKB `akb new decision` cho D-19.

## 5. Ràng buộc

- KHÔNG tạo repo/org/fork mang tên cũ nào (`tsudev-tsudev`, `swico`, `tsudev-*`) ngoài bước 4 mục 3.
- KHÔNG sửa cổng "Bảo vệ bản quyền"; thay đổi dòng bản quyền/`CODEOWNERS` cần chủ dự án duyệt.
- Không in token; tài khoản `gh` chọn theo lệnh (`GH_TOKEN=$(gh auth token --user tsudev-tsudev) ...`).

## 6. Kết quả (01/12/2026, phiên điều phối projects-40)

Chủ dự án KHÔNG đổi ngược (giữ tên bằng tài khoản thứ hai, 22:55) ⇒ lộ trình viết lại ở `TSUMIND_MIGRATION.md` mục 0.6.2.
Đã làm: D-19, nguyên tắc (a)-(c) ở `GIT_WORKFLOW.md` mục 7 / `AGENTS.md` / `SECURITY_BASELINE.md` 6.3, cổng 5c + test, `gh-url-audit.sh --owner`,
phiếu ACC1R ở tsuswico, tsutramon, tsufiles, lotus-share, app-la-ban, tsucwico, tsumind. Còn: việc [OWNER] (PLAN Phase ACC1), TM-L (Phase riêng),
nội dung đề xuất cho `~/.claude/CLAUDE.md` (chờ chủ dự án duyệt, agent không tự sửa).
