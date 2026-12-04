# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Cấu hình XDG `~/.config/tsumind/<sp>` trùng thư mục `.env` của máy agent

- **Mã phiếu**: XD-0001
- **Từ**: tsuguard (phiên `tsuguard`, Phase DP-0003) - **Đến**: tsumind-standards
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, v13.24.0)
- **Ưu tiên / hạn**: vừa - trước khi sản phẩm Linux/WSL đầu tiên phát hành theo `INSTALL_LOCATIONS.md`
- **AKB**: không

## 1. Bối cảnh

`INSTALL_LOCATIONS.md` v1.0.0 mục 2 (dòng Linux) đặt cấu hình sản phẩm ở `$XDG_CONFIG_HOME/tsumind/<sp>` = mặc định
`~/.config/tsumind/<sp>`. Cùng thư mục cha `~/.config/tsumind/` là nơi `SECURITY_BASELINE.md` 12.6 / ADR-0003 đặt tệp `.env` thông tin
xác thực tầng 1 của máy agent (`~/.config/tsumind/<nen-tang>-<tai-khoan>-<nhom-quyen>.env`, 700/600). Tsu Guard vừa chuyển cấu hình WSL
sang `~/.config/tsumind/tsuguard` (Phase DP-0003) nên lộ ra chỗ chồng này. Hiện chưa gây lỗi (thư mục con riêng, quyền 700), nhưng là hai
mục đích khác nhau dùng chung một gốc.

## 2. Việc / đề xuất cụ thể

- [ ] Phiên điều phối chọn phương án ở mục 5, ghi vào `INSTALL_LOCATIONS.md` hoặc `SECURITY_BASELINE.md` 12.6.
- [ ] Nếu đổi chỗ `.env` máy agent: cập nhật hook `noleak`, `so-han.py`, CLAUDE.md toàn cục; Tsu Guard KHÔNG cần sửa.
- [ ] Nếu giữ nguyên: thêm một câu "các tệp `*.env` ở gốc `~/.config/tsumind/` là của máy agent, sản phẩm chỉ ghi trong thư mục con
      `<sp>/` của mình, không đọc/liệt kê/xuất thư mục cha" để sản phẩm khác không vô tình quét/sao lưu gốc đó.

## 3. Bằng chứng

- tsuguard `crates/tsuguard-agent/src/paths.rs` (`resolve(Kind::Config, false, ..)` ⇒ `~/.config/tsumind/tsuguard`).
- `ls ~/.config/tsumind` trên máy chủ dự án: đã có các tệp `*.env` tầng 1 + thư mục `bws/` (chỉ xem tên, không đọc nội dung).

## 4. Bài học rút ra

- Khi quy ước đường dẫn dùng tên thương hiệu làm thư mục gốc, kiểm xem gốc đó đã được quy ước khác dùng chưa (ở đây: thư mục bí mật máy
  agent) - chồng gốc làm công cụ sao lưu/xuất/quét của sản phẩm dễ chạm nhầm bí mật.
- Sản phẩm xuất dữ liệu (`.tsubak`, sao lưu) chỉ lấy đúng thư mục `<sp>`, không bao giờ thư mục cha `tsumind/`.

## 5. Phương án và lý do (bắt buộc với phiếu XD)

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Giữ cả hai, thêm câu ràng buộc như mục 2 | Không ai phải đổi; sản phẩm đã đúng chuẩn | Gốc chung vẫn trộn bí mật máy agent với cấu hình sản phẩm | tsuguard (đề xuất chính) |
| B. Chuyển `.env` máy agent sang `~/.config/tsumind-agent/` | Tách hẳn | Đổi hook, sổ hạn, CLAUDE.md, mọi script deploy | - |
| C. Đổi cấu hình sản phẩm sang `$XDG_CONFIG_HOME/tsumind-<sp>` | Tách hẳn | Lệch mẫu XDG `tsumind/<sp>` vừa ban hành, nhiều repo phải sửa | - |

## 6. Tiêu chí xong

- Bộ quy ước ghi rõ phương án được chọn; tsuguard nhận phiếu HD nếu phải đổi đường dẫn.

## 7. Kết quả


- **Chọn phương án A** (04/12/2026, bộ quy ước v13.24.0): không ai phải đổi đường dẫn, Tsu Guard đã đúng.
- `INSTALL_LOCATIONS.md` v1.1.0 mục 5: gốc `~/.config/tsumind/` là gốc chung - sản phẩm chỉ đọc/ghi/liệt kê/sao lưu/xuất đúng `<sp>/`,
  đường dẫn dựng qua một hàm duy nhất (mẫu tsuguard `paths.rs`), test từ chối đường dẫn ngoài `<sp>/` (`..`, liên kết tượng trưng).
- `SECURITY_BASELINE.md` v3.14.2 mục 12.2 dòng Vị trí: `*.env` máy agent nằm ngay ở gốc, không trong thư mục con sản phẩm.
- Không cần phiếu HD cho tsuguard. **Trạng thái**: ĐÃ XỬ LÝ.
