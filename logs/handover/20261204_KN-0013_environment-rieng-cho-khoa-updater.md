# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Cho phép Environment riêng giữ khoá updater

- **Mã phiếu**: KN-0013
- **Từ**: tsutmylink (phiên `tsutmylink-44`) - **Đến**: tsumind-standards
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ
- **Ưu tiên / hạn**: thấp
- **AKB**: không

## 1. Bối cảnh

`APP_INTEGRITY.md` 2.7.1 ghi khoá updater ở Environment `production`. Ở tsutmylink, `production` giữ token Cloudflare của website và chỉ nhận
nhánh `main`, còn phát hành chạy theo thẻ `v*`. Dùng chung thì phải mở `production` cho thẻ, và job website đọc được khoá ký.

## 2. Việc / đề xuất cụ thể

- [x] Sửa 2.7.1: cho phép Environment riêng (vd. `release`: chỉ thẻ `v*`, có người duyệt) khi `production` đã giữ bí mật khác

## 3. Bằng chứng

tsutmylink `72f8bc3` (PR #22): job `ky-cap-nhat` trong `.github/workflows/release.yml`, `packaging/tools/mo_ta_goi.py`, ADR-0011 mục 5.
Environment `release` chưa tạo: `scripts/tao-khoa-updater.sh` tạo khi chủ dự án chạy. Luồng ký chưa chạy thật trên GitHub.

## 4. Bài học rút ra

- Đối chiếu khoá công khai suy ra từ secret với khoá ghim trong app TRƯỚC khi ký: sai khoá thì dừng phát hành, không ra bản không ai cập nhật
  được.

## 5. Phương án và lý do

Không áp dụng (không phải phiếu XD).

## 6. Tiêu chí xong

- Mục 2.7.1 nói rõ được hay không được dùng Environment riêng.

## 7. Kết quả (phiên nhận điền)

- 04/12/2026, `13.26.1`: được dùng Environment riêng (chỉ khoá updater, chỉ thẻ `v*`, chủ dự án duyệt). Thêm yêu cầu đối chiếu khoá công khai
  trước khi ký, theo bài học ở mục 4.
