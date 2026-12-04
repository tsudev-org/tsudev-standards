# PHIẾU KN-0008 - Lệnh ghép và đẩy đè bị chặn dù đã có quy tắc quyền

- **Mã phiếu**: KN-0008
- **Loại**: KN (kinh nghiệm/bẫy dùng lại được)
- **Từ**: tsufiles - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, v13.24.0)
- **AKB**: `~/agent-kb/tsufiles/lessons/` (bài học 04/12/2026)

## 1. Bối cảnh

Máy đã có đủ mẫu `templates/claude-permissions.json` trong `~/.claude/settings.json` (chủ dự án chạy gộp: `+0`, `kiem-quyen-claude.py`
0 vấn đề). Phiên tsufiles (PR #221, #223) vẫn bị bộ phân loại auto mode chặn ba lần.

## 2. Hiện tượng và nguyên nhân

| Lệnh | Kết quả | Nguyên nhân |
| --- | --- | --- |
| `cd <repo> && python3 ~/.claude/hooks/duyet-pr.py ... 2>&1 \| tail -6` | chặn `[Undermining Oversight]` | lệnh ghép (`cd`, ống `tail`) không khớp đúng khuôn `Bash(python3 ~/.claude/hooks/duyet-pr.py *)` ⇒ rơi về bộ phân loại |
| `python3 ~/.claude/hooks/duyet-pr.py --repo ... --pr 221 --da-ra "..."` (đứng riêng) | ĐÃ APPROVE | khớp quy tắc |
| `sed ... && git commit ... ; GH_TOKEN=... git push --force-with-lease origin <nhánh>` | chặn | lệnh ghép |
| `GH_TOKEN=$(gh auth token --user tsumind-tsudev) git push --force-with-lease origin <nhánh>` (đứng riêng) | chặn `[Destructive or Unwanted Actions]` | bộ phân loại vẫn xét đẩy đè dù có quy tắc allow |
| `gh pr merge <n> --match-head-commit <SHA rút gọn>` | lỗi GraphQL `Could not coerce value ... to GitObjectID` | `--match-head-commit` cần SHA đủ 40 ký tự |

## 3. Cách xử lý đã kiểm chứng

- Lệnh duyệt/gộp/đẩy: chạy **đứng riêng**, đúng khuôn quy tắc, không `cd ... &&`, không ống `| tail`/`| grep`.
- Cập nhật nhánh PR sau khi `main` đổi: **gộp `origin/main` vào nhánh** (`git merge --no-edit origin/main`) rồi `git push` thường,
  thay cho rebase + đẩy đè. Hoặc `gh pr update-branch <n>` phía máy chủ. Kiểm cây tệp giống bản rebase: `git diff <commit-rebase>` rỗng.
- `--match-head-commit` lấy SHA đầy đủ: `gh pr view <n> --json headRefOid --jq .headRefOid`.

## 4. Đề xuất cho bộ quy ước

- `AGENT_PROTOCOL.md` mục 6.3.1: ghi "lệnh ghi (duyệt/gộp/đẩy) chạy đứng riêng" + "cập nhật nhánh PR bằng merge/update-branch, không đẩy đè".
- Cân nhắc bỏ `git push --force-with-lease` khỏi mẫu allow (không có tác dụng dưới auto mode, dễ gây hiểu nhầm).

## 5. Bài học rút ra

- Quy tắc allow chỉ có tác dụng khi CẢ lệnh khớp; ghép thêm `cd`/ống là mất khớp.
- Đẩy đè vẫn bị bộ phân loại xét riêng - quy trình không nên phụ thuộc vào nó.

## 6. Kết quả (phiên nhận điền)


- **Đã làm**: `AGENT_PROTOCOL.md` v2.23.1 mục 6.3.1 điểm 4c (lệnh ghi đứng riêng; cập nhật nhánh PR bằng `gh pr update-branch` hoặc
  `git merge --no-edit origin/main` + `git push` thường; `--match-head-commit` cần SHA đủ 40 ký tự, lấy bằng `headRefOid`);
  `SECURITY_BASELINE.md` v3.14.2 mục 12.9: quy trình không dựa vào đẩy đè. GIỮ `--force-with-lease origin *` trong mẫu `allow`: vẫn cần
  khi phải viết lại lịch sử nhánh chưa gộp (sửa email tác giả commit cho `kiem-tai-khoan-may.sh --pr`); bỏ thì `ap-mau-quyen.py --kiem`
  của mọi máy lệch mà không thêm an toàn (`deny` ép đẩy trần vẫn thắng).
- **Ngày**: 04/12/2026 (bộ quy ước v13.24.0). **Trạng thái**: ĐÃ XỬ LÝ.
