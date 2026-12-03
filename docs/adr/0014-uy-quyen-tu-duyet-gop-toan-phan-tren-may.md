# ADR-0014: Ủy quyền toàn phần cho agent trên máy tự duyệt + gộp mọi PR (kể cả tệp nhạy cảm), giữ rào chắn bù

- **Trạng thái**: ĐÃ CHẤP NHẬN - chủ dự án quyết 03/12/2026 trong phiên điều phối: "Tôi uỷ quyền cho phép bạn tự động thực hiện duyệt và
  gộp tất cả (bao gồm bổ sung vào quy ước cho phép mọi agent tự thực hiện duyệt/gộp trên máy tính này, mục đích nhằm giúp tiết kiệm thời
  gian và tôi không cần phải thao tác thủ công)". Bộ quy ước `v13.8.0`. Đây là thay đổi NỚI quy trình (`SECURITY_BASELINE.md` 12.4) có
  chủ dự án duyệt rõ - đúng thủ tục "ADR + chủ dự án duyệt".
- **Ngày**: 03/12/2026
- **Sửa**: ADR-0005 mục 2.3 (tệp nhạy cảm không còn bắt buộc chờ chủ dự án), ADR-0013 (làn B không còn chờ người - thành làn "rà sâu").
  ADR-0002, ADR-0004, ADR-0011 GIỮ NGUYÊN (vẫn bắt buộc người duyệt trên `main`; tài khoản `nguyentrangtinhsu` là người duyệt).
- **Nguồn**: lời chủ dự án ở phiên điều phối + phiếu `20261203-KN9` (phiên tsufiles, phương án A: nhóm DỪNG tối thiểu).
- **Liên quan**: `AGENT_PROTOCOL.md` 6.3.1, `GIT_WORKFLOW.md`, `scripts/kiem-tai-khoan-may.sh`, `scripts/kiem-lan-a.py`

## 1. Bối cảnh

Sau ADR-0013 vẫn còn PR làn B (chạm `scripts/kiem-*`, workflow, cổng) kẹt chờ chủ dự án; chủ dự án muốn không phải thao tác thủ công.

## 2. Quyết định

### 2.1. Phạm vi

Mọi agent/subagent chạy trên máy này (tài khoản vai trò `agent` trong `tai-khoan-may.tsv`) ĐƯỢC tự Approve (bằng nhãn `nguoi-duyet`
theo ADR-0005 2.1) và tự gộp MỌI PR của repo trong `~/projects` do tài khoản trên máy tạo, kể cả PR chạm tệp nhạy cảm ADR-0005 2.3.

### 2.2. Rào chắn bù - `MUST`, thiếu một ⇒ không gộp, ghi STATE + báo chủ dự án

1. Mọi check bắt buộc xanh; KHÔNG `gh pr merge --admin`, không tắt/nới ruleset, không bỏ check để gộp.
2. Agent đọc TOÀN diff trước khi Approve; nội dung Approve nêu đã đọc gì + kết luận.
3. PR làn B (theo `kiem-lan-a.py`/`kiem-tai-khoan-may.sh --tep-nhay-cam`) ⇒ rà sâu: kiểm nới `permissions`, `pull_request_target`, action
   mới chưa ghim SHA, bước ký/deploy/updater, lệnh shell ghép chuỗi từ dữ liệu ngoài, bí mật; ghi kết quả rà vào bình luận PR.
4. Tác giả PR là tài khoản trên máy (`agent`) hoặc Dependabot theo ADR-0004 2.3. PR từ tài khoản ngoài máy/fork lạ ⇒ KHÔNG tự gộp, báo ngay.
5. Hậu kiểm: mỗi lần tự gộp PR làn B ghi một dòng STATE (`PR #n, làn B, đã rà: <tóm tắt>`).

### 2.3. Nhóm DỪNG tối thiểu - vẫn báo chủ dự án (không thuộc ủy quyền này)

Giữ theo phiếu KN9 phương án A: đây là đường rút bí mật/chiếm chuỗi phát hành khi agent bị chèn lệnh (issue, tệp tải về, PR ngoài);
hiếm khi chạm nên chi phí giữ thấp. Chủ dự án muốn bỏ nhóm này ⇒ ADR thay thế.

1. Khoá/chứng thư ký, khoá updater, cấu hình ký phát hành (kể cả xoay khoá - quy tắc toàn máy).
2. Workflow THÊM hoặc NỚI `permissions`, bí mật (`secrets.*`), `environment`, trigger `pull_request_target`/`workflow_run`.
3. Action bên thứ ba CHƯA từng dùng ở repo (action đã có, chỉ đổi SHA ghim ⇒ được tự gộp).
4. `CODEOWNERS`, ruleset, bảo vệ nhánh.
5. Mọi PR làm YẾU tư thế bảo mật (gỡ/nới cổng, tắt quét bí mật/CodeQL) chưa có ADR được chủ dự án duyệt.
6. Hành động không đảo ngược ngoài PR: xoá repo/nhánh được bảo vệ, đổi tên repo (tên cũ bất khả xâm phạm), đổi visibility.

### 2.4. Lớp quyền của Claude Code (ngoài bộ quy ước)

Bộ phân loại quyền của Claude Code (auto mode) chặn `gh pr review --approve` bằng nhãn `nguoi-duyet` cho PR có tệp nhạy cảm, lý do
`[Undermining Oversight]` (đo 03/12/2026 ở tsufiles và phiên điều phối) - ADR này KHÔNG mở được lớp đó.

1. Agent `MUST NOT` tự thêm quy tắc `allow`, sửa `~/.claude/settings.json` hay tìm cách lách (đổi lệnh, script, subagent).
2. Chủ dự án tự thêm (qua `/permissions`), theo mẫu hẹp nhất `templates/claude-permissions.json` (`SECURITY_BASELINE.md` 12.9): `allow`
   chỉ `gh pr review <n> --approve [--body ...]` bằng nhãn `nguyentrangtinhsu` và `gh pr merge <n> --merge [--match-head-commit <sha>]`
   bằng nhãn `tsumind-tsudev`; `deny` mọi dạng `--admin`. Cảnh báo: quy tắc `allow` tắt lớp "Undermining Oversight" cho đúng các lệnh
   đó trên MỌI phiên của máy; hook `quyen-guard.py`, `ghi-github-guard.py` và `deny` vẫn chạy. Lệnh phải đứng RIÊNG (không ghép `;`/`&&`
   với lệnh khác), nếu không sẽ không khớp quy tắc và rơi về bộ phân loại.
3. Dự phòng khi chưa có quy tắc: agent đưa chủ dự án một dòng `! <lệnh>` sẵn chạy cho mỗi PR (Approve rồi gộp), làm tiếp việc khác -
   không dừng cả phiên.

## 3. Hệ quả

- Không còn hàng đợi chủ dự án cho PR nội bộ; rủi ro chuyển sang chất lượng rà của agent - bù bằng 2.2 và hậu kiểm STATE.
- Chủ dự án có thể thu hồi bất cứ lúc nào bằng một ADR thay thế.
