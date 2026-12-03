# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Huy hiệu chấm than vàng/đỏ trên biểu tượng app bản cũ (toàn hệ TsuMIND)

- **Mã phiếu**: 20261203-HD9 (`HD` - quy tắc mới áp mọi repo, kèm bộ biểu tượng dùng chung)
- **Từ**: tsuguard (phiên `tsuguard`, chủ dự án yêu cầu trực tiếp 03/12/2026) - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 20:47 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (mã xong 03/12/2026, chờ phát hành `v13.14.0`)
- **Ưu tiên / hạn**: vừa - trước bản phát hành kế tiếp của mỗi app có cổng phiên bản (`APP_INTEGRITY.md` 2.2)
- **AKB**: không

## 1. Bối cảnh

Tsu Guard đang làm mục P7 "khay kiểm bản kê khi mở + 6 giờ/lần" (`APP_INTEGRITY.md` 2.2, ADR-0013 tsuguard). Khi hỏi "khay chạy
nền, cửa sổ đóng, phát hiện có bản mới thì làm gì", chủ dự án chọn **chỉ báo ở khay** (không tự bật cửa sổ; modal khoá hiện khi người
dùng mở) và yêu cầu nâng thành **quy tắc bắt buộc toàn hệ**. Ý chủ dự án (giữ nguyên nội dung):

- Phần mềm/tool/app **chưa cập nhật lên phiên bản mới đã phát hành** ⇒ có **biểu tượng cảnh báo nhỏ hình dấu chấm than màu vàng ở góc
  dưới bên phải** biểu tượng/logo của app bản cũ. Mục đích: người dùng dễ phân biệt đây là cảnh báo cơ bản "yêu cầu cập nhật lên phiên bản
  mới để có thể tiếp tục sử dụng".
- Thiết bị đã cài app **qua nhiều phiên bản mà chưa cập nhật** lên bản mới nhất ⇒ dấu chấm than **màu đỏ**, để người dùng chú ý và dễ thấy.
- **Bắt buộc** mọi lập trình viên/agent áp dụng đồng bộ, thống nhất trên toàn hệ sinh thái TsuMIND trong suốt quá trình xây dựng/phát triển.
- Tạo **một bộ biểu tượng dùng chung** chuyên nghiệp, đẹp mắt, mọi lập trình viên/agent biết và dùng thống nhất; tiêu chí: **dạng bóng kính
  3D, màu gradient đẹp mắt/hiện đại**.

## 2. Việc / đề xuất cụ thể

- [ ] Bổ sung `APP_INTEGRITY.md` (mục 2.2 hoặc mục mới "Huy hiệu bản cũ") thành `MUST`:
  - **Vàng** = bản kê có chữ ký cho biết có bản mới hơn trên kênh của người dùng, đang chậm **1** bản phát hành.
  - **Đỏ** = chậm **≥ 2** bản phát hành (đề xuất định nghĩa đếm được từ bản kê: số mục `releases`/`history` có `version` > bản đang chạy,
    hoặc nếu bản kê chỉ có `latest` thì so `latest` với bản đang chạy theo số hiệu - phiên điều phối chốt cách đếm, cần trường bản kê
    nếu chưa có ⇒ HD cho repo bản kê `tsumind-org/tsumind`).
  - Vị trí: góc dưới phải, ~38-45% cạnh biểu tượng, có viền tách nền để đọc được trên khay sáng/tối, thanh tác vụ, launcher Android.
  - Áp mọi nơi app tự vẽ được biểu tượng: biểu tượng khay/thanh tác vụ (Windows overlay icon), biểu tượng trong app (header/giới thiệu),
    thông báo; Android: biểu tượng thông báo + trong app (launcher không đổi được động ⇒ ghi rõ ngoại lệ). Web/PWA: favicon + badge.
  - Huy hiệu là **chỉ báo**, không thay modal khoá: modal vẫn theo 2.2 (mở app ⇒ modal). Không mạng thêm: chỉ dựa trên bản kê đã đệm.
  - Nhãn trợ năng bắt buộc (tooltip/`aria-label`): vàng "Có phiên bản mới - cần cập nhật", đỏ "Đã cũ nhiều phiên bản - cần cập nhật ngay"
    (+ bản en), không chỉ dựa vào màu (`ACCESSIBILITY.md`: hình dạng dấu chấm than giữ nguyên, khác màu + nhãn).
- [ ] Bộ biểu tượng dùng chung (bóng kính 3D, gradient): `badge-update-warning` (vàng → hổ phách) + `badge-update-critical` (đỏ san hô →
  đỏ thẫm), mỗi loại SVG gốc + PNG 16/20/24/32/48/64/128/256 + `.ico` đa cỡ; bản tương phản cao (phẳng, viền đậm) cho chế độ High Contrast.
  Cỡ nhỏ (16-24 px) đơn giản hoá hiệu ứng kính để dấu chấm than vẫn đọc được. Đặt ở bộ quy ước (vd. `assets/badges/`) + MANIFEST sync,
  kèm hướng dẫn ghép (`scripts/` ghép huy hiệu vào biểu tượng app, tái lập được, không công cụ trả phí - mục tiêu 0 đồng).
