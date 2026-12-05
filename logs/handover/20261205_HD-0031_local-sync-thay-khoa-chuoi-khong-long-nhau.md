# PHIẾU HD-0031 - LOCAL_SYNC.md "Thay khoá thiết bị": chuỗi lồng nhau tăng gấp đôi, vượt 8 KiB ở lần thay thứ 5

- **Mã phiếu**: HD-0031 (`HD` hợp đồng dùng chung - chuẩn `LOCAL_SYNC.md` v1.1.0)
- **Từ**: tsulink (phiên Phase N2b, ADR-0010) - **Đến**: tsumind-standards
- **Thời điểm**: 05/12/2026
- **Trạng thái**: ĐÓNG (05/12/2026, bộ quy ước `13.40.0`)
- **Ưu tiên / hạn**: cao - chặn GỘP Phase N2b của tsulink (mã làm song song trên nhánh `feat/n2b-thay-khoa`, chỉ gộp sau khi chuẩn nhận)
- **Liên quan**: phiếu `HD-0022` (đã đóng, `LOCAL_SYNC.md` v1.1.0), tsulink `docs/adr/0010-thay-khoa-thiet-bi.md`

## 1. Bối cảnh

`LOCAL_SYNC.md` v1.1.0 mục 2 "Thay khoá thiết bị": lời thay khoá `TsuLinkRotation` nằm trong phần mở rộng của **chứng thư mới
(chứng thư đầu cuối)**, mỗi bước chuỗi = **chứng thư DER cũ** + `issued_at` + chữ ký; phần mở rộng quá 8 KiB ⇒ từ chối.

Lỗi thiết kế (do tsulink đề xuất ở HD-0022, phát hiện khi viết mã): sau lần thay đầu, chứng thư máy kia đang ghim CHÍNH LÀ chứng
thư có phần mở rộng. Bước kế phải nhúng nguyên chứng thư đó (vân tay = SHA-256 cả DER, không cắt được) ⇒ chứng thư thứ n chứa
chứng thư n-1, n-2... mỗi cái lại chứa chuỗi của nó ⇒ kích thước **gấp đôi mỗi lần thay**, cắt còn 4 bước không chặn được:

| Lần thay | Chứng thư mới (byte, ước lượng) | Phần mở rộng |
| --- | --- | --- |
| 1 | ~800 | ~470 |
| 2 | ~1 700 | ~1 360 |
| 3 | ~3 500 | ~3 100 |
| 4 | ~7 000 | ~6 700 |
| 5 | ~13 700 | ~13 400 - **vượt 8 KiB, mọi máy từ chối** |

Cắt bớt bước cho vừa 8 KiB cũng không cứu được: chỉ một bước vẫn nhúng chứng thư trước (đã chứa chuỗi) ⇒ tăng tuyến tính mãi.
Nghĩa là xoay khoá định kỳ chết sau vài lần - trái mục tiêu của chính gạch đầu mục.

## 2. Đề xuất sửa (tsulink chọn, cần bộ quy ước chốt) - `LOCAL_SYNC.md` v1.2.0

- [x] **Chứng thư đầu cuối luôn "trơn"** (không mang `TsuLinkRotation`) ⇒ vân tay vẫn = SHA-256 chứng thư DER đầu cuối như nay,
      kích thước cố định.
- [x] **Lời thay khoá đi trong chứng thư THỨ HAI** của thông điệp Certificate TLS 1.3 ("chứng thư thay khoá"): chứng thư X.509 tự
      ký bằng khoá MỚI, cùng SubjectPublicKeyInfo với chứng thư đầu cuối, mang phần mở rộng không tới hạn `TsuLinkRotation`
      (giữ nguyên OID `2.25.104718960851444369875132782593149105057` và nội dung DER `v`, `alg`, `chain`).
- [x] Mỗi bước chuỗi nhúng **chứng thư đầu cuối cũ** (trơn) ⇒ kích thước chuỗi cố định, tối đa ~4 × 0,5 KB.
- [x] Bên kiểm: vân tay đầu cuối chưa ghim ⇒ chỉ xét đúng chứng thư thứ hai; SPKI của nó `MUST` trùng từng byte SPKI chứng thư
      đầu cuối (gắn lời thay khoá với khoá đã ký bắt tay); danh sách quá 2 chứng thư ⇒ từ chối; phần còn lại giữ nguyên v1.1.0
      (8 KiB trước phân tích, ≤ 4 bước, `issued_at` tăng dần, ≤ 1 ngày tương lai, khoá đích không phải vân tay đã thay/đã gỡ/thiết bị
      khác, không hạ thuật toán).
