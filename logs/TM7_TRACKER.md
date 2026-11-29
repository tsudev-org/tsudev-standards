# TM7_TRACKER.md - Theo dõi Phase TM7 (đổi tên TsuDEV → TsuMIND từng repo)

> Nguồn: phiếu [`20261130-TM7R`](handover/20261130-TM7R_chu-du-an-yeu-cau-doi-ten-tsudev-tsumind-toan-he.md), `docs/PLAN.md` Phase TM7.
> Mẫu phiếu: [`docs/templates/TM7_PHIEU_REPO.md`](../docs/templates/TM7_PHIEU_REPO.md). Phiếu nằm ở
> `logs/handover/20261130-TM7_doi-ten-tsudev-tsumind.md` **của từng repo** (chưa commit ở repo đó - phiên repo đó commit).
> Repo này chỉ cập nhật bảng khi đo lại, không sửa hộ. Đo: `NAMING_LEGACY=full .standards/scripts/check-naming.sh | tail -2`
> trong repo (sau khi repo đồng bộ `v10.4.0`). Cột "Đầu" = số dòng khớp `tsu ?dev` ngoài `.standards/` lúc phát phiếu.

Phát phiếu: 02:40 30/11/2026 (26 repo). Quyết định chủ dự án 30/11/2026: dự án riêng/khách hàng **không đổi**; TsuGameLabs
**đổi** phần TsuDEV trong mã/hiển thị (giữ thương hiệu TsuGameLabs, tên repo để TM8).

## Thứ tự gợi ý

1. `tsudev-ui-flutter` trước `qulythuchi`, `sound-db` (dùng `tsudev_ui`); `tsudev-game-kit` (công cụ `chuan-hoa-tsudev.py`) trước 5 game dùng nó.
2. Còn lại song song, mỗi repo một PR. Phần URL/`id.`/updater/gói/org chờ TM4-TM6, TM8-TM10 (mục 5 mỗi phiếu).

## Bảng theo dõi

| Repo | Nhóm | Đầu | Trạng thái | PR | Còn lại | Ngoại lệ chính |
| --- | --- | ---: | --- | --- | ---: | --- |
| `tsudev` | website gốc + `id.`/`console.` | 4425 | MỞ - đã phát phiếu | - | - | `com.tsudev.*`, `@tsudev/*` nếu đã phát hành, env production |
| `tsulink` | thư viện | 96 | MỞ - đã phát phiếu | - | - | `com.tsudev.tsulink` nếu đã dùng |
| `tsudev-ui-flutter` | thư viện giao diện Flutter dùng chung | 383 | MỞ - đã phát phiếu | - | - | bản `tsudev_ui` re-export |
| `tsucwico` | sản phẩm | 1070 | MỞ - đã phát phiếu | - | - | winget `tsudev.cwico`, updater |
| `tsuswico` | sản phẩm | 1443 | MỞ - đã phát phiếu | - | - | winget `tsudev.SWICO`, updater |
| `tsucontact` | sản phẩm | 527 | MỞ - đã phát phiếu | - | - | winget `tsudev.TsuContact`, Scoop |
| `tsutramon` | sản phẩm | 1189 | MỞ - đã phát phiếu | - | - | winget `tsudev.TrafficMonitor`, updater, upstream |
| `tsudisk` | sản phẩm | 842 | MỞ - đã phát phiếu | - | - | winget `tsudev.TsuDisk*` |
| `tsufiles` | sản phẩm | 1108 | MỞ - đã phát phiếu | - | - | `TSUDEV_FILES_UPDATE_KEY`, Velopack, upstream |
| `tsuscan` | sản phẩm | 132 | MỞ - đã phát phiếu | - | - | `com.tsudev.tsuscan` (hỏi chủ dự án) |
| `tsuguard` | sản phẩm | 84 | MỞ - đã phát phiếu | - | - | `TSUDEV_STANDARDS_REF` |
| `lotus-share` | sản phẩm | 806 | MỞ - đã phát phiếu | - | - | `com.tsudev.lotus*`, upstream |
| `sound-db` | sản phẩm | 937 | MỞ - đã phát phiếu | - | - | `com.tsudev.sounddb*` |
| `qulythuchi` | sản phẩm | 1172 | MỞ - đã phát phiếu | - | - | `com.tsudev.qulythuchi*` |
| `app-la-ban` | sản phẩm | 881 | MỞ - đã phát phiếu | - | - | `com.tsudev.laban*` |
| `linux-packages` | kho gói APT/RPM | 333 | MỞ - đã phát phiếu | - | - | `tsudev.gpg/list/repo`, tên gói |
| `scoop-bucket` | kho gói Scoop | 163 | MỞ - đã phát phiếu | - | - | tên manifest, URL tải |
| `homebrew-tap` | kho gói Homebrew | 108 | MỞ - đã phát phiếu | - | - | tên formula, launchd label |
| `tsudev-org-dotgithub` | hồ sơ tổ chức GitHub | 42 | MỞ - đã phát phiếu | - | - | tên org |
| `tsugamelabs/tsudev-game-kit` | trò chơi TsuGameLabs | 348 | MỞ - đã phát phiếu | - | - | `TSUDEV_STANDARDS_REF` |
| `tsugamelabs/tsudev-chu-chim-vo-canh` | trò chơi TsuGameLabs | 133 | MỞ - đã phát phiếu | - | - | `TSUDEV_STANDARDS_REF` |
| `tsugamelabs/tsudev-lat-manh-ghep` | trò chơi TsuGameLabs | 134 | MỞ - đã phát phiếu | - | - | `TSUDEV_STANDARDS_REF` |
| `tsugamelabs/tsudev-noi-hinh-giong-nhau` | trò chơi TsuGameLabs | 133 | MỞ - đã phát phiếu | - | - | `TSUDEV_STANDARDS_REF` |
| `tsugamelabs/tsudev-xin-chao-nui-cam` | trò chơi TsuGameLabs | 135 | MỞ - đã phát phiếu | - | - | `TSUDEV_STANDARDS_REF` |
| `tsugamelabs/tsudev-luyen-go-phim` | trò chơi TsuGameLabs | 241 | MỞ - đã phát phiếu | - | - | `com.tsudev.luyengophim` |
| `tsugamelabs/tsudev-nuicam3d` | trò chơi TsuGameLabs | 433 | MỞ - đã phát phiếu | - | - | `tsudev.cloudflareaccess.com` |

## Không phát phiếu

| Repo / thư mục | Lý do |
| --- | --- |
| `tsudev-standards` (repo này) | nguồn bộ quy ước: chuỗi cũ trong tài liệu sửa dần ở trung tâm; tên repo theo ADR TM8 (D-11), thư mục theo TM-L |
| `tsumind-infra` | 0 khớp, sinh ra với tên mới |
| `tsusync` | đã ngừng từ 25/11/2026, chỉ đọc (README) |
| `ubnd`, `ubnd-app`, `ubnd-app-tong`, `ubnd-ap-an-hoa`, `ubnd-ttpvhcc-qr`, `quansu-xanuicam`, `mieubathuong`, `b4djl1h-cmdb`, `wedding-sumy` | dự án riêng/khách hàng - chủ dự án 30/11/2026: **không đổi** |
| `ban-do-3d`, `tsugamelabs/tsudev-ban-do-3d`, `tsudev-lotus` | symlink tới `tsudev-nuicam3d` / `lotus-share` - phiếu nằm ở repo gốc |
