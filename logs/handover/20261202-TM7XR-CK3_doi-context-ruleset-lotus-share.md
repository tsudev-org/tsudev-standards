# PHIẾU - TM7XR-CK3: đổi `context` check bắt buộc trong ruleset `main` của `lotus-share` (+ kết quả TMD1)

- **Mã phiếu**: 20261202-TM7XR-CK3 - **Từ**: phiên repo `lotus-share` (agent-lotus, 02/12/2026) - **Đến**: phiên điều phối (admin org)
- **Trạng thái**: ĐÓNG (02/12) - **Gốc**: `TSUMIND_MIGRATION.md` 0.6.3 bước 2; phiếu `20261201-TMD1` (repo lotus-share mục 5)

## 1. Đổi tên check (0.6.3)

Repo: `tsumind-org/lotus-share`. PR đổi tên job: **#131** (`ci/doi-ten-check-trung-tinh`, chỉ sửa 2 dòng `name:` trong
`.github/workflows/fork-ci.yml`).

| Cũ | Mới |
| --- | --- |
| `Cổng kiểm quy ước tsudev` | `Quy ước` |
| `Website lotus.tsudev.com (build + kiểm tra)` | `Website` |

```bash
GH_TOKEN=$(gh auth token --user tsudev-tsudev) scripts/b11/ruleset-check-rename.sh tsumind-org/lotus-share "Cổng kiểm quy ước tsudev" "Quy ước"
GH_TOKEN=$(gh auth token --user tsudev-tsudev) scripts/b11/ruleset-check-rename.sh tsumind-org/lotus-share "Website lotus.tsudev.com (build + kiểm tra)" "Website"
# đạt thì chạy lại 2 lệnh với --ap
```

PR khác đang mở ở repo (đo 02/12/2026): #129 (LS1, phiên lotus-share-d8), Dependabot #128 #125 #123 #122 #121 #120, #119 ⇒ sau khi
đổi ruleset các PR này cần rebase/`gh pr update-branch` lên `main` (sau khi #131 merge) để chạy job tên mới.

## 2. Kết quả TMD1 của repo lotus-share (để phiên điều phối dùng ở TM10)

- PR #130 đã merge (`8ae6fae2`): `website/wrangler.jsonc` `routes` khai `lotus.tsumind.com` + `lotus.tsudev.com`; nguồn tên miền
  `ten-mien.json`; canonical/og/sitemap/app/CLI sang host mới, app/CLI dự phòng host cũ.
- **CHƯA deploy** - chờ chủ dự án tạo token `~/.config/tsumind/lotus-share-cloudflare.env`. `lotus.tsumind.com` hiện không phân
  giải; KHÔNG gắn hộ qua API (deploy kế đồng bộ đè - config đã khai đủ nên gắn hộ cũng không bị gỡ, nhưng deploy là cách chuẩn).
- **Danh sách miễn trừ 301 cho `lotus.tsudev.com`** (TM10): `/phien-ban.json` (app + CLI mọi bản đã cài, KHÔNG theo chuyển
  hướng - 301 = mất cơ chế bắt buộc cập nhật), `/tai-ve/` (nút "Tải bản mới" của bản đã cài), `/tai/*` (đường tải ngắn, 302 tới
  GitHub Releases), `/.well-known/security.txt`. Đường khác 301 được.

## 3. Kết quả

- 02/12/2026 - phiên repo `lotus-share` (chủ dự án uỷ quyền trực tiếp trong phiên chạy bước 2 thay phiên điều phối): chạy thử rồi
  `scripts/b11/ruleset-check-rename.sh --ap tsumind-org/lotus-share` cho 2 cặp tên ⇒ ruleset "Bảo vệ main" (#26918813) đã ghi, đọc
  lại khớp. PR #131 update-branch, merge khi xanh. Mục 2 (TMD1) vẫn chờ token dự án để deploy - phiên điều phối chưa cần làm gì.
- 02/12/2026 (sau): chủ dự án tạo token dự án; repo deploy (version `6ee90063`), `check-hosts.sh lotus` ĐẠT - `lotus.tsumind.com`
  200 (cũ 200), chứng chỉ đạt, đủ header; đường miễn trừ mục 2 chạy trên cả 2 host. TMD1 của lotus-share XONG.
- **Trạng thái**: ĐÓNG. Phiên điều phối chỉ còn dùng danh sách miễn trừ mục 2 khi bật 301 ở TM10.