- [x] Lưu danh tính: app vẫn cất HAI khối như nay - "chứng thư" = chứng thư đầu cuối DER nối liền chứng thư thay khoá DER (nếu có)
      + khoá riêng PKCS#8. Không đổi API lưu của app.
- [x] Mục 10 thêm ca: thay khoá ≥ 5 lần liên tiếp (máy kia theo kịp từng lần) - kích thước không tăng; chứng thư thứ hai có SPKI
      khác chứng thư đầu cuối ⇒ từ chối; > 2 chứng thư ⇒ từ chối.

Tương thích: chưa bản nào phát hành phần thay khoá v1.1.0 (tsulink chưa gộp) ⇒ sửa chuẩn không phá ai. Bản ≤ 0.12 bỏ qua chứng
thư thứ hai, thấy vân tay lạ ⇒ từ chối - y như v1.1.0.

## 3. Phương án đã loại

| Phương án | Lý do loại |
| --- | --- |
| Giữ trong chứng thư đầu cuối, cắt bớt bước cho vừa 8 KiB | Vẫn tăng tuyến tính (mỗi chứng thư chứa chứng thư trước) - chết sau ~8 lần |
| Vân tay = SHA-256 chứng thư "chuẩn hoá" (bỏ phần mở rộng trước khi băm) | Đổi định nghĩa vân tay ở QR, so mã số, ghim; dựng lại DER để băm là chỗ dễ lệch giữa các bản cài |
| Lưu SPKI của từng thiết bị đã ghép đôi, bước chuỗi chỉ mang vân tay + SPKI | Kho của bản đã cài không có SPKI; thêm trạng thái phải giữ đồng bộ |

## 4. Bằng chứng

- tsulink nhánh `feat/n2b-thay-khoa` (đang làm): `crates/tsulink/src/rotation.rs`, ADR-0010 mục "Chi tiết hiện thực".
- Ước lượng trên dùng: chứng thư nền ~330 byte (P-256, CN `TsuLink`), mỗi bước thêm ~95 byte (`issued_at` + chữ ký ECDSA + khung DER).

## 5. Bài học rút ra

Định dạng "chứng thư mới nhúng chứng thư cũ" phải kiểm kích thước theo SỐ LẦN lặp, không chỉ một lần; chuẩn có trần kích thước
thì mô phỏng N lần trước khi chốt.

## 6. Kết quả (phiên nhận điền)

- **Đã làm**: chấp nhận đề xuất mục 2 nguyên vẹn ⇒ `LOCAL_SYNC.md` v1.2.0 (bộ quy ước `13.40.0`). Mô phỏng 10 lần thay (P-256, Python
  `cryptography`): v1.1.0 phần mở rộng 416 → 1 256 → 2 935 → 6 293 → 12 623 byte (vượt 8 KiB ở lần 5, khớp bảng mục 1); v1.2.0 chứng thư thay
  khoá 754 → 1 138 → 1 524 → 1 909 rồi đứng ~1,9 KB, chứng thư đầu cuối ~297 byte.
  Bộ quy ước siết thêm (tsulink `MUST` hiện thực + test):
  1. SPKI của chứng thư ở bước i+1 trùng từng byte khoá kế bước i đã ký; bước cuối ký đúng SPKI chứng thư đầu cuối.
  2. Chứng thư đầu cuối mang `TsuLinkRotation` ⇒ từ chối.
  3. Vân tay đầu cuối ĐÃ ghim ⇒ `MUST NOT` phân tích chứng thư thứ hai (chứng thư thứ hai hỏng vẫn nối được).
  4. Trần trước phân tích: quá 2 chứng thư, chứng thư thay khoá > 10 KiB, phần mở rộng > 8 KiB ⇒ từ chối.
  5. Kiểm tự ký của chứng thư thay khoá; vân tay của nó không bao giờ được ghim hay làm gốc chuỗi; bộ kiểm không dựng đường PKI.
  6. Thay khoá lần nữa ⇒ chuỗi mới = tối đa 3 bước cuối của chuỗi cũ + bước mới.
  Giữ `v = 1` (chưa phát hành bản nào), OID, nội dung DER, cách lưu hai khối.
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: Phase N2b được gộp sau khi bộ quy ước phát hành `v13.40.0`; đồng bộ `.standards/` lên `v13.40.0` cùng PR hoặc ngay
  sau. Vector `conformance/rotation-vector-1` phải theo định dạng v1.2.0 (tsulink chọn giữ tên hay đổi `-2`).
