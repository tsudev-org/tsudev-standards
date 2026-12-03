# PHIẾU HD-0003 - Mẫu quyền thiếu quy tắc gộp squash

- **Mã phiếu**: HD-0003
- **Từ**: tsuguard - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, bộ quy ước `13.22.1`)
- **Ưu tiên / hạn**: cao - chặn agent tự gộp PR ở repo chỉ nhận squash (tsuguard và các repo cùng cấu hình)
- **AKB**: không

## 1. Bối cảnh

Chủ dự án (04/12/2026, trong phiên tsuguard) ủy quyền "bổ sung thêm các quy tắc cần thiết để mọi agent trên máy này tự động thực hiện mà
không cần tôi thao tác". Hook `quyen-guard` chặn agent tự sửa quyền (đúng `SECURITY_BASELINE.md` 12.9 điểm 2b: uỷ quyền bằng lời không
mở lớp quyền máy ⇒ sửa mẫu qua PR + một dòng `!`). Agent tsuguard không sửa repo bộ quy ước ⇒ gửi phiếu này.

`templates/claude-permissions.json` chỉ có `gh pr merge * --merge ...`. Repo `tsumind-org/tsuguard` chỉ cho phép **squash** (chuỗi PR xếp
chồng gộp kiểu squash, `AGENTS.md` B.5) ⇒ mỗi lần gộp agent bị hỏi lại (STATE tsuguard "Chờ chủ dự án" #8).

## 2. Việc cần làm

- [x] Thêm vào `allow` của `templates/claude-permissions.json` (đã qua `kiem-quyen-claude.py --quy-tac` = đúng khuôn, bản nhánh
      `feat/cn2-cap-nhat-mot-cham` c9b5bd6):
  - `Bash(GH_TOKEN=$(gh auth token --user tsumind-tsudev) gh pr merge * --squash)`
  - `Bash(GH_TOKEN=$(gh auth token --user tsumind-tsudev) gh pr merge * --squash --delete-branch)`
  - `Bash(GH_TOKEN=$(gh auth token --user tsumind-tsudev) gh pr merge * --squash --match-head-commit *)`
  - `Bash(GH_TOKEN=$(gh auth token --user tsumind-tsudev) gh pr merge * --squash --match-head-commit * --delete-branch)`
  - `Bash(GH_TOKEN=$(gh auth token --user tsumind-tsudev) gh pr merge * --auto --squash)`
  - `Bash(GH_TOKEN=$(gh auth token --user tsumind-tsudev) gh pr merge * --auto --squash --delete-branch)`
- [x] `deny` sẵn có (`--admin`, đẩy `main`, ép đẩy, tài khoản `nguyentrangtinhsu` gộp) giữ nguyên và vẫn thắng.
- [x] Rà thêm các lệnh vòng đời task/Phase khác còn bị hỏi ở repo con (chủ dự án muốn task/Phase không dừng) - gom vào cùng PR mẫu.
- [x] Phát hành, rồi báo chủ dự án một dòng: `! python3 -I ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py --ghi`.
- [x] Điền "Kết quả", nhắn phiên tsuguard.

## 3. Bằng chứng

- tsuguard `logs/STATE.md` mục "Chờ chủ dự án" #8; PR tsuguard #37 (sync v13.20.0).
- `ap-mau-quyen.py` (không `--ghi`) 04/12/2026: "Không có gì cần đổi - đã khớp mẫu" ⇒ thiếu nằm ở mẫu, không ở máy.

## 4. Bài học rút ra

- Mẫu quyền phải phủ mọi kiểu gộp mà ruleset của repo cho phép; repo chỉ nhận squash mà mẫu chỉ có `--merge` thì "tự gộp" chỉ có trên giấy.

## Kết quả

- Đã thêm đúng 6 quy tắc `--squash` vào `allow` của `templates/claude-permissions.json`; `kiem-quyen-claude.py --tep` 0 vấn đề,
  `test-ap-mau-quyen.py` 0 ca trượt, `check-standards.sh` đạt. `deny` không đổi.
- Rà thêm (đo 04/12/2026 bằng API 22 repo org): mọi repo cho squash; 5 repo CHỈ squash (qulythuchi, tsudisk, tsuguard, tsuscan,
  tsutramon); không repo nào chỉ rebase ⇒ không thêm `--rebase`. Không thêm `gh release create` (phát hành thuộc nhóm nhạy cảm ở repo
  app). Vòng PR còn lại (push nhánh, create/ready/edit/comment, update-branch, rerun, `ci-cho.sh`) đã có từ 13.21.0.
- `SECURITY_BASELINE.md` v3.14.1 12.9 điểm 2b: mẫu `MUST` phủ mọi kiểu gộp repo cho phép. CHANGELOG `13.22.1`.
- 👤 Sau khi gộp, chủ dự án chạy một dòng:
  `! python3 -I ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py --ghi`
