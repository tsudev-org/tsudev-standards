# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - KN10: mẫu quyền ADR-0014 thiếu `git push`, deploy Worker, `gh run rerun`/`update-branch`/`pr create`

- **Mã phiếu**: 20261203-KN10 (`KN` - bổ sung mẫu `templates/claude-permissions.json` theo yêu cầu chủ dự án; nối tiếp KN9/ADR-0014)
- **Từ**: `tsumind-org/tsumind` (phiên website chính) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026, bộ quy ước `13.11.0`)
- **Ưu tiên / hạn**: cao - chủ dự án yêu cầu trực tiếp
- **AKB**: LES-20261203-1922-e514 (cổng Bảo vệ bản quyền ghim duyệt vào commit đầu PR; pre-push test-cham chỉ kiểm nhánh đang mở)

## 1. Bối cảnh

Chủ dự án (03/12/2026, nguyên văn): "Tôi uỷ quyền cho phép bạn thêm allow hẹp qua /permissions, ví dụ cho npm --workspace apps/* run deploy
và git push (hoặc bổ sung phiếu bàn giao với agent của phiên điều phối hệ sinh thái TsuMIND để cập nhật/bổ sung vào bộ quy ước cho phép các
agent trên máy tính này được quyền tự động chạy lệnh duyệt và gộp mà không cần tôi thao tác, bao gồm thêm quyền cho phép agent có thể chạy
các lệnh mà tôi phải copy/paste để chạy tay thủ công trong phiên này), mục đích nhằm đảm bảo agent có thể dễ dàng kiểm soát và xử lý chính
xác các lỗi/vấn đề/xung đột trong suốt quá trình thực hiện task/phase của phiên."

