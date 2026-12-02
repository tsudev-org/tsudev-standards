# PHIẾU CN1 - Mở bản cũ phải thấy yêu cầu cập nhật (mọi phần mềm/tool/app đã phát hành)

- **Mã phiếu**: 20261127-CN1 - **Từ**: phiên `agent-tsufiles`, 27/11/2026 - **Gửi**: phiên điều phối TsuDEV /
  `tsudev-standards` - **Trạng thái**: ĐÓNG phần chuẩn (02/12/2026, v11.6.0) - kiểm tự động chờ PR cổng kiểm
- **Yêu cầu chủ dự án (27/11/2026, nguyên ý)**: bổ sung quy ước chung để agent mọi dự án tuân thủ: mọi phần mềm/tool/app
  đã phát hành phiên bản mới thì khi người dùng mở bản cũ trên thiết bị đã cài **hiển thị thông báo yêu cầu cập nhật
  phiên bản mới**, để công cụ/tính năng được cập nhật đầy đủ.

## 1. Đã có sẵn (đừng viết trùng)

`APP_INTEGRITY.md` (v7.0.0) I2 + mục 2: bản kê ký `tsudev.com/.well-known/tsudev/versions.json`, modal khoá không đóng
được (Cập nhật ngay + Xuất dữ liệu), API trả `426`, DoD mục 8. `PRODUCT_POLICY` 3.8 coi modal khoá là ngoại lệ của
"không làm phiền". Phiếu triển khai `20261125-INT1`. Yêu cầu mới **tái khẳng định** luật này; phần cần làm là lấp khoảng
trống dưới đây.

## 2. Khoảng trống đo được 27/11/2026

| # | Khoảng trống | Bằng chứng |
| :-: | --- | --- |
| K1 | Bản kê đã sống (HTTP 200, có `.sig`) nhưng chỉ có sản phẩm `tsudisk` (`github`, `scoop`) | `curl https://tsudev.com/.well-known/tsudev/versions.json` |
| K2 | Bảng theo dõi INT1 mục 3: đa số repo chưa có cổng phiên bản; không có gì chặn phát hành bản mới thiếu cổng | INT1 |
| K3 | Kênh `github` chỉ có MỘT `latest` cho mọi hệ điều hành. Nền tảng không có bản mới (TsuFiles tạm dừng macOS đến Q1/2027, bản cuối 2.4.1) sẽ bị **khoá mà không có gì để cập nhật** khi `latest` nâng cho Windows/Linux - đúng "lỗi nghiêm trọng nhất" của mục 2.1 | tsufiles `docs/adr/0005-tam-dung-phat-hanh-macos.md` |
| K4 | Bản đã phát hành TRƯỚC khi có cổng không thể tự hiện thông báo; quy ước chưa ghi cách xử lý | vd. TsuFiles 2.4.0-vn.1 |
| K5 | Sản phẩm đang có cơ chế riêng, nhẹ hơn chuẩn (TsuFiles: `files.tsudev.com/phien-ban.json`, chỉ khoá khi dưới `toiThieu`; mới hơn thì thẻ nhắc có "Để sau") - chưa rõ thời điểm bắt buộc chuyển | tsufiles `docs/vi/CAP-NHAT-BAT-BUOC.md` |

## 3. Đề xuất bổ sung quy ước

1. `APP_INTEGRITY` mục 8 + `PACKAGING`/`STORE_SUBMISSION`: **cổng phát hành MUST** - không phát hành bản mới (mọi kênh)
   khi bản đó chưa có cổng phiên bản + test "bản cũ thấy thông báo yêu cầu cập nhật". Thêm bước kiểm tự động trong
   `check-standards.sh` (ví dụ yêu cầu tệp khai `app-integrity.json`: mã sản phẩm, kênh, đường dẫn test).
2. Mục 7 (triển khai): hạn chót từng repo = **bản phát hành kế tiếp**; pipeline phát hành MUST thêm/nâng mục sản phẩm
   trong bản kê chỉ sau khi đo URL tải được (giữ mục 2.1).
3. Bản kê: `latest` theo **kênh + nền tảng** (ví dụ khoá kênh `github-windows`, `github-linux`, `github-macos`, hoặc
   trường `platforms`), tương thích ngược với app đã đọc `github`. Ghi rõ: nền tảng tạm dừng giữ `latest` cũ, không khoá.
4. Bản đã phát hành chưa có cổng: máy chủ trả `426` nếu app có gọi API; app không gọi API thì ghi hướng dẫn ở website,
   ghi chú phát hành và kênh gói (winget/Scoop/APT tự nâng). Không hứa điều không làm được.
5. Chuyển tiếp cho cơ chế riêng (K5): giữ đường cũ cho bản đã cài, bản kế tiếp đọc bản kê chung và hiện modal khi có
   bản mới trên kênh/nền tảng của mình.
6. `AGENTS.md`/`AGENT_PROTOCOL`: thêm một dòng ở checklist phát hành để mọi agent thấy: "Bản cũ mở lên có thấy yêu cầu
   cập nhật không?".

**Cần chủ dự án chốt khi sửa chuẩn:** giữ "khoá ngay" (I2 hiện hành) hay cho thời gian ân hạn. Đề xuất: giữ I2, chỉ
bổ sung điều kiện theo nền tảng (mục 3.3).

## 4. Việc của tsufiles (đã ghi ở STATE repo)

INT1 đợt 2: bản phát hành kế tiếp đọc bản kê chung + modal khoá theo nền tảng; trước đó chờ mục 3.3 để không khoá macOS.

## 5. Kết quả xử lý

- 27/11/2026 - agent-tsufiles: mở phiếu (chưa commit; phiên tsudev-standards tự commit).
- 02/12/2026 - tsudev-standards-26: commit phiếu (PR #173) + XỬ LÝ ở bộ quy ước **v11.6.0**: `APP_INTEGRITY.md` v1.2.0 - K3 mục 2.1.1
  (`platforms` + `paused`, `latest` cấp kênh = nhỏ nhất ⇒ bản cũ chỉ đọc `github.latest` không bị khoá oan), K4 mục 2.4, K5 mục 2.5, đề xuất
  1-2 mục 7 + 8.1 (cổng phát hành MUST + `app-integrity.json`), đề xuất 6: `GIT_WORKFLOW` 5.7 + `PACKAGING` 9. Câu hỏi "khoá ngay hay ân
  hạn": chủ dự án ủy quyền agent chọn (02/12) ⇒ GIỮ I2 khoá ngay, chỉ thêm điều kiện nền tảng (đúng đề xuất phiếu). Kiểm tự động trong
  `check-standards.sh` (LƯU Ý khi repo có workflow phát hành mà thiếu `app-integrity.json`): PR riêng cùng SY1, chờ chủ dự án duyệt.
  Việc của tsufiles (mục 4): INT1 đợt 2 không còn chờ - mục 2.1.1 đã có.
