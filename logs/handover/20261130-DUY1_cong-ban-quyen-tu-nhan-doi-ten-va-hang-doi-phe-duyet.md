# PHIẾU BÀN GIAO - Cổng "Bảo vệ bản quyền": tự cho qua thay đổi đổi-tên máy móc + hàng đợi phê duyệt của chủ dự án

- **Mã phiếu**: 20261130-DUY1
- **Từ**: phiên `projects` (Claude Code), theo ủy quyền của chủ dự án 30/11/2026 ~23:10 - **Đến**: phiên điều phối `tsudev-standards`
- **Thời điểm**: 23:15 30/11/2026
- **Trạng thái**: XONG phần điều phối (`v10.9.0`, ADR-0001, 01/12/2026); chờ [OWNER] duyệt PR + 4 PR nâng cổng (phiếu DUY1R)
- **Liên quan**: ACC1, D-18/D-19, B11, PR tsumind#430/#431, homebrew-tap#16, scoop-bucket#38, linux-packages#35

## 1. Yêu cầu của chủ dự án (nguyên ý)

> "Có phương án/giải pháp nào để agent có thể tự bấm Approve bằng tài khoản nguyentrangtinhsu mà vẫn đảm bảo tuyệt đối an toàn
> bảo mật ... (agent kiểm tra/đối chiếu nếu là các bản cần phê duyệt của chính các agent/dự án và các tài khoản GitHub đang đăng
> nhập trên máy này thì agent sẽ phê duyệt, còn lại để người dùng tự Approve)."
> Sau đó: "Tôi uỷ quyền cho phép bạn tự chọn các phương án/giải pháp chuyên nghiệp/hiện đại/tối ưu và đảm bảo tuyệt đối an toàn
> bảo mật cho tất cả dự án/project trên máy tính này."

## 2. Quyết định (phiên `projects` chọn theo ủy quyền)

**BÁC BỎ: agent Approve bằng tài khoản chủ dự án**, kể cả có "đối chiếu PR là của agent/tài khoản trên máy này":
- Cổng tồn tại để chặn CHÍNH agent (đầu `scripts/bao-ve-ban-quyen.mjs`: người duyệt là "tài khoản mà không phiên Agent AI nào dùng").
  Tác giả = người duyệt ⇒ mất kiểm soát hai bên.
- "Do máy này tạo" không phải ranh giới tin cậy: agent sửa nhầm, bị chèn lệnh (nội dung dán, issue, tệp tải về) hay phiên bị chiếm
  đều sinh PR "của máy này"; bước đối chiếu lại do chính agent đó chạy.
- `CLAUDE.md` Zero Secret Exposure điểm 8 + `SECURITY_BASELINE.md` mục 12.4: thay đổi làm yếu bảo mật ⇒ ADR + chủ dự án duyệt.

**CHỌN**:
1. **Miễn trừ tất định cho đổi tên máy móc, chạy trong CI** (giảm gần hết lượt duyệt tay của đợt tsudev→tsumind).
2. **Hàng đợi phê duyệt** gom một chỗ cho chủ dự án duyệt một lượt (web/GitHub Mobile).
3. **Tách hẳn tài khoản duyệt khỏi máy agent** (mục 4).

## 3. Việc cho phiên điều phối `tsudev-standards`

### 3.1. Miễn trừ đổi tên trong cổng (ADR bắt buộc)
- [ ] ADR "Cổng bản quyền: miễn trừ thay URL/handle theo bảng đổi tên cố định".
- [ ] `config/ban-quyen.json` thêm `doi_ten_duoc_phep`: danh sách cặp chuỗi cố định, một chiều, ví dụ
      `["github.com/tsudev-org/", "github.com/tsumind-org/"]`, `["@tsudev-org/chu-so-huu", "@tsumind-org/chu-so-huu"]`,
      `["@tsudev-tsudev", "@tsumind-org/chu-so-huu"]`. KHÔNG regexp, KHÔNG ký tự đại diện.
- [ ] `findIssues()`: một dòng bị xoá được coi là KHÔNG xoá bản quyền khi trong CÙNG hunk có dòng thêm **bằng đúng từng ký tự** với
      dòng xoá sau khi áp các cặp `doi_ten_duoc_phep` (ghép 1-1, mỗi dòng thêm chỉ dùng một lần). Mọi khác biệt khác ⇒ vẫn đòi duyệt.
- [ ] KHÔNG miễn trừ (luôn đòi duyệt): `LICENSE*`, `NOTICE*`, `scripts/bao-ve-ban-quyen.mjs`, `config/ban-quyen.json`, workflow cổng,
      `CODEOWNERS` khi thêm/bớt người (chỉ miễn trừ khi đúng cặp trong bảng), xoá dòng không có dòng thay thế, đổi câu chữ.
- [ ] Giữ nguyên kiến trúc an toàn hiện có: `pull_request_target`, mã cổng + config lấy từ nhánh GỐC, chỉ đọc PR qua API ⇒ PR không
      tự thêm cặp miễn trừ cho chính mình.
- [ ] Test (`bao-ve-ban-quyen-tu-kiem.yml`): dương (đổi đúng URL ⇒ đạt), âm (đổi URL + sửa chữ; xoá dòng; thêm người vào CODEOWNERS;
      sửa NOTICE; cặp không có trong bảng; một dòng thêm dùng cho hai dòng xoá ⇒ đều KHÔNG đạt).
- [ ] Đưa bản cổng chuẩn vào bộ quy ước + `sync-standards.sh` (hiện 4 bản giống nhau md5 `073b8acc…`: tsumind, homebrew-tap,
      scoop-bucket, linux-packages). PR sửa cổng ở mỗi repo sẽ cần chủ dự án duyệt MỘT lần - đúng thiết kế.

### 3.2. Hàng đợi phê duyệt
- [ ] Script chỉ đọc (vd. `scripts/hang-doi-phe-duyet.sh`): liệt kê PR mở ở `tsumind-org`, `TsuGameLabs`, tài khoản cá nhân có check
      "Bảo vệ bản quyền" đỏ hoặc chờ review của `@tsumind-org/chu-so-huu`; in repo, số PR, tiêu đề, tệp được bảo vệ, link
      `.../pull/<n>/files`. Agent CHỈ báo danh sách cho chủ dự án, không duyệt.
- [ ] `AGENT_PROTOCOL.md`: agent gặp cổng đòi duyệt ⇒ ghi vào hàng đợi (`logs/PHE_DUYET.md` hoặc output script), báo MỘT lần cuối phiên,
      không lách, không hoàn tác nội dung chỉ để tránh duyệt khi thay đổi đó là cần thiết.

### 3.3. Nguyên tắc tài khoản duyệt
- [ ] `SECURITY_BASELINE.md`: tài khoản trong `nguoi_duyet` (`nguyentrangtinhsu`) KHÔNG được đăng nhập ở `gh`/git/trình duyệt mà agent
      điều khiển trên máy agent; duyệt trên web/GitHub Mobile, có 2FA. Agent thấy token tài khoản duyệt trên máy ⇒ báo (mục 4).
- [ ] Danh sách nội bộ trong `tsumind` (`scripts/eco-contributors.js` `OWNER_LOGINS`, `scripts/he-sinh-thai/tin-hieu.mjs` `NOI_BO`)
      thêm `tsumind-tsudev` (đổi tên 30/11, ACC1) - phiếu cho repo `tsumind`.

## 4. Phát hiện bảo mật (báo chủ dự án - SECURITY_BASELINE 12.3)

- `gh` dùng chung trên máy đang đăng nhập `nguyentrangtinhsu` (`~/.config/gh/hosts.yml`) - trái giả định của cổng: mọi phiên agent
  đều lấy được token của tài khoản duyệt. Không script nào trên máy dùng token này (đã kiểm 30/11).
- Phiên `projects` thử `gh auth logout --user nguyentrangtinhsu` ⇒ bộ phân loại quyền CHẶN; không lách. **[OWNER]** tự làm:
  1. `gh auth logout --hostname github.com --user nguyentrangtinhsu`
  2. github.com (đăng nhập `nguyentrangtinhsu`) → Settings → Applications → Authorized OAuth Apps → **GitHub CLI** → Revoke
     (logout chỉ xoá token ở máy, không thu hồi phía GitHub).
  3. Kiểm: `gh auth status` không còn `nguyentrangtinhsu`.

## 5. Ràng buộc

- Không agent nào Approve thay chủ dự án, kể cả bằng tài khoản khác trong `nguoi_duyet`.
- Không sửa cổng qua PR tự duyệt; không thêm bypass ruleset cho cổng.
- Không in token.

## 6. Kết quả (01/12/2026, phiên điều phối projects-40)

- 3.1: ADR-0001; cổng chuẩn `templates/ban-quyen/` (bảng `doi_ten_duoc_phep`, khớp đúng thứ tự ở tệp bảo vệ, 25 test gồm mọi ca âm của
  phiếu + vá lỗ `-- Copyright`); `check-standards.sh` 5d; phiếu DUY1R ở 4 repo.
- 3.2: `scripts/hang-doi-phe-duyet.mjs` (thay `.sh` đề xuất: tái dùng logic cổng để in tệp cần duyệt); `AGENT_PROTOCOL.md` 6.2.
- 3.3: `SECURITY_BASELINE.md` 12.5; `OWNER_LOGINS`/`NOI_BO` ở phiếu DUY1R của `tsumind`.
- Mục 4: `gh auth status` 01/12 không còn `nguyentrangtinhsu`; còn [OWNER] Revoke OAuth App.
