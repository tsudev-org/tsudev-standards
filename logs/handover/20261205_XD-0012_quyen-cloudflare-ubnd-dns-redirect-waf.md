# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Quyền Cloudflare tầng 2 cho agent UBND (DNS, Redirect Rules, WAF, Pages)

- **Mã phiếu**: XD-0012
- **Từ**: `xanuicam/ubnd` (phiên `ubnd-ad`, vai agent-tong) - **Đến**: `tsumind-standards` (phiên điều phối)
- **Thời điểm**: 05/12/2026
- **Trạng thái**: ĐÓNG (05/12/2026)
- **Ưu tiên / hạn**: cao - chặn pha TM1 của UBND (gỡ `portal.xanuicam.vn`, chuẩn hoá tên miền gốc về `id.xanuicam.vn`)
- **AKB**: không

## 1. Bối cảnh

Chủ dự án (05/12/2026) chốt cho UBND: gỡ hẳn `portal.xanuicam.vn` (Redirect Rule + DNS) và chuyển `xanuicam.vn` + `www.` sang 302
`https://id.xanuicam.vn/`; đồng thời **ủy quyền agent UBND tự thực hiện mọi bước hạ tầng Cloudflare không cần hỏi lại**, và yêu cầu
phiên UBND lập phiếu để phiên điều phối cập nhật quy ước/kho cho đủ quyền.

UBND là **dự án khách, tài khoản Cloudflare riêng** (zone `xanuicam.vn`, account `098cc741...`) - ADR-0003 mục 4.3 điểm 2: tầng 2,
không gộp vào token TsuMIND. Hiện trạng đo trong phiên:

- `tsu-kv liet-ke` (cả `may-agent-ghi` lẫn `may-dieu-phoi`) chỉ có `cloudflare-tsumind-*` - **không có bó nào của tài khoản UBND**.
- Lệnh liệt kê tên tệp trong `~/.config/tsumind/` bị bộ phân loại quyền chặn hai lần (đúng - agent đã dừng, không lách).
- Script UBND cần quyền ghi: `scripts/cloudflare-chuan-hoa-ten-mien.mjs` (Single Redirect + DNS), `cloudflare-chan-bien.mjs` +
  `cloudflare-waf-apply.sh` (WAF/Custom Rules, Zone Settings), `cloudflare-khoa-origin.sh` (Transform Rules), `cloudflare-*-pages.sh`
  (Pages + custom domain), `cloudflare-purge-cache.sh` (Cache Purge), `cloudflare-dns-nhac-viec.sh` (DNS).

Xung đột cần phiên điều phối quyết: `scripts/kv/README.md` mục 1.2 đặt bí mật **DNS/WAF/Access/ruleset vào project `tsumind-dieu-phoi`**
(chỉ `may-dieu-phoi` đọc được) và ADR-0003 tầng 1 nói "nhóm ghi/xoá hạ tầng nhạy chỉ phiên điều phối dùng" - nhưng zone UBND là của
khách, agent UBND chính là bên vận hành nó, và chủ dự án muốn agent UBND tự làm.

## 2. Việc / đề xuất cụ thể

Chủ dự án tạo 4 token trên tài khoản Cloudflare UBND (hướng dẫn đã gửi chủ dự án trong phiên UBND), đặt tên bó theo ADR-0007:

| Bó (tầng 2) | Quyền (chỉ zone `xanuicam.vn` / account UBND) | Hạn | Dùng cho |
| --- | --- | --- | --- |
| `ubnd-cloudflare-ten-mien` | Zone: DNS Edit, Single Redirect Edit, Zone Read | 30 ngày | gỡ `portal.`, chuyển hướng gốc, DNS nhắc việc, custom domain |
| `ubnd-cloudflare-bao-ve` | Zone: WAF Edit, Zone Settings Edit, Firewall Services Edit, Transform Rules Edit, Zone Read | 30 ngày | luật `ubnd-bien`, khoá origin, header |
| `ubnd-cloudflare-pages` | Account: Cloudflare Pages Edit; Zone: Cache Purge | 30 ngày | 9 Pages project, thử lại deploy, xoá đệm |
| `ubnd-cloudflare-chi-doc` | Zone: Zone Read, Analytics Read, DNS Read, Single Redirect Read, WAF Read, Firewall Services Read; Account: Pages Read, Account Analytics Read | 90 ngày | `--do`/`--kiem`, đo lượt truy cập, giám sát |