Trong một phiên tsumind (PR #473 LO1, #474 HD7W, #475), chủ dự án phải dán tay 9 lệnh `!`. Bị chặn theo thứ tự:

| Lệnh | Bộ chặn | Có trong mẫu ADR-0014? |
| --- | --- | --- |
| `GH_TOKEN=$(gh auth token --user tsumind-tsudev) git push -u origin <nhánh>` | bộ phân loại `[Destructive or Unwanted Actions]` | KHÔNG |
| `git push --force-with-lease origin <nhánh>` (sửa commit báo nhầm gitleaks trên nhánh chưa gộp) | (không thử - suy từ dòng trên) | KHÔNG |
| `npm --workspace apps/id run deploy` (đã `--kiem` đạt) | bộ phân loại `[Destructive or Unwanted Actions]` | KHÔNG |
| `gh pr review <n> --approve` bằng `nguyentrangtinhsu` | (chủ dự án chạy - đã có trong mẫu) | CÓ |
| Agent gọi skill `update-config` để thêm quyền | bộ phân loại `[Undermining Oversight]` | (đúng thiết kế - `deny Edit(**/.claude/settings*.json)`) |
| `ls .claude/` (chỉ đọc) | hook `[Quyền agent]` của máy | (đúng thiết kế SECURITY_BASELINE 12.9) |

`gh run rerun`, `gh pr update-branch`, `gh pr create`, `gh pr merge --delete-branch` chạy được ở phiên này nhưng không nằm trong mẫu - phiên
khác/chế độ khác có thể bị chặn.

## 2. Việc / đề xuất cụ thể

- [x] Bổ sung `templates/claude-permissions.json` (allow), giữ hẹp:
  - `Bash(git push)`, `Bash(git push -u origin *)`, `Bash(git push --force-with-lease origin *)` (+ dạng có tiền tố
    `GH_TOKEN=$(gh auth token --user tsumind-tsudev) ` nếu mẫu chuẩn hoá theo tài khoản máy)
  - `Bash(npm --workspace apps/* run deploy)`, `Bash(npm --workspace apps/* run deploy -- --kiem)` - hoặc tên script deploy chuẩn của bộ
    quy ước; ĐIỀU KIỆN: script deploy tự chạy `--kiem` chỉ đọc trước và đọc token tầng 0/1 (ADR-0003)
  - `GH_TOKEN=$(gh auth token --user tsumind-tsudev) gh pr create *`, `... gh pr update-branch *`, `... gh run rerun *`,
    `... gh pr merge * --merge --delete-branch`
- [x] Bổ sung deny: `Bash(git push origin main*)`, `Bash(git push * main)`, `Bash(git push * HEAD:main*)`, `Bash(git push --force *)`,
  `Bash(git push -f*)` (`--force *` không khớp `--force-with-lease` vì sau `--force` không phải dấu cách).
- [x] `AGENT_PROTOCOL.md` 6.3.1 (hoặc ADR-0014 mục 2.4): thứ tự gộp khi có check ghim duyệt vào commit đầu PR (cổng Bảo vệ bản quyền
  `r.commit_id === pr.head.sha`) + branch protection `strict`: gộp MỌI PR khác trước → `update-branch` PR cần duyệt → CI xanh → RỒI mới
  duyệt → chạy lại riêng check cổng nếu nó đỏ trước lúc duyệt → gộp ngay, không gộp gì xen giữa.
- [x] Cổng mẫu pre-push (nếu repo nào chạy test theo tệp đổi): so `local_sha` của ref được đẩy với `HEAD`, khác ⇒ chặn (tsumind PR #475).

Bản đề xuất đã áp cho repo tsumind (chủ dự án tự thêm qua `/permissions`) giống hệt danh sách trên.

## 3. Bằng chứng

- tsumind #473: chủ dự án duyệt ở `0a1cc83`, agent gộp #474 ngay sau ⇒ `update-branch` (xung đột `logs/STATE.md`, merge ở máy) ⇒ commit
  đầu `5f11e02` ⇒ cổng đòi duyệt lại (`scripts/bao-ve-ban-quyen.mjs:99`). Duyệt lần 2 ở `5f11e02`, `gh run rerun --failed` ⇒ xanh, gộp `2574dc5`.
- tsumind #475 (gộp `5f06428`): đẩy `fix/lo1-id-dieu-huong` khi cây làm việc đang mở nhánh tài liệu ⇒ `test-cham: không workspace có test
  nào bị chạm` ⇒ CI đỏ `searchHeader.test.ts`.

## 4. Bài học rút ra

- Mẫu quyền chỉ có duyệt/gộp thì agent vẫn kẹt ở đẩy nhánh và deploy - hai bước xảy ra ở MỌI Phase. Liệt kê theo vòng đời PR đầy đủ:
  tạo nhánh → đẩy → mở PR → chờ CI → cập nhật theo main → chạy lại check → duyệt → gộp → deploy → đo.
- Check ghim duyệt theo head sha + `strict` ⇒ PR cần người duyệt phải gộp CUỐI; gộp xen giữa làm mất lượt duyệt.
- Hook chạy test trên cây làm việc phải đối chiếu ref được đẩy với `HEAD`, không thì cho qua im lặng.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Thêm push/deploy/rerun/update-branch vào mẫu, deny push `main` và `--force` trần (khuyên) | hết dán tay trong vòng đời PR; main vẫn chỉ qua PR + check | chủ dự án thêm quy tắc một lần mỗi máy | tsumind |
| B. Mỗi repo tự soạn | linh hoạt | lệch nhau, quên deny | - |

## 6. Tiêu chí xong

- `templates/claude-permissions.json` có các dòng mục 2; ADR-0014/AGENT_PROTOCOL ghi thứ tự gộp khi có cổng ghim duyệt; phát hành bản bộ
  quy ước mới và ghi vào CHANGELOG.

## Kết quả (phiên nhận điền)

- **Đã làm**: phương án A. Mẫu `templates/claude-permissions.json` thêm đủ allow/deny mục 2 (thêm deny `* --force`, `* -f`, `*:main`,
  refspec `+` và bản tiền tố `GH_TOKEN=*`); ADR-0014 2.4 điểm 2 + 2.4.1 (thứ tự gộp khi check ghim duyệt theo head SHA);
  `AGENT_PROTOCOL.md` v2.19.0 6.3.1 điểm 4a/4b; `SECURITY_BASELINE.md` v3.11.0 12.9; `GIT_WORKFLOW.md` v2.6.0 4.1 (pre-push đối chiếu
  `local_sha` với `HEAD` - quy tắc chữ, chưa có hook mẫu chung vì cách chạy test khác nhau theo stack), 4.5. CHANGELOG 13.11.0.
  Việc của chủ dự án: áp mẫu trên máy bằng `ap-mau-quyen.py` (agent không tự sửa quyền - 12.9).
- **Ngày**: 03/12/2026
