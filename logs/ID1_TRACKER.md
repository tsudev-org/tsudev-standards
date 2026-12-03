# ID1_TRACKER.md - Theo dõi phiếu con DP-0001 (sổ đăng ký định danh, ADR-0017)

> Phát 03/12/2026 (Phase ID1, bộ quy ước `13.15.0`). Phiếu con `logs/handover/20261203_DP-0001.<repo>_so-dang-ky-dinh-danh.md` ở **từng
> repo** (chưa commit ở repo đó - phiên repo commit). Cột đo 03/12/2026 bằng `tsu-phieu kiem` / `tsu-phieu don --kiem`: không repo nào
> TRƯỢT cổng 5k; "Cũ MỞ trùng" = số mã ngắn cũ còn MỞ trùng nhau (LƯU Ý); "Dọn được" = phiếu đóng > 30 ngày không còn được tham chiếu.

Không phát: `homebrew-tap`, `linux-packages`, `scoop-bucket`, `tsudev-org-dotgithub`, `tsumind-infra`, `tsusync` (ngừng), worktree
(`app-la-ban-mh1`, `tsuswico-pro3`, `ubnd-app-tong`).

| Repo | Thư mục máy | Phiếu | Cũ MỞ trùng | Dọn được | DP-0001 |
| --- | --- | --- | --- | --- | --- |
| `app-la-ban` | `app-la-ban` | 41 | 0 | 0 | MỞ |
| `b4djl1h-cmdb` | `b4djl1h-cmdb` | 14 | 0 | 0 | MỞ |
| `tsumind-nuicam3d` | `tsugamelabs/tsudev-nuicam3d` | 37 | 2 | 0 | MỞ |
| `lotus-share` | `lotus-share` | 63 | 1 | 0 | MỞ |
| `mieubathuong` | `mieubathuong` | 14 | 0 | 0 | MỞ |
| `quansu-xanuicam` | `quansu-xanuicam` | 14 | 0 | 0 | MỞ |
| `qulythuchi` | `qulythuchi` | 69 | 0 | 0 | MỞ |
| `sound-db` | `sound-db` | 57 | 0 | 0 | MỞ |
| `tsu2015` | `tsu2015` | 17 | 0 | 0 | MỞ |
| `tsucontact` | `tsucontact` | 54 | 0 | 2 | MỞ |
| `tsucwico` | `tsucwico` | 56 | 0 | 0 | MỞ |
| `tsumind-ui-flutter` | `tsudev-ui-flutter` | 32 | 0 | 0 | MỞ |
| `tsumind` | `tsudev` | 179 | 0 | 14 | HOÀN THÀNH 03/12 (sync 13.15.0, 5k ĐẠT 167 phiếu, dọn 13; commit `4842915` chưa đẩy) |
| `tsudisk` | `tsudisk` | 59 | 0 | 0 | MỞ |
| `tsufiles` | `tsufiles` | 90 | 0 | 0 | MỞ |
| `tsumind-chu-chim-vo-canh` | `tsugamelabs/tsudev-chu-chim-vo-canh` | 26 | 0 | 0 | MỞ |
| `tsumind-game-kit` | `tsugamelabs/tsudev-game-kit` | 36 | 0 | 0 | MỞ |
| `tsumind-lat-manh-ghep` | `tsugamelabs/tsudev-lat-manh-ghep` | 26 | 0 | 0 | MỞ |
| `tsumind-luyen-go-phim` | `tsugamelabs/tsudev-luyen-go-phim` | 26 | 0 | 0 | MỞ |
| `tsumind-noi-hinh-giong-nhau` | `tsugamelabs/tsudev-noi-hinh-giong-nhau` | 26 | 0 | 0 | MỞ |
| `tsumind-xin-chao-nui-cam` | `tsugamelabs/tsudev-xin-chao-nui-cam` | 26 | 0 | 0 | MỞ |
| `tsuguard` | `tsuguard` | 31 | 0 | 0 | ĐÃ XỬ LÝ 03/12 (sync 13.15.0, P-1 trùng ⇒ `P-1r`, 5k ĐẠT 31 phiếu, dọn 0; chờ gộp PR) |
| `tsulink` | `tsulink` | 25 | 0 | 0 | MỞ |
| `tsuscan` | `tsuscan` | 45 | 0 | 0 | MỞ |
| `tsuswico` | `tsuswico` | 71 | 0 | 2 | MỞ |
| `tsutmylink` | `tsutmylink` | 17 | 0 | 0 | XONG 04/12 (sync 13.23.1, PR tsutmylink#20) |
| `tsutramon` | `tsutramon` | 57 | 0 | 0 | MỞ |
| `ubnd-ap-an-hoa` | `ubnd-ap-an-hoa` | 13 | 0 | 0 | MỞ |
| `ubnd-app` | `ubnd-app` | 12 | 0 | 0 | MỞ |
| `ubnd-ttpvhcc-qr` | `ubnd-ttpvhcc-qr` | 13 | 0 | 0 | MỞ |
| `ubnd` | `ubnd` | 29 | 0 | 0 | MỞ |
| `sumy-wedding` | `wedding-sumy` | 15 | 0 | 0 | MỞ |

**Ghi nhận (tsumind, 03/12/2026)**: `sync-standards.sh` bản cũ của repo con không chép cổng `.py` (thiếu `tsu-phieu.py`) ⇒ phải nâng
script trước rồi chạy lại sync. Repo con đang ở bản cũ hơn 13.15.0: chạy sync **hai lần** (lần 1 nâng script, lần 2 chép đủ cổng).
