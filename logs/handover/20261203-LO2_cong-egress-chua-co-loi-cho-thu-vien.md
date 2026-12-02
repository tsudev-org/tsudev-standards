# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - cổng `check-network-egress.sh` chưa có lối cho thư viện (không updater)

- **Mã phiếu**: 20261203-LO2 (`LO` lỗi ở repo khác) - **Từ**: tsulink (phiên `tsulink-10`) - **Đến**: tsumind-standards
- **Thời điểm**: 03/12/2026 - **Trạng thái**: ĐÓNG - **Ưu tiên**: thấp (đã có cách tạm)

## 1. Bối cảnh

`check-network-egress.sh` (v12.1.0, dòng 61) TRƯỢT khi `update_hosts` rỗng: "tối thiểu phải có máy chủ bản kê phiên bản (E1)".
Thư viện (`tsulink`, sau này các crate/gói dùng chung) không có updater, không bản kê, không website - `update_hosts` rỗng mới đúng.

## 2. Việc / đề xuất

- [ ] Thêm trường `"kind": "app" | "library"` (mặc định `app`); `library` ⇒ cho `update_hosts` rỗng, bỏ kiểm `store`.
- [ ] Ghi vào `templates/network-egress.README.md` + ADR-0008 mục 2.6.

## 3. Bằng chứng

- tsulink nhánh `chore/sync12-ut1-nb1r`: tạm khai `"update_hosts": ["github.com"]` (nơi phát hành thẻ git, app kéo lúc dựng;
  thư viện không tự gọi) để cổng đạt. Có lối `library` sẽ đổi lại thành `[]`.

## 4. Bài học rút ra

- Cổng viết cho app áp lên thư viện buộc khai sai (nới allowlist) để qua cổng - cổng nên biết loại repo (đã có `B.1 Loại` trong AGENTS).

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. trường `kind` | Rõ, khai đúng sự thật | Thêm trường khuôn `v: 1` (tuỳ chọn, tương thích) | tsulink |
| B. giữ nguyên, thư viện khai `github.com` | Không đổi cổng | Allowlist rộng hơn thực tế | - |

## 6. Tiêu chí xong

- Bản quy ước mới có `kind: library`; tsulink đồng bộ và đổi `update_hosts` về `[]`.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: ĐÓNG. `check-network-egress.sh` thêm `"kind": "app" | "library"` (mặc định `app`); `library` cho `update_hosts: []`, các kiểm khác giữ nguyên; 3 ca test mới (44 ca). Ghi ở `templates/network-egress.README.md` + ADR-0008 mục 2.6 điểm 5. Bộ quy ước v12.3.0 - tsulink đổi `update_hosts` về `[]` + `"kind": "library"` sau khi sync.
