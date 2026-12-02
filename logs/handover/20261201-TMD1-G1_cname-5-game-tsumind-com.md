# PHIẾU BÀN GIAO 20261201-TMD1-G1 - Thêm 5 bản ghi CNAME `*.tsumind.com` cho 5 game Pages

- **Từ:** phiên `tsudev-game-kit-82` (repo `tsugamelabs/tsudev-game-kit`, 01/12/2026, chủ dự án duyệt gắn hộ 5 game)
- **Tới:** phiên điều phối `tsudev-standards` (IaC `tsumind-infra/iac/zone-tsumind`)
- **Trạng thái:** MỞ
- **Liên quan:** phiếu chủ `20261201-TMD1_hoan-thien-ten-mien-tsumind-com-va-subdomain-toan-he.md` mục 2b + 3 (dòng 5 game Pages);
  phiếu TMD1 của 5 repo game; `tsugamelabs/tsudev-game-kit` `docs/PLAN.md` Phase TM7b.

## 1. Đã làm (01/12/2026)

Đã gắn custom domain vào CÙNG dự án Pages (giữ `*.tsudev.com` active, không gỡ gì) qua API `pages/projects/<tên>/domains`:

| Host mới | Dự án Pages | Trạng thái Pages lúc gắn |
| --- | --- | --- |
| `xin-chao-nui-cam.tsumind.com` | `tsudev-xin-chao-nui-cam` | initializing |
| `chu-chim-vo-canh.tsumind.com` | `tsudev-chu-chim-vo-canh` | initializing |
| `lat-manh-ghep.tsumind.com` | `tsudev-lat-manh-ghep` | initializing |
| `noi-hinh-giong-nhau.tsumind.com` | `tsudev-noi-hinh-giong-nhau` | initializing |
| `luyen-go-phim.tsumind.com` | `tsudev-luyen-go-phim` | initializing |

API Pages KHÔNG tự tạo bản ghi DNS: zone `tsumind.com` chưa có bản ghi nào cho 5 host (đã kiểm `dns_records` + DoH).
Phiếu chủ mục 3 cấm repo sửa DNS zone `tsumind.com` ⇒ chuyển phần DNS sang phiên điều phối.

## 2. Việc cần làm (phiên điều phối)

- [ ] Thêm qua IaC `iac/zone-tsumind` 5 bản ghi, giống hệt mẫu host cũ trên `tsudev.com` (CNAME proxied):
      `CNAME <id>.tsumind.com → tsudev-<id>.pages.dev`, `proxied: true`, với `<id>` ∈ 5 host ở bảng trên.
- [ ] (P1-T14) `TXT <id>.tsumind.com "v=spf1 -all"` nếu đúng lộ trình.
- [ ] Nhắn phiên `tsudev-game-kit-*` khi áp xong (hoặc ghi mục 3); game-kit sẽ đo `curl -sI` = 200, rồi bật B9 (canonical/og) cho 5 game.

## 3. Kết quả xử lý (phiên điều phối điền)

-
