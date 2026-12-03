# PHIẾU ĐIỀU PHỐI - Cập nhật một chạm + vị trí cài đặt chuẩn (Phase CN2)

- **Mã phiếu**: DP-0003
- **Từ**: tsumind-standards (phiên điều phối, Phase CN2, hàng đợi Q7) - **Đến**: 23 repo sản phẩm (phiếu con `DP-0003.<repo>`)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên / hạn**: vừa - sync `13.22.0` trong 7 ngày (11/12/2026); khai `install_scope` + `silent_update` TRƯỚC bản phát hành kế tiếp
  (cổng 5e báo LƯU Ý khi thiếu)
- **AKB**: không

## 1. Bối cảnh

Phiếu `20261202-NB1` mục 3.2 (chủ dự án chốt D-NB2 "cập nhật một chạm, cài theo người dùng" + D-NB3 "vị trí cài đặt thống nhất"). Bộ
quy ước `13.22.0`:

- `APP_INTEGRITY.md` v2.2.0 **mục 2.7**: bấm "Cập nhật ngay" ⇒ tải (phần trăm, huỷ được) ⇒ kiểm SHA-256 + chữ ký + phiên bản tăng ⇒ cài
  ngầm ⇒ tự mở lại đúng màn hình, tất cả trong modal; `MUST NOT` mở trình duyệt/trình cài đặt/UAC. Bảng theo kênh (Tauri NSIS
  `currentUser` + updater `quiet`, Velopack, MSIX/Store, winget/Scoop gọi ngầm, Android `PackageInstaller`/Play `IMMEDIATE`, PWA). Test
  năm ca (a)-(e).
- **`docs/INSTALL_LOCATIONS.md` v1.0.0** (mới): cài theo người dùng; dữ liệu `%APPDATA%\TsuMIND\<Sp>`; bộ đệm/nhật ký
  `%LOCALAPPDATA%\TsuMIND\<Sp>\Cache|Logs`; lối tắt `Start Menu\Programs\TsuMIND\<Sp>.lnk`; cấm Documents/Desktop/OneDrive; Android
  `allowBackup=false`; đổi vị trí app đã phát hành ⇒ chép lần chạy đầu + test (mục 6).
- `app-integrity.json` (8.1) thêm `install_scope` (`"per-user"` máy tính / `"sandbox"` chỉ Android-iOS-Web) + `silent_update` (`true`
  hoặc `{"na": lý do}`); cổng 5e kiểm, test 17 ca.
- Kèm: `APP_INTEGRITY` 2.6 dòng Web/PWA chỉ áp khi có service worker (HD9R tsumind); `TESTING_QUALITY` v2.3.0 bẫy `ETXTBSY` (tsuguard).

## 2. Việc của từng repo (phiếu con)

1. Sync bộ quy ước `13.22.0` (`.standards/scripts/sync-standards.sh`); repo bản cũ hơn `13.15.0` chạy sync hai lần (ghi nhận ID1).
2. Đối chiếu sản phẩm với `INSTALL_LOCATIONS.md` mục 2-3: thư mục chương trình, dữ liệu, bộ đệm, lối tắt thật của bản đang phát hành;
   ghi bảng ba thư mục vào `docs/ARCHITECTURE.md`. Lệch ⇒ Phase sửa ở `docs/PLAN.md` (đổi chỗ dữ liệu ⇒ mục 6 + `TSUMIND_MIGRATION`
   0.5.1, PR riêng, test nâng cấp).
3. Đối chiếu luồng "Cập nhật ngay" với `APP_INTEGRITY` 2.7; thiếu ⇒ Phase + test năm ca.
4. `app-integrity.json`: thêm `install_scope` + `silent_update` (chưa có luồng một chạm ⇒ chưa được ghi `true`; để cổng 5e LƯU Ý tới
   khi xong). Repo chưa có tệp này ⇒ làm cùng phiếu CN1/HD9.
5. Điền mục "Kết quả" phiếu con, đổi trạng thái, nhắn một dòng cho phiên điều phối bộ quy ước.

## 3. Theo dõi

Bảng `logs/CN2_TRACKER.md` (hàng đợi Q4). Phiếu con nằm ở `logs/handover/` của từng repo, chưa commit ở repo đó - phiên repo commit.

## 4. Kết quả

- 04/12/2026: phát 23 phiếu con (trừ `tsugamelabs/tsudev-ban-do-3d` là liên kết tượng trưng tới `tsudev-nuicam3d`). Website chính
  `tsumind` không nhận (không service worker - HD9R).