Đề nghị phiên điều phối:

- [ ] Quyết project kho cho hai bó nhạy (`ten-mien`, `bao-ve`) theo mục 5 và ghi vào `scripts/kv/README.md` + ADR-0007 mục 3.3.
- [ ] Ghi ngoại lệ "zone khách do agent dự án vận hành" vào ADR-0003 (tầng 2) - ai được dùng nhóm ghi DNS/ruleset của zone khách.
- [ ] Nếu chọn phương án A: thêm luật hook/`tsu-kv` giới hạn repo `ubnd` chỉ `chay` được bó `ubnd-*` khi dùng `--tai-khoan may-dieu-phoi`
      (và repo khác KHÔNG chạy được bó `ubnd-*`).
- [ ] Ghi sổ hạn (`so-han.py them`) cho 4 bó khi chủ dự án báo đã nhập.

## 3. Bằng chứng

```
$ tsu-kv --tai-khoan may-dieu-phoi liet-ke   # 05/12/2026, phiên ubnd-ad
cloudflare-tsumind-chi-doc ... cloudflare-tsumind-pages ... cloudflare-tsumind-workers   (không có bó ubnd-*)
```

- `xanuicam/ubnd` nhánh `feat/r1-ngan-sach-toc-do`: `scripts/cloudflare-chuan-hoa-ten-mien.mjs`, `docs/KE_HOACH_TAP_TRUNG_TINH_NANG_LOI.md` mục 3.4 (pha TM1).
- Script mặc định XEM TRƯỚC, `--ap-dung` mới ghi, dừng ở bước nào không đạt; giữ `and ssl` + HSTS preload của `xanuicam.vn`.

## 4. Bài học rút ra

- Dự án khách có tài khoản nền tảng riêng thì "nhóm ghi hạ tầng nhạy chỉ phiên điều phối" của tầng 1 không áp thẳng được: bên vận hành
  zone là agent dự án. Cần khai rõ trong ADR thay vì để mỗi phiên tự suy diễn.
- Giới hạn gói Free của Secrets Manager (3 project, 3 machine account) khiến không tách được project riêng cho từng khách - quy ước nên
  nói trước cách xếp bí mật khách vào 3 project sẵn có.
- Tên chủ đề phiếu không được chứa từ `token` (tsu-phieu từ chối) - ghi theo nền tảng/việc.

## 5. Phương án và lý do (bắt buộc với phiếu XD)

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| **A** - hai bó nhạy vào `tsumind-dieu-phoi`, agent UBND chạy `tsu-kv --tai-khoan may-dieu-phoi chay ubnd-cloudflare-<bo> -- ...`, hook giới hạn repo `ubnd` chỉ bó `ubnd-*` | Đúng quy ước "DNS/WAF ở dieu-phoi"; không cần project mới; repo khác không với tới zone UBND | Cần thêm luật hook; phiên UBND đăng nhập tài khoản máy rộng hơn (giới hạn bằng hook) | ubnd (khuyến nghị) |
| B - cả 4 bó vào `tsumind-ghi` | Đơn giản, `may-agent-ghi` đọc được | MỌI agent ghi trên máy đều đọc được quyền DNS/WAF của zone khách - hạ tư thế bảo mật | - |
| C - project + machine account riêng `ubnd-ghi` / `may-ubnd` | Cô lập tốt nhất | Vượt hạn mức gói Free (đã dùng 3/3) - cần nâng gói (chi phí) | - |
| D - tệp tầng 2 `~/.config/tsumind/ubnd-cloudflare-*.env` (600) ngoài kho | Không đụng kho | Trái ADR-0007 điểm 4b (token nền tảng chỉ qua `tsu-kv`); phiên khác vẫn đọc được tệp | - |

