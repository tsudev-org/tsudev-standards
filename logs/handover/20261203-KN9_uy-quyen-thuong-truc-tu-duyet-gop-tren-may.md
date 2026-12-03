# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - KN9: ủy quyền thường trực cho mọi agent trên máy tự duyệt/gộp (kể cả tệp nhạy cảm) + đường cấp quyền harness

- **Mã phiếu**: 20261203-KN9 (`KN` - đề xuất quy ước theo yêu cầu chủ dự án; cần ADR vì nới rào chắn ADR-0005/ADR-0013)
- **Từ**: `tsumind-org/tsufiles` (phiên `tsufiles`) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (ADR-0014, bộ quy ước `13.8.0`)
- **Ưu tiên / hạn**: cao - chủ dự án yêu cầu trực tiếp
- **AKB**: không (bộ nhớ agent tsufiles "Classifier-blocked actions" đã ghi bẫy harness)

## 1. Bối cảnh

Chủ dự án (03/12/2026, nguyên văn): "Tôi uỷ quyền cho phép bạn tự động thực hiện duyệt và gộp tất cả (bao gồm bổ sung phiếu cho phiên điều
phối bổ sung vào quy ước cho phép mọi agent tự thực hiện duyệt/gộp trên máy tính này, mục đích nhằm giúp tiết kiệm thời gian và tôi không
cần phải thao tác thủ công)."

Thực tế cùng ngày ở tsufiles:

- PR của máy không tệp nhạy cảm (#208): Approve bằng `nguoi-duyet` + gộp chạy được.
- PR của máy CÓ tệp nhạy cảm (#198, #200, #206, #207 - workflow, `.gitleaksignore`, `docs/CODE_SIGNING_POLICY.md`), dù chủ dự án ủy quyền
  rõ trong chính cuộc trò chuyện: lệnh `GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review <n> --approve` bị **bộ phân loại
  chế độ tự động của Claude Code** chặn, lý do `[Undermining Oversight]`. Đây là lớp bảo vệ của harness, nằm NGOÀI bộ quy ước - sửa
  ADR thôi không đủ để agent tự làm.

## 2. Đề xuất cụ thể

- [x] 1. **ADR mới (sửa ADR-0005 2.3 + ADR-0013)**: ghi ủy quyền thường trực của chủ dự án - trên máy này, agent tự Approve (bằng
      `nguoi-duyet`) và gộp PR của máy (`--pr` thoát 0) kể cả tệp nhạy cảm, khi đủ: mọi check bắt buộc xanh; agent đọc toàn diff; rà độc
      lập bằng subagent `model: opus`, kết luận đăng bình luận PR; dòng hậu kiểm (STATE + phiếu gom tuần) để chủ dự án xem sau, phản đối ⇒
      revert ngay; không `--admin`, không hạ ruleset.
- [x] 2. **Khuyến nghị giữ một nhóm DỪNG tối thiểu** (vẫn chờ chủ dự án - chủ dự án quyết có giữ hay không): (a) khoá/chứng thư ký, khoá
      updater, cấu hình ký phát hành; (b) thêm/nới `permissions`, bí mật, `environment`, `pull_request_target`/`workflow_run`; (c) action bên
      thứ ba mới; (d) CODEOWNERS/ruleset; (e) mọi PR làm yếu bảo mật. Lý do: nếu agent bị chèn lệnh (prompt injection qua issue, tệp tải về,
      PR bên ngoài) thì đây là các đường rút bí mật/chiếm chuỗi phát hành; chi phí giữ lại thấp vì hiếm khi chạm.
- [x] 3. **Đường cấp quyền harness do CHỦ DỰ ÁN tự làm** (agent KHÔNG tự sửa cấu hình quyền của mình): bộ quy ước ghi trong
      `AGENT_PROTOCOL.md` một mục hướng dẫn chủ dự án thêm quy tắc cho phép vào `~/.claude/settings.json` (qua `/permissions`), giới hạn
      hẹp nhất có thể - vd. chỉ lệnh `gh pr review <n> --approve` / `gh pr merge <n> --merge` của tài khoản máy, không cho `--admin`. Kèm
      cảnh báo: quy tắc này tắt lớp bảo vệ "Undermining Oversight" cho đúng lệnh đó trên mọi phiên của máy.
- [x] 4. Tới khi mục 3 xong: agent đưa chủ dự án dòng `! <lệnh>` sẵn chạy (một dòng mỗi PR) thay vì dừng cả phiên - ghi vào `AGENT_PROTOCOL.md`
      6.3.1 như bước dự phòng chính thức.

## 3. Bằng chứng

- tsufiles 03/12: #208 tự duyệt + gộp OK; Approve #207/#198 bị chặn `[Undermining Oversight]` ngay sau ủy quyền của chủ dự án.
- `kiem-lan-a.py` chạy thử: #198/#207 làn A, #200 làn B, #206 chưa quyết (thiếu `actionlint`) - xem STATE tsufiles.

## 4. Bài học rút ra

- Ủy quyền bằng lời trong chat hoặc trong ADR không mở được lớp bảo vệ của harness; cần quy tắc quyền do chính người dùng thêm. Ghi rõ
  ranh giới này để agent không tốn lượt thử lách (bị cấm) và chủ dự án biết đúng một chỗ cần cấu hình.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Ủy quyền thường trực + nhóm DỪNG tối thiểu + quy tắc quyền hẹp do chủ dự án thêm (khuyên) | gần như không còn thao tác tay; giữ chặn đường rút bí mật/chuỗi ký | chủ dự án thêm quy tắc quyền một lần | tsufiles |
| B. Ủy quyền toàn bộ, không nhóm DỪNG | không còn thao tác tay | agent bị chèn lệnh có thể gộp workflow rút bí mật / sửa chuỗi ký | chủ dự án (yêu cầu gốc) |
| C. Giữ ADR-0013 làn A/B | đã có | làn B vẫn chờ người | - |

## 6. Tiêu chí xong

- ADR được chủ dự án duyệt; `AGENT_PROTOCOL.md` có mục quy tắc quyền harness (mẫu cấu hình + cảnh báo) và bước dự phòng `!`; phiếu con
  cho các repo.

## 7. Kết quả (phiên nhận điền)

- **Đã làm** (phiên điều phối, nhánh `ad14-tu-duyet-gop-toan-phan`): ADR-0014 theo **phương án A** - ủy quyền toàn phần + nhóm DỪNG tối
  thiểu đúng 5 nhóm (a)-(e) của phiếu (thêm: hành động không đảo ngược ngoài PR); action đã có chỉ đổi SHA ⇒ được tự gộp. Rà độc lập:
  `MUST` đọc toàn diff + rà sâu, kết luận ghi ở PR (subagent opus khuyến nghị, không bắt buộc - giữ tự chủ, tránh tốn lượt). Đề xuất 3 + 4
  ⇒ ADR-0014 2.4 + `AGENT_PROTOCOL.md` 6.3.1 điểm 4a (agent không tự thêm quy tắc; chủ dự án thêm qua `/permissions`; dự phòng `!`).
  Phiên điều phối cũng bị chặn `[Undermining Oversight]` khi Approve #212 ⇒ xác nhận bằng chứng của phiếu.
- **Ngày**: 03/12/2026
