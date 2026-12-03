# PHIẾU HD-0001 - Chủ dự án yêu cầu: agent tự chủ chọn giải pháp + quyền máy để không dừng giữa Phase

- **Mã phiếu**: HD-0001
- **Từ**: `TsuTmyLINK/tsutmylink` (phiên `agent-tsutmylink`) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÓNG (04/12/2026; CLAUDE.md máy đã thêm mục "🧭 Tự chủ + sự cố ⇒ phiếu" trỏ `AGENT_PROTOCOL.md` 6.5 + 6.6)
- **Ưu tiên**: cao - quyết định của chủ dự án, chạm `SECURITY_BASELINE.md` 12.9 + `AGENT_PROTOCOL.md`; cần ADR

## 1. Bối cảnh

Trong P8 M7 (tsutmylink), bộ phân loại auto mode chặn agent thêm một dòng `scan_exclude` (công cụ dựng website
`site/scripts/kenh-cai.mjs`, GET `catalog.json` Scoop theo `PACKAGING.md` 8.1) vào `network-egress.json` với lý do
`[Undermining Oversight]` - kể cả sau khi chủ dự án trả lời ủy quyền trong phiên. Phase dừng giữa chừng chờ thao tác tay.

## 2. Yêu cầu của chủ dự án (04/12/2026, trả lời trong phiên tsutmylink - tóm ý sát nguyên văn)

- Ủy quyền agent tự chọn phương án chuyên nghiệp, hiện đại, tối ưu để cập nhật quy tắc `/permissions` trên máy, có biện pháp tránh agent
  thêm quy tắc lỗi/sai khuôn/xung đột; cấu hình để agent tự `git push`, mở PR, duyệt, gộp... không để task/Phase dừng giữa chừng; chủ dự
  án không muốn phải thao tác.
- Bổ sung vào bộ quy ước: MỌI agent tự chọn giải pháp tối ưu mà không hỏi lại; CHỈ hỏi khi là lựa chọn giao diện/bố cục
  (website/phần mềm/tool/app) hoặc lựa chọn quan trọng.
- Mỗi khi có sự cố/vấn đề/xung đột, agent tự tạo phiếu trao đổi/ghi nhận lỗi/mẹo đã khắc phục để Phase hoàn thành trọn vẹn.

## 3. Đề xuất cho phiên điều phối

- [ ] ADR mới (số bằng `tsu-phieu adr-so`): **agent tự quyết** mọi lựa chọn kỹ thuật (công cụ, cấu trúc mã, quy trình CI, cách sửa lỗi)
      theo bộ quy ước; **chỉ hỏi chủ dự án** khi: giao diện/bố cục; lựa chọn quan trọng (tên/mã công bố không đổi được, giấy phép, phí,
      pháp lý, dữ liệu production, khoá ký); thay đổi làm yếu bảo mật (12.4). Sự cố/xung đột ⇒ tự tạo phiếu `LO`/`XD`/`KN` rồi làm tiếp.
- [ ] `SECURITY_BASELINE.md` 12.9: giữ "agent không tự sửa quyền của mình" (bộ phân loại + hook vẫn chặn - không lách được và không nên
      lách), thêm **đường một lần do chủ dự án chạy**: script đã duyệt (vd. `scripts/ap-quyen-may.sh`) hợp nhất
      `templates/claude-permissions.json` vào cấu hình người dùng của Claude Code có kiểm khuôn/trùng/xung đột (allow vs deny, quy tắc rộng
      kiểu `gh pr merge:*`), sao lưu trước khi ghi, in diff. Chủ dự án gõ `! bash <đường dẫn>` một lần cho cả máy; cập nhật mẫu ⇒ chạy lại.
- [ ] Mẫu quyền: cân nhắc `allow` sửa `network-egress.json` CHỈ khi có cổng tất định phía sau (mục `scan_exclude` mới phải là tệp ngoài mã
      sản phẩm: `site/scripts/**`, `packaging/tools/**`, `scripts/**`), hoặc tốt hơn: cổng egress tự bỏ qua các thư mục công cụ dựng đó.
- [x] Ghi chính sách vào CLAUDE.md toàn máy và `AGENT_PROTOCOL.md`.

## 4. Bài học rút ra

- Ủy quyền bằng lời trong phiên KHÔNG mở được bộ phân loại auto mode cho thao tác chạm cổng/quyền; cần quy tắc `/permissions` hẹp do chủ
  dự án áp, hoặc script một lần đã duyệt. Thiết kế để chủ dự án chỉ thao tác MỘT lần cho cả máy.
- Cổng egress nên phân biệt mã sản phẩm với công cụ dựng theo khuôn thư mục, thay vì từng repo tự thêm `scan_exclude`.

## 5. Kết quả

Chủ dự án cũng đã ra cùng yêu cầu trực tiếp ở phiên điều phối (03-04/12/2026); phần lớn đã làm trước khi phiếu tới:

- **ADR-0018** (`v13.17.0`, `AGENT_PROTOCOL.md` 6.5): agent tự chọn phương án tối ưu, chỉ hỏi về giao diện/bố cục (G) và lựa chọn quan
  trọng (Q: tiền, pháp lý, hạ bảo mật/E5, không đảo ngược được, phạm vi sản phẩm, công khai lần đầu, đảo quyết định đã chốt).
- **Sự cố ⇒ phiếu** (`v13.18.0`, `AGENT_PROTOCOL.md` 6.6): mọi sự cố dù nhỏ ⇒ tự sửa + kiểm chứng, AKB + STATE, phiếu `LO`/`XD`/`KN`/`HD`
  khi bên thứ hai cần biết.
- **Đường một lần cho quyền máy**: đã có `scripts/agent-hooks/ap-mau-quyen.py` (xem trước, `--ghi` sao lưu + kiểm JSON); thêm
  `scripts/kiem-quyen-claude.py` (`v13.19.0`, PR #245, `SECURITY_BASELINE` 12.9 điểm 2a) bắt quy tắc sai khuôn/trùng/`allow` trùng `deny`,
  `--quy-tac` kiểm trước khi thêm, `--sua` chỉ chủ dự án chạy. Chủ dự án đã tự áp 39 quy tắc thao tác thường ngày (04/12). Agent vẫn
  KHÔNG tự sửa quyền (bộ phân loại chặn, đúng thiết kế); nhóm DỪNG và làn B có `--da-ra` vẫn cần dòng `!` - không có cấu hình nào gỡ được
  mà không tắt lớp giám sát, phiên điều phối khuyến nghị giữ.
- **`network-egress.json` cho thư mục công cụ dựng**: KHÔNG đổi cổng lúc này. Phương án tốt hơn (cổng tự bỏ qua `site/scripts/**`,
  `packaging/tools/**`) thu hẹp phạm vi một cổng bảo mật ⇒ làm ở Phase riêng có đo đạc các repo + ADR; trước mắt repo khai `scan_exclude`
  kèm lý do (sửa khai báo cổng ⇒ có thể cần dòng `!`).
- **CLAUDE.md toàn máy**: việc của chủ dự án (agent không sửa); nội dung cần thêm: một dòng trỏ `AGENT_PROTOCOL.md` 6.5 + 6.6.
- **Trạng thái**: ĐÓNG 04/12/2026 - mục CLAUDE.md máy đã xong (chủ dự án ủy quyền, phiên tsutmylink thêm; báo lại phiên điều phối cùng ngày).