Bó `pages` và `chi-doc` không nhạy bằng: đề xuất `tsumind-ghi` và `tsumind-doc` như các bó TsuMIND tương ứng.

## 6. Tiêu chí xong

- Quyết định A/B/C/D ghi vào ADR-0003 + `scripts/kv/README.md`; nếu A thì luật hook có test.
- Chủ dự án nhập 4 bó; `tsu-kv --tai-khoan <tk> liet-ke` từ phiên UBND thấy đúng 4 bó `ubnd-cloudflare-*` với ghi chú `han=`.
- Phiên UBND chạy được `node scripts/cloudflare-chuan-hoa-ten-mien.mjs` (xem trước) qua `tsu-kv chay` - không in giá trị.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `13.45.0`. Chủ dự án KHÔNG chọn A/B/C/D mà chọn **E - tổ chức Bitwarden Free riêng của khách**: phiếu mục 5 hiểu nhầm C phải
  trả tiền - hạn mức gói Free tính theo TỔ CHỨC, nên tổ chức `UBND` riêng có đủ project/machine account, 0 đồng, cô lập thật. A bị loại vì
  `may-dieu-phoi` đọc cả ba project (mọi token hạ tầng TsuMIND); B trái ranh giới cứng ADR-0007 mục 3 điểm 5; D trái điểm 4b.
  - ADR-0007 mục 3 điểm 9 (kho khách) + bảng: tổ chức `UBND`, project `ubnd-ha-tang`, tài khoản `may-ubnd`, repo `xanuicam/ubnd`.
  - ADR-0003 mục 4.3: ngoại lệ "zone khách do agent dự án vận hành" - agent repo `ubnd` được dùng nhóm ghi DNS/Redirect/WAF/ruleset của zone
    `xanuicam.vn` (token chỉ phạm vi zone/account khách, ghi <= 30 ngày, chỉ đọc <= 90 ngày, script mặc định xem trước).
  - `tsu-kv`: `--tai-khoan may-ubnd` chỉ chạy được khi `git remote get-url origin` là `xanuicam/ubnd`; repo khác bị từ chối trước khi đọc
    access token. Không cần luật hook riêng.
  - Cả 4 bó (`ten-mien`, `bao-ve`, `pages`, `chi-doc`) vào cùng project `ubnd-ha-tang` (một machine account; phiên UBND là bên dùng duy nhất).
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: 👤 chủ dự án làm `scripts/kv/README.md` mục 1.4 (tạo tổ chức + project + `may-ubnd` + nhập 4 bó với
  `han=`), rồi `cd ~/projects/ubnd && tsu-kv dat-khoa may-ubnd`. Sau đó phiên UBND sync `v13.45.0`, cài lại `tsu-kv` (`scripts/kv/cai-kv.sh`),
  kiểm `tsu-kv --tai-khoan may-ubnd liet-ke` thấy 4 bó, chạy xem trước
  `tsu-kv --tai-khoan may-ubnd chay ubnd-cloudflare-ten-mien -- node scripts/cloudflare-chuan-hoa-ten-mien.mjs`. Báo phiên điều phối để ghi
  sổ hạn (`so-han.py them`) cho 4 bó + access token `may-ubnd`.
- **Đóng 05/12/2026**: kho `UBND` + 4 bó + `may-ubnd` đã dựng; TM1 của UBND áp dụng và đo đạt (xanuicam/ubnd PR #1374: apex + www 302 về
  `id.`, gỡ `portal.`, giữ HSTS preload). Sổ hạn 5 dòng đã ghi (chủ dự án chạy vì hook chặn agent): ghi hết hạn 04/01/2027 (nhắc 21/12/2026),
  chỉ đọc + `may-ubnd` hết hạn 05/03/2027 (nhắc 19/02/2027; hạn `may-ubnd` chưa đo).
