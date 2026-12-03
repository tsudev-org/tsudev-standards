# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Chủ dự án chốt chương trình huy hiệu theo nguyên tắc chi phí 0 (C4, C9, C10, C11)

- **Mã phiếu**: 20261203-HD4 (`HD` - đổi quy ước dùng chung `CERTIFICATION.md`, ADR-0012)
- **Từ**: `tsumind-org/tsufiles` (phiên `tsufiles-c8`) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026, bộ quy ước `13.5.0`)
- **Ưu tiên / hạn**: vừa - gộp vào bản phát hành bộ quy ước có `CERTIFICATION.md` (13.2.0 hoặc bản vá kế)
- **AKB**: `tsufiles` LES-20261203-1231-c1c7 (hồ sơ BP lệch `homepage_url`)

## 1. Bối cảnh

Khi làm phiếu HH1 ở tsufiles (PR tsumind-org/tsufiles#204, đã gộp), agent hỏi chủ dự án các mục 👤 trong "Kế hoạch huy hiệu".
Chủ dự án trả lời 03/12/2026 (nguyên ý):

> Mục tiêu của mọi dự án là xây dựng và phát triển với chi phí 0 đồng. C4 Microsoft Store: đưa sản phẩm lên Store nhưng chỉ khi không
> tốn phí. C9 Search Console / Bing: xác nhận tên miền `tsumind.com` cho cả hệ (ưu tiên việc hiển thị sản phẩm khi người dùng tìm
> kiếm). C10/C11 nhãn hiệu và quyền tác giả: không cần thiết vì mục tiêu hệ sinh thái là xây dựng/phát triển 0 đồng. Bổ sung vào bộ
> quy ước để mọi lập trình viên/agent tuân thủ.

Quyết định này áp cho MỌI repo, không riêng tsufiles ⇒ cần vào bộ quy ước.

## 2. Việc / đề xuất cụ thể

- [ ] 1. `CERTIFICATION.md` mục 1.5 "Chi phí 0": đổi từ "có phí ⇒ chủ dự án duyệt" thành **chi phí 0 là mục tiêu tuyệt đối của hệ**
      (chủ dự án 03/12/2026): chương trình có phí ⇒ `không áp dụng: có phí (nguyên tắc chi phí 0)`, không đề xuất lại trừ khi chủ dự án
      tự mở. Ghi bổ sung vào ADR-0012 (hoặc ADR mới) kèm ngày quyết định.
- [ ] 2. Bảng mục 2:
  - **C4 Microsoft Store**: chỉ đăng ký bằng hình thức miễn phí (tài khoản nhà phát triển cá nhân - đối chiếu chính sách phí của
    Partner Center ngay lúc đăng ký, ghi ngày đối chiếu vào hồ sơ); phải trả phí ⇒ `không áp dụng`. Ghi rõ: một tài khoản Partner
    Center cho cả hệ (👤 tạo), mỗi app một hồ sơ `docs/certification/microsoft-store.md`.
  - **C9 Search Console + Bing Webmaster**: xác minh **một lần ở mức tên miền `tsumind.com`** (DNS TXT, Domain property) do phiên
    điều phối/website chính làm, phủ mọi `<sp>.tsumind.com`; repo sản phẩm không tự xác minh riêng. Mục đích ưu tiên: **sản phẩm hiện
    ra khi người dùng tìm kiếm** - mỗi website sản phẩm MUST có `sitemap.xml` + `robots.txt` trỏ sitemap, tiêu đề/mô tả/`og:*` đúng tên
    sản phẩm, dữ liệu có cấu trúc `SoftwareApplication` (JSON-LD); phiên điều phối nộp sitemap từng sản phẩm và theo dõi lỗi lập chỉ mục.
  - **C10 nhãn hiệu, C11 quyền tác giả**: chuyển sang `không áp dụng: có phí (nguyên tắc chi phí 0, chủ dự án 03/12/2026)`. Vẫn dùng
    ™ theo `BRAND_GUIDELINES.md` mục 9 (không tốn phí); bảo vệ bản quyền bằng giấy phép + thông báo bản quyền trong repo.
  - **C6 ký mã**: bỏ nhánh "Certum OSS (có phí)"; chỉ SignPath Foundation (miễn phí) khi đủ điều kiện.
- [ ] 3. Mẫu mục 3 + "Danh mục theo loại sản phẩm": cập nhật dòng ví dụ cho khớp; thêm cổng/nhắc trong `check-standards.sh` (nếu hợp lý)
      bắt dòng C10/C11 khác `không áp dụng`.
- [ ] 4. Phiếu con tới mọi repo đã nhận HH1: cập nhật "Kế hoạch huy hiệu" theo quyết định này (tsufiles đã làm - xem mục 3).

## 3. Bằng chứng

- tsufiles `docs/PLAN.md` mục "Kế hoạch huy hiệu" (cập nhật theo quyết định này, PR kế sau #204).
- Website tsufiles đã có `website/src/pages/sitemap.xml.ts` + `website/public/robots.txt` - mẫu cho yêu cầu C9.

## 4. Bài học rút ra

- Danh mục huy hiệu nên lọc theo nguyên tắc nền của hệ (chi phí 0, thứ tự nền tảng) NGAY trong bộ quy ước, để agent không phải hỏi lại
  chủ dự án cùng một câu ở từng repo.
- Xác minh công cụ tìm kiếm ở mức tên miền gốc rẻ hơn nhiều so với từng tên miền con, và tránh mỗi repo tự thêm bản ghi DNS.

## 6. Tiêu chí xong

`CERTIFICATION.md` (+ ADR) phản ánh mục 2; bản phát hành bộ quy ước có ghi chú; phiếu con đã gửi; mục 7 điền.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: mục 2.1-2.4 đủ. `CERTIFICATION.md` v1.1.0 (mục 1 điểm 5 "không hỏi lại", mục 2.1 C4, mục 2.2 C9, bảng + mẫu mục 3);
  ADR-0012 mục 2.8; `DISTRIBUTION_TRUST.md` v1.5.0, `STORE_SUBMISSION.md` v1.3.2, `PRODUCT_POLICY.md` v5.2.1; cổng `check-standards.sh` 5i
  (LƯU Ý khi thiếu Kế hoạch huy hiệu hoặc C10/C11 khác `không áp dụng`); 39 phiếu con `20261203-HD4R-<repo>` (website chính thêm việc xác
  minh Domain `tsumind.com` + nộp sitemap). Nhánh `hd4-xd4-chi-phi-0-nhan-dien`, PR chờ chủ dự án (chạm `scripts/check-*`).
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: tsufiles đã làm mục 2.4 ⇒ phiếu `HD4R-tsufiles` chỉ còn kiểm website đạt mục 2.2 điểm 2 (JSON-LD
  `SoftwareApplication`, `canonical`) rồi đóng.