- [ ] Cổng kiểm (gợi ý): app có `app-integrity.json` `update_gate` ⇒ phải khai đường dẫn biểu tượng huy hiệu + test hiện huy hiệu vàng/đỏ.
- [ ] Phiếu con cho mọi repo app có cổng phiên bản.

## 3. Bằng chứng

- Câu trả lời của chủ dự án trong phiên tsuguard 03/12/2026 (câu hỏi "Khay đang chạy nền ... phát hiện có bản mới. Khay làm gì?" ⇒ chọn
  "Chỉ báo ở khay" + yêu cầu phiếu này).
- tsuguard: ADR-0013 mục 2.4 (bản cũ khoá giao diện, lớp bảo vệ vẫn chạy); mục P7 "Khay: kiểm bản kê..." trong `docs/PLAN.md`.
- Hiện `APP_INTEGRITY.md` chỉ quy định modal khoá, chưa có chỉ báo khi app chạy nền/đang đóng cửa sổ (khay, dịch vụ nền).

## 4. Bài học rút ra

- App chạy nền (khay, dịch vụ) không nên tự bật cửa sổ chiếm màn hình chỉ để báo cập nhật; chỉ báo trên biểu tượng + modal khi người dùng
  mở là cân bằng giữa "khoá ngay" (I2) và không làm phiền.
- Một ký hiệu thống nhất toàn hệ giúp người dùng học một lần, dùng mọi app; tách vàng/đỏ theo mức chậm giúp ưu tiên.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Huy hiệu vàng/đỏ chung toàn hệ (phiếu này) | Thống nhất, dễ nhận ra, không làm phiền | Phải dựng bộ biểu tượng + định nghĩa "nhiều phiên bản" | chủ dự án |
| Mỗi app tự vẽ chỉ báo | Nhanh | Không đồng bộ, người dùng khó nhận ra | - |

## 6. Tiêu chí xong

- `APP_INTEGRITY.md` có quy tắc `MUST` + cách đếm vàng/đỏ; bộ biểu tượng trong bộ quy ước; bản phát hành bộ quy ước; phiếu con mọi repo app.
- tsuguard dùng bộ biểu tượng chung khi có (trong lúc chờ: tự dựng huy hiệu cùng tiêu chí, thay bằng bản chung khi sync).

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: bộ quy ước `13.14.0` (nhánh `hd9-huy-hieu-ban-cu`): `APP_INTEGRITY.md` v2.1.0 mục 2.6 `MUST` + 8/8.1 `update_gate.badge`;
  bộ biểu tượng `templates/update-badge/` (SVG bóng kính 3D gradient, bản `-small` cho huy hiệu <= 24 px, `-hc` tương phản cao; PNG
  16/20/24/32/48/64/128/256; ICO nhúng PNG dùng làm overlay thanh tác vụ) sinh từ `scripts/build-update-badge.mjs` (`--check` trong CI);
  công cụ `ghep-huy-hieu.mjs` (chỉ cần `sharp`, tái lập được); cổng 5e LƯU Ý khi thiếu `update_gate.badge`. Phiếu con `20261203-HD9R`
  ở 23 repo sản phẩm, `20261203-HD9B` ở website chính (trường `recent`).
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**:
  - **Cách đếm đã chốt**: `k` = số phần tử của `recent` (trường mới của bản kê, theo kênh/nền tảng, chỉ gồm bản đã tải được thật) lớn hơn
    bản đang chạy; `k` = 1 vàng, `k` >= 2 đỏ. Bản kê chưa có `recent` ⇒ vàng (không đoán bằng hiệu số phiên bản - `YY.M.DDNN` là ngày).
    Đã loại phương án "đỏ theo số ngày chậm" vì không đúng ý "qua nhiều phiên bản".
  - Cỡ huy hiệu 0.38-0.45 cạnh biểu tượng (mặc định 0.42); biểu tượng 16-24 px dùng 0.5 - ở 16 px huy hiệu còn 8 px, đọc như chấm màu, nên
    nhãn trợ năng/tooltip là bắt buộc. Nhãn en đã chốt: `Update available - please update` / `Several versions behind - update now`.
  - Khay Windows: đổi biểu tượng khay sang bản đã ghép + `SetOverlayIcon` với `ico/badge-update-<mức>.ico`. Huy hiệu tự dựng tạm của
    tsuguard thay bằng bộ chung khi sync `13.14.0` (phiếu `HD9R` của tsuguard).
