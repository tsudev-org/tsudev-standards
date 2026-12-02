# PHIẾU YÊU CẦU 20261201-TMD1-G2 - Tắt Cloudflare Web Analytics (RUM) tự chèn ở zone `tsumind.com`

- **Từ:** phiên `tsudev-game-kit-82` (repo `tsugamelabs/tsudev-game-kit`), 01/12/2026
- **Tới:** phiên điều phối giữ zone `tsumind.com` (phiếu chủ `20261201-TMD1`)
- **Trạng thái:** MỞ
- **Liên quan:** `20261201-TMD1-G1` (CNAME 5 game, đã xong); game-kit phiếu `20261201-TM7H` mục 6

## 1. Hiện trạng (đo 01/12/2026)

- Zone `tsumind.com` đang BẬT Web Analytics / RUM tự chèn: khi request có header giống trình duyệt (`Accept: text/html`,
  `Accept-Encoding: gzip, br`), HTML trả về có `<script>` inline + `static.cloudflareinsights.com/beacon.min.js`.
  - `tsumind.com` (apex): có chèn. `luyen-go-phim.tsumind.com` (và 4 host game khác): có chèn.
  - Cùng mã ở `luyen-go-phim.tsudev.com`: KHÔNG chèn ⇒ do cấu hình zone mới, không phải do repo.
- Tái hiện (không cần token):
  `curl -s --compressed -A '<UA Chrome>' -H 'Accept: text/html' -H 'Accept-Encoding: gzip, br' https://<host>/ | grep -c cloudflareinsights`
- Hệ quả: CSP `script-src 'self'` của game chặn ⇒ Chromium báo 2 vi phạm CSP + 1 `requestfailed` beacon mỗi game. Game vẫn chạy,
  không gửi dữ liệu ra ngoài, nhưng trái cam kết README game-kit ("không Web Analytics / script bên thứ ba") và làm cổng kiểm
  Chromium "0 lỗi CSP" của game đỏ trên production.

## 2. Yêu cầu

- [ ] Tắt RUM automatic setup (Web Analytics) cho zone `tsumind.com`, hoặc ít nhất loại trừ 5 host game:
      `xin-chao-nui-cam`, `chu-chim-vo-canh`, `lat-manh-ghep`, `noi-hinh-giong-nhau`, `luyen-go-phim` (+ `nuicam3d`) `.tsumind.com`.
      Apex `tsumind.com` cũng bị chèn - quyết theo chính sách của repo `tsumind` (site chính).
- [ ] Nếu quản zone bằng IaC: ghi cấu hình tắt vào IaC để không bật lại.
- [ ] Đo lại bằng lệnh tái hiện ở mục 1 (kỳ vọng `0`), điền mục 3, nhắn phiên `tsudev-game-kit-82` (hoặc phiên game-kit kế tiếp).

Đây là thay đổi làm GIẢM script bên thứ ba (không làm yếu bảo mật). Game-kit / repo game KHÔNG tự đổi cấu hình zone.

## 3. Kết quả (phiên điều phối điền)

-

- **01/12/2026 (phiên điều phối)** - XONG phần beacon. Nguồn: zone `tsumind.com` có Bot Fight Mode kèm JS Detections (bật 30/11; gói Free
  bắt buộc `enable_js`). Không phải site Web Analytics bật tay: setting `rum`=`off`, tài khoản không có site RUM cho `tsumind.com`.
  Chủ dự án chọn: thêm Config Rule `tsumind_cfg_disable_rum` (cả zone, tsumind-infra#11 đã merge) và GIỮ Bot Fight Mode.
  Đo 11 host × 3 lần: hết `cloudflareinsights`. CÒN 1 `<script>` inline JSD (`/cdn-cgi/challenge-platform/.../jsd/main.js`): CSP game chặn,
  vô hại (1 vi phạm CSP còn lại mỗi trang). Muốn hết hẳn thì phải tắt Bot Fight Mode cả zone - cần chủ dự án duyệt + ADR.
