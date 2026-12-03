# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - KN: quyết định chủ dự án "huy hiệu chỉ khi 0 đồng" (từ HH1)

- **Mã phiếu**: 20261203-KN-tsuguard_huy-hieu-0-dong
- **Từ**: `tsumind-org/tsuguard` - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 03/12/2026 · **Trạng thái**: ĐÓNG · **Ưu tiên**: trung bình (áp toàn hệ)

## 1. Nội dung

Chủ dự án trả lời khi duyệt kế hoạch huy hiệu tsuguard (03/12/2026), nguyên văn ý: C10 và C11 chỉ làm khi KHÔNG tốn chi phí - mọi
quy trình đăng ký/gửi yêu cầu phê duyệt không dùng nền tảng tính phí; **mục tiêu của mọi dự án là 0 đồng**.

## 2. Đề nghị cho bộ quy ước

- `CERTIFICATION.md` mục 2: mọi mã "có phí" (C6 nhánh Certum, C10, C11, và bất kỳ mục nào thu lệ phí) ⇒ mặc định
  `không áp dụng: có phí`; chỉ lập khi có đường miễn phí hoàn toàn. Cân nhắc nâng thành quy tắc chung (PRODUCT_POLICY/ADR): không
  dùng dịch vụ/nền tảng tính phí trong mọi quy trình.
- Báo các repo đã nhận HH1 cập nhật dòng C10/C11.

## 3. Đã làm ở tsuguard

`docs/PLAN.md` Kế hoạch huy hiệu: C10/C11 `không áp dụng: có phí` (commit 3a0b754).

## 4. Bài học rút ra

Bảng danh mục có cột "Chi phí" nhưng chưa có luật chọn theo chi phí ⇒ mỗi repo phải hỏi lại chủ dự án; nên có luật mặc định.

## 5. Kết quả (phiên nhận điền)

- 03/12/2026 (phiên `tsudev-standards`): đưa vào PR #204 (13.2.0): `CERTIFICATION.md` mục 1 điểm 5 + bảng C6/C10/C11, ADR-0012 mục 2.5,
  CHANGELOG. Quy tắc chung toàn hệ (PRODUCT_POLICY/ADR riêng) chưa làm - để phiên điều phối cân nhắc. Trạng thái: ĐÓNG phần CERTIFICATION.
