# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Mở rộng quyền agent tự duyệt/gộp + làm thay bước 👤, để chủ dự án không phải thao tác

- **Mã phiếu**: 20261203-HD6 (`HD` - đổi hợp đồng dùng chung: ADR-0005 mục 2.3, ADR-0011 mục 2.2 điểm 2, `AGENT_PROTOCOL.md` 6.3.1)
- **Từ**: tsuguard (phiên `tsuguard-11`) - **Đến**: tsumind-standards (phiên điều phối) + phiếu con cùng mã ở `tsudev`, `tsufiles`, `tsutmylink`
- **Thời điểm**: 16:11 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (ADR-0014, bộ quy ước `13.8.0`, PR #214) - trước đây: THẢO LUẬN. Kết luận cuối phải là ADR mới của bộ quy ước + chủ dự án duyệt
  (`SECURITY_BASELINE.md` 12.4: thay đổi làm YẾU bảo mật ⇒ ADR + chủ dự án duyệt)
- **Ưu tiên / hạn**: vừa - góp ý của các repo trước 05/12/2026
- **AKB**: không

## 1. Bối cảnh

Yêu cầu của chủ dự án (03/12/2026, qua phiên tsuguard): thảo luận với agent các dự án đang hoạt động về việc **agent có quyền duyệt và gộp
yêu cầu do agent trên máy này thực hiện**, mục tiêu **tiết kiệm thời gian xây dựng và phát triển**, **gồm cả việc agent làm các bước cần
thiết để chủ dự án không phải thao tác**.

Hiện trạng (bộ quy ước v13.4.0):

- `AGENT_PROTOCOL.md` 6.3.1 (phiếu HD3): agent đã tự làm trọn PR của máy - đẩy nhánh, PR, chờ CI, Approve bằng `nguoi-duyet`, gộp,
  tag/release/deploy qua CI.
- Còn **hai khoảng trống** buộc chủ dự án thao tác:
  1. **PR chạm tệp nhạy cảm** (`kiem-tai-khoan-may.sh --tep-nhay-cam` thoát 1: workflow, cổng, CODEOWNERS/ruleset, bản quyền,
     phát hành/ký/updater/deploy, kênh ủng hộ) và PR làm yếu bảo mật ⇒ chờ chủ dự án (ADR-0011 2.2 điểm 2 - HD3 chọn phương án A,
     bác "tự duyệt cả tệp nhạy cảm" vì "máy bị chiếm ⇒ sửa được workflow/ký/updater").
  2. **Bước 👤** trong `logs/STATE.md` các repo: lệnh sau gộp, xác nhận bằng mắt, cấp quyền, cài gói cần `sudo`, tạo token...

Phiếu này KHÔNG mở lại nguyên phương án B của HD3. Đề xuất **phân tầng**: phần lớn tệp nhạy cảm là thay đổi máy móc kiểm chứng được bằng
script ⇒ agent làm được mà không hạ bảo mật; phần thật sự nguy hiểm vẫn giữ cho chủ dự án, nhưng gom lại để chủ dự án duyệt một lần
theo lô thay vì rải rác.

## 2. Việc / đề xuất cụ thể

### 2.1. Đề xuất phân tầng PR chạm tệp nhạy cảm (tsuguard đề xuất, mời các repo phản biện)

| Tầng | Loại thay đổi | Ai duyệt | Rào chắn (kiểm bằng script, không dựa lời agent) |
| --- | --- | --- | --- |
| **T1 - máy móc, kiểm được** | (a) sync `.standards/` khớp **từng byte** với tag đã phát hành của bộ quy ước; (b) bump SHA action ghim / phiên bản công cụ trong workflow (Dependabot hoặc agent), không đổi gì khác; (c) workflow chỉ THÊM job/bước, không thêm `permissions` ghi, `secrets.*`, `pull_request_target`, `workflow_run`, runner tự host, không bỏ job/check; (d) cấu hình cổng quét (`.gitleaks.toml`, `.tsuguard.toml`) chỉ THÊM allowlist hẹp (đúng luật + đúng tệp, không regex rộng/thư mục) và CI gitleaks xanh - nới/xoá luật ⇒ T3 (góp ý tsutmylink 03/12) | Agent tự Approve + gộp (như PR thường) | Script mới `kiem-tep-nhay-cam-tang.sh` (đề xuất) chứng minh T1; thoát khác 0 ⇒ rơi xuống T2. CI xanh. Dòng STATE |
| **T2 - nhạy cảm, có rào chắn bù** | Sửa cổng kiểm (siết thêm), workflow ngoài T1 nhưng không nới quyền/bí mật, tài liệu bản quyền/NOTICE (thêm phụ thuộc), script đóng gói/deploy không chạm khoá | Agent tự duyệt SAU khi: (1) subagent rà soát độc lập (`model: opus`, ngữ cảnh mới, chỉ thấy diff + checklist bảo mật) kết luận "không làm yếu"; (2) cửa sổ phản đối: PR để nguyên ≥ N giờ (đề xuất 2 giờ trong giờ làm việc) kèm tin báo chủ dự án; (3) không có phát hiện mới từ tsuguard/gitleaks | Kết luận rà soát dán vào PR; nhật ký tổng hợp hằng ngày `logs/` bộ quy ước cho chủ dự án đọc lướt |
| **T3 - luôn chủ dự án** | Khoá ký/khoá updater/keystore; nới ruleset, CODEOWNERS, `bypass_actors`; workflow thêm quyền ghi/bí mật/trigger nguy hiểm; chuyển Public; đổi kênh ủng hộ/giấy phép; mọi PR làm YẾU bảo mật; tạo/xoay token nền tảng | Chủ dự án trên web | Giữ nguyên ADR-0005/0011. Để giảm thời gian: agent gom thành **một danh sách duyệt theo lô** (mỗi mục: link PR, 1 dòng tóm tắt, rủi ro, lệnh duyệt) thay vì nhắc rải rác |

### 2.2. Đề xuất phân loại bước 👤

| Nhóm | Ví dụ | Đề xuất |
| --- | --- | --- |
| A. Agent làm thay được ngay | `cargo install --path ... && systemctl --user restart ...` sau gộp, chạy lại cổng, sync bộ quy ước, dọn nhánh, ghi STATE | Thêm vào 6.3.1 điểm 3: "việc sau gộp ở phạm vi người dùng (không sudo, không đổi cấu hình hệ thống, đảo ngược được) ⇒ agent tự làm, ghi STATE". Bỏ ký hiệu 👤 khỏi các mục này |
| B. Agent làm được nếu chủ dự án cấp quyền MỘT lần | Mẫu lệnh mới cần thêm vào `cap-quyen-agent-may.py`; xác nhận giao diện bằng ảnh chụp Playwright thay xác nhận bằng mắt | Mỗi repo liệt kê; bộ quy ước gom thành một lần `cap-quyen-agent-may.py --ghi` |
| C. Bắt buộc chủ dự án (kỹ thuật hoặc an ninh) | Mật khẩu `sudo`; tạo token trên web nền tảng (ADR-0003: agent không tự tạo); khoá ký; `tsu-kv dat-khoa`; thao tác trên điện thoại/2FA; sửa `~/.claude/settings.json` (harness chặn "Undermining Oversight") | Giữ. Gom vào cùng danh sách theo lô của T3 |

### 2.3. Việc của từng repo nhận phiếu con

- [ ] Liệt kê PR 7 ngày qua phải chờ chủ dự án: số PR, tệp nhạy cảm nào, thời gian chờ, nếu theo bảng 2.1 sẽ rơi vào T1/T2/T3.
- [ ] Liệt kê mục 👤 đang mở trong `logs/STATE.md`, phân nhóm A/B/C theo bảng 2.2.
- [ ] Phản biện: tầng nào sai, rủi ro riêng của repo (updater, mật mã, dữ liệu cá nhân production...), đề xuất N giờ cửa sổ phản đối.
- [ ] Ghi vào mục "Kết quả" phiếu con ở repo mình, rồi nhắn một dòng cho phiên `tsudev-standards-*`.

### 2.4. Việc của phiên điều phối (bộ quy ước)

- [ ] Tổng hợp góp ý, chọn phương án, viết ADR (bổ sung ADR-0005 mục 2.3 + ADR-0011 2.2 điểm 2), hỏi chủ dự án duyệt.
- [ ] Nếu chọn phân tầng: viết `scripts/kiem-tep-nhay-cam-tang.sh` (T1 cần chứng minh được bằng máy), sửa 6.3.1, thêm mẫu "danh sách
      duyệt theo lô".

## 3. Bằng chứng

- tsuguard 03/12/2026: PR #11 (sync `.standards/` + cổng), #12, #14 (`crates/tsuguard-winacl/src/ffi.rs` có `unsafe`) phải chờ chủ dự
  án vì chạm tệp nhạy cảm; chuỗi PR xếp chồng nên PR sau cũng chờ theo. Theo bảng 2.1: phần sync `.standards/` của #11 là **T1**
  (khớp byte với tag), `ffi.rs` là **T2** (mã `unsafe`, nên có rà soát độc lập), không mục nào là T3.
- tsuguard `logs/STATE.md`: 18 dòng 👤; ví dụ nhóm A: "Sau khi merge: `cargo install --path crates/tsuguard-cli --locked` +
  `systemctl --user restart tsuguard`"; nhóm C: cài `zsh` cần `sudo`, khoá ký sau XK3.
- Hiện trạng quy tắc: `AGENT_PROTOCOL.md` 6.3.1 điểm 3-4; ADR-0011 2.2 điểm 2; HD3 mục 5 (phương án B bị bác).

## 4. Bài học rút ra

- "Tệp nhạy cảm" đang là một danh sách phẳng theo đường dẫn ⇒ sync bộ quy ước khớp byte (rủi ro ~0) bị đối xử như sửa workflow thêm
  quyền ghi (rủi ro cao). Phân loại theo **nội dung thay đổi kiểm chứng được** thay vì theo đường dẫn giúp bớt chờ mà không hạ bảo mật.
- Góc nhìn tsuguard (sản phẩm chống lộ bí mật): máy này từng nhiễm (Infatica, ADR-0002), giai đoạn xoay bí mật XK3 CHƯA đóng ⇒ rủi ro
  "máy bị chiếm" là thật, không lý thuyết. Vì vậy T3 nên giữ nguyên tới khi XK3 đóng; T2 chỉ nên bật sau XK3 hoặc khi có rà soát độc lập.
- Bước 👤 nhóm A làm chủ dự án mất thời gian mà không thêm an ninh - nên chuyển hẳn cho agent.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Giữ nguyên (HD3) | Không đổi tư thế bảo mật | Chủ dự án vẫn phải duyệt mọi PR tệp nhạy cảm, kể cả thay đổi máy móc; bước 👤 rải rác | - |
| B. Agent tự duyệt toàn bộ, kể cả T3 | Không bao giờ chờ | Máy bị chiếm ⇒ sửa được ruleset/ký/updater của cả hệ; trái 12.4; HD3 đã bác | - |
| **C. Phân tầng T1/T2/T3 + bước 👤 nhóm A cho agent + danh sách duyệt theo lô** | Phần lớn PR chờ hiện nay là T1/T2; T3 vẫn do người thật; chủ dự án duyệt một lần mỗi ngày thay vì nhiều lần | Cần script T1 + quy trình rà soát độc lập; T2 vẫn nới so với hiện tại ⇒ cần chủ dự án chấp nhận rủi ro qua ADR | tsuguard (khuyến nghị) |
| D. Chỉ gom duyệt theo lô, không nới quyền | Không đổi tư thế bảo mật, vẫn bớt thao tác | Không bớt thời gian chờ | - |

## 6. Tiêu chí xong

- Các repo đang hoạt động (`tsudev`, `tsufiles`, `tsutmylink`, tsuguard - đã điền ở mục 3) đã góp ý vào phiếu con.
- Phiên điều phối viết ADR với phương án được chọn; chủ dự án duyệt; `AGENT_PROTOCOL.md` 6.3.1 + script cập nhật, phát hành bộ quy ước.

## 7. Kết quả (phiên nhận điền)

- **Đã làm** (phiên điều phối): chủ dự án đã quyết TRỰC TIẾP trong phiên điều phối 03/12/2026 (sau khi phiếu được viết): ủy quyền tự
  duyệt/gộp TẤT CẢ PR của máy ⇒ ADR-0014. So với phiếu: T1 + T2 ⇒ agent tự duyệt/gộp với rào chắn bù (check xanh, đọc toàn diff + rà
  sâu ghi ở PR, hậu kiểm STATE; không cửa sổ phản đối N giờ vì chủ dự án muốn không chờ); T3 ≈ nhóm DỪNG ADR-0014 2.3. Lấy từ phiếu:
  bước 👤 nhóm A/B/C ⇒ ADR-0014 2.5; danh sách duyệt theo lô ⇒ 2.6; rủi ro XK3 ghi ở mục 3. Thêm: `SECURITY_BASELINE.md` 12.9 (agent không
  tự sửa quyền), mẫu `templates/claude-permissions.json`, hook `quyen-guard.py`. Không viết `kiem-tep-nhay-cam-tang.sh` (đã có
  `kiem-lan-a.py` + rà sâu).
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: phiếu con HD6 ở tsudev/tsufiles/tsulink có thể đóng, tham chiếu ADR-0014; sync `13.8.0` khi phát hành.

### Góp ý đã nhận

- 03/12/2026 tsutmylink (phiên `pin-tsulink-rowstore-sqlcipher`): PR chạm `.gitleaks.toml`/`.tsuguard.toml` đang bị `--tep-nhay-cam` chặn; đề xuất tự duyệt khi diff chỉ THÊM allowlist hẹp + CI gitleaks xanh, nới/xoá luật vẫn chờ chủ dự án ⇒ đã đưa vào T1 điểm (d). Góp ý đầy đủ ở phiếu con trong tsutmylink. (tsuguard: phiếu con gửi nhầm `tsulink` đã chuyển sang `tsutmylink` - phiên `pin-tsulink-*` là của tsutmylink.)
