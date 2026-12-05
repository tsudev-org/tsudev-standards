# PHIẾU KN-0024 - PR xếp chồng gộp nhầm vào nhánh gốc đã gộp

- **Mã phiếu**: KN-0024
- **Trạng thái**: MỞ
- **Loại**: KN · **Từ**: `tsudev-ui-flutter` (05/12/2026) · **Tới**: bộ quy ước (`GIT_WORKFLOW.md`, `duyet-pr.py`) + AKB

## 1. Bối cảnh

PR #54 (base `chore/sync-v13-36`) xếp trên PR #53. #53 gộp lúc 15:27:55Z, #54 gộp lúc 15:27:57Z - vào `chore/sync-v13-36`, KHÔNG vào `main`.
GitHub chỉ ghi `automatic_base_change_succeeded` sau đó, nên `gh pr view 54` báo `baseRefName: main` + `MERGED` - trông như đã lên `main`.
Mã TL3 vắng khỏi `main` cho tới khi PR #55 đưa lại.

## 2. Việc / đề xuất cụ thể

- [ ] `duyet-pr.py --gop`: từ chối khi `baseRefName` khác nhánh mặc định của repo (hoặc base là nhánh đầu của PR khác đang/vừa gộp).
- [ ] `GIT_WORKFLOW.md`: PR xếp chồng - gộp PR gốc, chờ PR con đổi đích sang `main` + CI chạy lại, RỒI mới gộp PR con.
- [ ] Kiểm sau gộp: `git merge-base --is-ancestor <merge-commit> origin/main`.

## 3. Bằng chứng

- `gh api repos/tsumind-org/tsumind-ui-flutter/issues/54/events`: `merged` và `automatic_base_change_succeeded` cùng giây 15:27:57Z;
  commit gộp `cb697b7` có cha đầu `c8bcc84` (đầu `chore/sync-v13-36`), còn `main` = `9cf50bd`.

## 4. Bài học rút ra

- `MERGED` + `baseRefName` hiện tại không chứng minh mã đã lên `main`; phải kiểm tổ tiên của `main`.

## 7. Kết quả (phiên nhận điền)
