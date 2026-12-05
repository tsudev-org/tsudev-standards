# PHIẾU HD-0022 - LOCAL_SYNC.md: nhóm khoá lai hậu lượng tử + thay khoá thiết bị

- **Mã phiếu**: HD-0022 (`HD` hợp đồng dùng chung - chuẩn `LOCAL_SYNC.md`)
- **Từ**: tsulink (phiên Phase N2, phiếu `DP-0007`) - **Đến**: tsumind-standards
- **Thời điểm**: 08:10 05/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên / hạn**: vừa - chặn Phase N2b của tsulink (thay khoá thiết bị), không chặn phát hành
- **AKB**: `SES-20261205-0700-e1f8` (tsulink)

## 1. Bối cảnh

tsulink Phase N2 (phiếu `DP-0007` mục N2, "mật mã cho tương lai"):

1. **Đã làm, trong phạm vi chuẩn hiện hành**: TLS đổi nhà cung cấp `ring` → `aws-lc-rs`, trao đổi khoá lai hậu lượng tử
   `X25519MLKEM768` (lùi về `X25519` với bản cũ, không HRR). `LOCAL_SYNC.md` mục 2 chỉ ghi "TLS 1.3 (rustls)" nên không vi
   phạm, nhưng chuẩn nên ghi rõ để app/thư viện khác đọc chuẩn này không chọn nhóm khác. tsulink ADR-0009.
2. **Đề xuất, CHƯA làm mã**: thay khoá thiết bị (xoay, nâng thuật toán) không ghép đôi lại - hành vi giao thức mới ⇒ theo
   AGENTS.md tsulink B.5 phải sửa chuẩn TRƯỚC. Thiết kế: tsulink ADR-0010 (trạng thái Đề xuất).

## 2. Việc / đề xuất cụ thể

- [ ] `LOCAL_SYNC.md` mục 2, gạch "Vận chuyển": thêm "Trao đổi khoá: `X25519MLKEM768` ưu tiên, `X25519` dự phòng (tương thích bản
      cũ); ghim tường minh, không dựa vào mặc định của nhà cung cấp TLS. Chữ ký chứng thư giữ ECDSA P-256/Ed25519; ML-DSA
      chờ rustls/nền tảng ổn định."
- [ ] `LOCAL_SYNC.md` mục 2, gạch mới "Thay khoá thiết bị" (tóm tắt ADR-0010 tsulink):
  - Khoá cũ ký khoá mới: phần mở rộng X.509 không tới hạn `TsuLinkRotation` trong chứng thư mới, chuỗi tối đa 4 bước, mỗi bước
    = chứng thư cũ + `issued_at` + chữ ký khoá cũ trên `"tsulink-rotate/1" ‖ SHA-256(chứng thư cũ) ‖ SHA-256(SPKI khoá kế) ‖ issued_at`.
  - Bên kia kiểm chuỗi từ vân tay đang ghim, chuyển nguyên tử sang vân tay mới (giữ tên, quyền - không nâng quyền được, con
    trỏ); vân tay cũ vào danh sách đã thay (180 ngày, chỉ để từ chối); vân tay đã thay/đã gỡ không là gốc chuỗi.
  - Mất khoá (cài lại không sao lưu, máy mất) ⇒ ghép đôi lại; máy mất ⇒ gỡ trên các máy còn lại. Không có khôi phục không chứng minh.
  - App hiện thông báo khi một thiết bị đổi khoá; bản cũ không hiểu phần mở rộng ⇒ từ chối như vân tay lạ, ghép đôi lại.
- [ ] Mục 10 (kiểm thử) thêm: hai bản mới thật sự thương lượng `X25519MLKEM768`; thay khoá đúng chuỗi ⇒ nhận, chuỗi sai/từ vân
      tay đã gỡ ⇒ từ chối; tắt giữa lúc chuyển ⇒ không mất trạng thái.
- [ ] OID cho phần mở rộng: tsulink đề xuất UUID-OID `2.25.<uuid>` (không phải đăng ký, chi phí 0) - bộ quy ước chốt.

## 3. Bằng chứng

- tsulink nhánh `feat/n2-hau-luong-tu`: `crates/tsulink/src/tls.rs` (`kx_groups()`, test
  `hai_ban_moi_thuong_luong_nhom_lai_hau_luong_tu`, `noi_duoc_voi_ban_cu_chi_co_nhom_co_dien`), `docs/adr/0009-*.md` (số đo),
  `docs/adr/0010-thay-khoa-thiet-bi.md` (thiết kế).
- Số đo bắt tay (mật mã thuần, trong bộ nhớ): Windows 11 x64 ring X25519 571 µs → aws-lc lai 1 612 µs; Linux 430 → 557 µs.
  Gói thêm: Android arm64 +1,4 MiB, armv7 +0,8 MiB, x86_64 +2,2 MiB; Windows x64 +1,0 MiB.

## 4. Bài học rút ra

- **Ghim nhóm khoá TLS tường minh**: rustls 0.23.48 đổi thứ tự mặc định của nhà cung cấp `ring` thành
  `[SECP384R1, X25519, SECP256R1]` - một bản vá Dependabot lặng lẽ đổi nhóm khoá (bắt tay chậm ~5 lần trong số đo). Mọi repo
  dùng rustls nên đặt `provider.kx_groups` rõ ràng + test khoá danh sách.
- `aws-lc-rs` dựng chéo Android (NDK 28) không cần cmake/NASM riêng; Windows MSVC cần `prebuilt-nasm` (feature `aws_lc_rs` của
  rustls tự bật). Dựng chéo Windows từ WSL bằng `cargo xwin` cần `llvm-ar` trong `PATH` (lấy từ NDK
  `toolchains/llvm/prebuilt/linux-x86_64/bin`).
- Đổi nhà cung cấp TLS: kiểm danh tính PKCS#8 do nhà cung cấp cũ sinh vẫn nạp được (giữ vector), nếu không người dùng phải ghép lại.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Lời thay khoá trong phần mở rộng X.509 (chọn) | Không đổi khung/ALPN/QR; chạy ở cả hai vai; máy ngoại tuyến theo kịp | Ai giữ khoá cũ cũng thay được (vốn đã mạo danh được) | tsulink |
| Tin `rotate` trong phiên đồng bộ | Đơn giản về X.509 | Đổi `proto`; máy chủ TLS 1.3 gửi chứng thư trước khi biết máy khách ⇒ phải giữ hai danh tính | - |
| Thiết bị thứ ba bảo lãnh | Cứu được trường hợp mất khoá | Máy bị chiếm bảo lãnh được khoá giả | - |

## 6. Tiêu chí xong

- `LOCAL_SYNC.md` có hai gạch trên + mục kiểm thử, phát hành thẻ bộ quy ước; báo tsulink (SendMessage) để Phase N2b làm mã.
- Không đồng ý thiết kế: ghi lý do ở mục 7, tsulink sửa ADR-0010.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
- **Ghi chú cho phiên gửi**:
