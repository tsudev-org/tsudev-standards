# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Lớp bản sắc `tmylink` + bản ghi DNS `tmylink.tsumind.com`

- **Mã phiếu**: 20261203-HD8 (`HD` hợp đồng dùng chung: token bản sắc + hạ tầng DNS)
- **Từ**: `TsuTmyLINK/tsutmylink` (phiên `agent-tsutmylink`, Phase P10) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 19:50 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (phía bộ quy ước; 200 chờ tsutmylink deploy production)
- **Ưu tiên / hạn**: vừa - website đã dựng xong, chờ hai việc này để lên tên miền riêng và có màu riêng
- **AKB**: `tsutmylink#ISS-20261203-1939-ba70` (wrangler Pages ủy quyền sang Workers)

## 1. Bối cảnh

P10 dựng website `site/` (Astro tĩnh) trên nhánh `phase-p10/website`. Deploy tầng 0 lên **Cloudflare Pages** dự án `tsutmylink`
(đã tạo 03/12 bằng token tầng 1 `cloudflare-tsumind-pages`; `tsutmylink.pages.dev`). Còn thiếu hai việc ngoài quyền repo:

1. `tokens/products/tmylink.json` chưa có ⇒ website và app đang dùng token nền (xanh TsuMIND), trùng màu `tsumind`.
2. Bản ghi DNS `tmylink.tsumind.com` chưa có (token repo chỉ `Pages · Edit`; DNS là nhóm quyền hạ tầng của phiên điều phối).

## 2. Việc / đề xuất cụ thể

- [ ] Tạo lớp bản sắc `tmylink` (sản phẩm Tsu Tmy LINK, repo `TsuTmyLINK/tsutmylink`). Đề xuất (phiên điều phối quyết):
      `layout: tai-lieu` (chưa ai dùng), `motif: song-cheo` (chưa ai dùng), `shape: chuan`, `fontDisplay: Inter` (cùng phông app,
      chưa sản phẩm nào chọn), `fontMono: Chivo Mono`. Logo chưa có (dấu tạm "nút mạng" ở `site/public/brand/tmylink-mark.svg`,
      bộ nhận diện chính thức làm ở P8) ⇒ sắc độ do phiên điều phối chọn theo khoảng trống vòng màu (repo không tự đề xuất số
      vì các khoảng trống còn lại đều sát `danger` hoặc dưới 20°).
- [ ] DNS: thêm tên miền riêng `tmylink.tsumind.com` cho dự án Pages `tsutmylink` (CNAME → `tsutmylink.pages.dev` + Custom domain
      trong Pages). Sau khi trả 200, phiên repo sửa `legacy/` trỏ sang website mới và gửi phiếu WEB "ra mắt".

## 3. Bằng chứng

- `site/wrangler.jsonc`, `.github/workflows/website.yml` (job `deploy` kiểm `CLOUDFLARE_ACCOUNT_ID` khớp tài khoản ghim, chỉ báo
  cảnh báo khi tên miền riêng chưa 200, `pages.dev` phải 200).
- `getent hosts tmylink.tsumind.com` ⇒ không có bản ghi (19:45 03/12/2026).

## 4. Bài học rút ra

- wrangler 4.169 `pages project create` mặc định ủy quyền sang Workers và gọi `/workers/scripts/...` ⇒ token chỉ `Pages · Edit`
  bị từ chối (`No access to the specified resource`). Dùng `--force` MỘT lần cho lệnh tạo dự án; các lệnh `pages deploy` sau
  đó chạy thẳng trên Pages, không cần mở rộng quyền token. Nên ghi vào hướng dẫn token chung.
- Website cần lớp bản sắc NGAY từ lúc dựng: nên phát lớp bản sắc cùng lúc phát phiếu NN1 cho sản phẩm mới.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Pages + token chỉ Pages (đang làm) | Đúng nhóm quyền ADR-0003 đã cấp | Cần `--force` lần tạo đầu | tsutmylink |
| Workers Static Assets như tsufiles | Custom domain tự tạo DNS | Cần thêm quyền Workers cho token CI | - |

## 6. Tiêu chí xong

- `tokens/products/tmylink.json` có trong bản phát hành bộ quy ước; `https://tmylink.tsumind.com/` trả 200 từ dự án Pages `tsutmylink`.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: (1) Vòng sắc độ đậm đã kín 13 sản phẩm (quét toàn vòng: tối đa 18,3°) ⇒ ADR-0016 **vòng trầm**; `tokens/products/tmylink.json`
  = đồng thau trầm `hue` 87 / `chroma` 0.06 (`#B6A47B` Tối / `#786740` Sáng), `tai-lieu`, `chuan`, `song-cheo`, Inter, Chivo Mono - giữ đúng
  đề xuất bố cục/hoạ tiết/phông. Bộ quy ước `13.13.0` (PR #225). (2) DNS: CNAME `tmylink` → `tsutmylink.pages.dev` (proxied) + custom
  domain `tmylink.tsumind.com` trong Pages `tsutmylink` - trạng thái `active`.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: dự án Pages `tsutmylink` CHƯA có bản triển khai nào (canonical trống) ⇒ cả `tsutmylink.pages.dev` lẫn tên miền
  riêng đang 522 cho tới khi deploy production (nhánh `main`). Sau khi phát hành `v13.13.0`: sync bộ quy ước, đặt `data-product="tmylink"`,
  deploy, kiểm 200 rồi sửa `legacy/` + gửi phiếu WEB. Bài học `--force` khi `pages project create` đã ghi nhận - sẽ đưa vào hướng dẫn token.
