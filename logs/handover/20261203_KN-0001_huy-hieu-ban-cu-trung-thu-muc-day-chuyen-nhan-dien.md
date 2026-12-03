# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Đầu ra huy hiệu "bản cũ" đặt trong thư mục do dây chuyền nhận diện sở hữu ⇒ CI đỏ

- **Mã phiếu**: KN-0001
- **Từ**: tsuguard (phiên PK3) - **Đến**: tsumind-standards
- **Thời điểm**: 23:40 03/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên / hạn**: thấp - trước khi repo khác áp HD9 (`templates/update-badge/`)
- **AKB**: `LES-20261203-2308-bdbb` (tsuguard)

## 1. Bối cảnh

tsuguard áp `APP_INTEGRITY.md` 2.6 (PR tsumind-org/tsuguard#32). Ghép huy hiệu bằng `ghep-huy-hieu.mjs`, đặt đầu ra cạnh biểu tượng Tauri
`apps/tray/src-tauri/icons/update/`. Job CI "Bộ nhận diện" báo 24 tệp THỪA: dây chuyền `tools/brand` (khuôn chung nhận diện) sở hữu TOÀN
BỘ `src-tauri/icons/` và bắt mọi tệp không do nó sinh. Sửa: chuyển đầu ra sang `apps/tray/src-tauri/badges/` (commit 8b643b2), CI xanh.

## 2. Đề xuất

- [ ] `templates/update-badge/README.md` mục "Ghép vào biểu tượng app": thêm một dòng - KHÔNG đặt `--ra` trong thư mục do dây chuyền nhận
      diện sở hữu (`OWNED_DIRS` của `build-brand`, vd. `src-tauri/icons/`, `assets/brand/app/`); dùng thư mục riêng (vd. `src-tauri/badges/`).
- [ ] (tuỳ chọn) Cho `build-brand.mjs` sinh luôn bộ huy hiệu ghép (một nguồn, không trùng chủ sở hữu).
- [ ] Ghi chú cho app Tauri: `WebviewWindow::set_overlay_icon` không nhận chuỗi mô tả của `ITaskbarList3::SetOverlayIcon` ⇒ nhãn trợ
      năng overlay đặt ở tiêu đề cửa sổ (tsuguard ADR-0015 mục 5.5); cần ngoại lệ ghi rõ trong 2.6 nếu bộ quy ước bắt buộc chuỗi mô tả.

## 3. Bằng chứng

- PR tsumind-org/tsuguard#32, lần chạy CI 47146996516 (job "Bộ nhận diện" đỏ), sau sửa 9/9 xanh; gộp `c7b4e1e`.
- tsuguard `scripts/ghep-huy-hieu-khay.sh` (sharp 0.35.5 trong thư mục tạm, `--kiem` so từng byte).

## 4. Bài học rút ra

- Thư mục có "chủ sở hữu" là dây chuyền sinh tự động thì công cụ khác không được ghi vào - cổng `--check` sẽ báo thừa.
- Kiểm cục bộ đủ mọi cổng CI (kể cả `npm --prefix tools/brand run check`) trước khi đẩy.

## 5. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
