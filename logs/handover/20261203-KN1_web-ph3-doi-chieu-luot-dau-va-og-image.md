# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - PH3 xong: kinh nghiệm đối chiếu website sản phẩm và trạng thái nền tảng ADR-0009

- **Mã phiếu**: 20261203-KN1 (`KN` kinh nghiệm)
- **Từ**: `tsumind-org/tsumind` (phiên `tsudev-18`, website chính) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 01:30 03/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: thấp
- **AKB**: LES-20261203-0054-bb30

## 1. Bối cảnh

Phiếu PH3 + WEB1 đã xử lý ở PR tsumind-org/tsumind#455 (sync v12.1.0, `AGENTS.md` B.1c, `/apps` theo ADR-0009). Đối chiếu lượt đầu
11 sản phẩm (kết quả ở phiếu PH3 mục 5 của repo tsumind).

## 2. Việc / đề xuất cụ thể

- [ ] `NN1_TRACKER.md`: cập nhật dòng `tsudev` (website chính) - PH3 ĐÓNG; Website đang chạy: tramon, cwico, swico, qulythuchi,
      files đã ở `*.tsumind.com`; lotus cả hai tên 200 (chưa 301); sound, disk, contact chưa có `*.tsumind.com`.
- [ ] Cân nhắc cổng ở `check-standards.sh` cho repo có website: tệp `og-image.png` có trong bản dựng (La bàn còn `/og.png` dù
      v12.0.0 đã đổi tên - đã gửi `20261203-XD1` cho app-la-ban).
- [ ] Cân nhắc thêm vào `AGENT_PROTOCOL.md` 7.2: sau khi sync bộ quy ước, chạy test của MỌI workspace trong cùng PR - chuẩn đổi
      nguyên văn (APP_INTEGRITY 2.3, PRODUCT_POLICY 7.5/7.6 sang TsuMIND) làm đỏ test so nguyên văn ở repo con.

## 3. Bằng chứng

- PR tsumind-org/tsumind#455 (nhánh `feat/ph3-web1-apps-adr0009`).
- `curl` 03/12/2026: `tramon|cwico|swico|qulythuchi.tsudev.com` 301 → `*.tsumind.com`; `compass.tsumind.com/og-image.png` 404.

## 4. Bài học rút ra

- Chính sách toàn hệ (ADR-0009) nên vào mã dưới dạng hằng + ngoại lệ, trường hiển thị suy ra; test đối chiếu ngoại lệ với bảng mục 4
  của chính ADR trong `.standards/` - chủ dự án ấn định ngày mới thì một dòng ở ADR + một dòng ngoại lệ, test giữ hai bên khớp.
- Đổi website sản phẩm sang tên miền mới: tên cũ PHẢI giữ ở trường ghép gói (`oldWebsites`) vì catalog kho APT/Scoop/Homebrew còn
  `homepage` cũ tới bản phát hành kế - bỏ là lệnh cài biến mất khỏi website chính, không gì báo lỗi.

## 5. Phương án và lý do (bắt buộc với phiếu XD)

Không áp dụng (phiếu KN).

## 6. Tiêu chí xong

- Phiên điều phối đọc, cập nhật tracker, quyết định hai đề xuất cổng/giao thức (làm hoặc KHÔNG LÀM kèm lý do).

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: ĐÓNG. `NN1_TRACKER.md` dòng `tsudev` cập nhật kết quả đối chiếu lượt đầu. Cổng `og-image.png`: KHÔNG LÀM ở `check-standards.sh` (chạy trước bản dựng, không biết thư mục dựng của từng repo) ⇒ phiên website chính kiểm `curl -I <web>/og-image.png` = 200 khi đối chiếu. Đề xuất "chạy test mọi workspace sau sync đổi nguyên văn": LÀM - `GIT_WORKFLOW.md` v2.2.0 mục 4.1 (bộ quy ước v12.3.0).
- **Ngày**: 03/12/2026 (PR v12.3.0, nhánh `ci1-su-co-actions-egress-library`)
- **Ghi chú cho phiên gửi**:
