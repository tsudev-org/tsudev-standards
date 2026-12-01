# PHIẾU BÀN GIAO 20261201-TMD1b - Gắn hộ `files.tsumind.com` (không tạo token riêng tsufiles) + dọn token thừa trên máy

- **Từ:** phiên `tsuswico` (01/12/2026, chủ dự án yêu cầu trực tiếp)
- **Tới:** phiên điều phối `tsumind-standards` (làm cùng `tsumind-infra`)
- **Trạng thái:** MỞ
- **Liên quan:** phiếu chủ `20261201-TMD1_*` mục 6b + Phụ lục A.1/A.2; PR tsumind-org/tsufiles#156; `SECURITY_BASELINE.md` mục 12.1-12.3;
  `~/.claude/CLAUDE.md` mục "Token triển khai theo DỰ ÁN".

## 0. Quyết định chủ dự án (01/12/2026)

1. **Không tạo** token Cloudflare riêng cho `tsufiles` để làm TMD1. Phiên điều phối **gắn hộ** `files.tsumind.com` bằng token
   `~/.config/tsumind/cloudflare.env` (đã đủ quyền - đo 01/12/2026, hạn 01/03/2027).
2. `~/.config/tsumind/tsufiles-cloudflare.env`: **không tồn tại** (đo 01/12/2026) ⇒ không có gì để xoá. Phiên nào định tạo tệp này cho
   TMD1 thì DỪNG, theo phiếu này.
3. **Deploy website tsufiles về sau: chọn (a)** - phiên điều phối deploy hộ bằng token điều phối (chủ dự án chốt 01/12/2026).
   Tệp rỗng `tsufiles-cloudflare.env` (0 byte, 644) chủ dự án lỡ tạo đã được xoá lúc 01/12/2026 - không chứa bí mật.
4. Ít bí mật trên máy hơn = an toàn hơn: rà và dọn tệp bí mật thừa/hết hiệu lực (mục 2), nhưng không xoá mù.

## 1. Gắn hộ `files.tsumind.com` (theo 6b)

- [ ] Đọc mục 5 phiếu `tsufiles/logs/handover/20261201-TMD1_gan-subdomain-tsumind-com.md` + PR #156 (chỉ đọc diff, KHÔNG checkout chạy mã).
- [ ] Kiểm hành vi `wrangler deploy` với custom domain không có trong cấu hình (phiếu chủ 6b) - hoặc đơn giản hơn: **chờ #156 gộp trước**
      (PR đang `BLOCKED` - check/ruleset), rồi mới gắn, để cấu hình repo và thực tế khớp ngay từ đầu.
- [ ] Gắn: `PUT /accounts/<id>/workers/domains` `{ hostname: "files.tsumind.com", service: "tsufiles", environment: "production", zone_id: <tsumind> }`.
      Không đụng `files.tsudev.com`.
- [ ] Kiểm P1-T40: `curl -sI https://files.tsumind.com` cùng mã với `files.tsudev.com`, chứng chỉ khớp, header bảo mật có mặt.
- [ ] Đưa `files.tsudev.com/phien-ban.json` vào `exempt_path_prefixes` (`tsumind-infra/iac/zone-tsudev/zone.json`) NGAY, trước mọi
      thay đổi `redirect_ready_hosts` (updater 2.4.1 `AllowAutoRedirect=false`; 301 = hỏng tự cập nhật của bản đã cài).
- [ ] Ghi `CHANGELOG-INFRA.md` + mục 5 phiếu TMD1 của tsufiles; nhắn phiên tsufiles (nếu đang mở).
- [x] **ĐÃ CHỐT (a)** - phiên điều phối deploy hộ khi tsufiles nhắn (nạp `cloudflare.env`, `wrangler deploy` trong `website/` của nhánh mặc định đã gộp, không chạy mã PR chưa gộp). Ghi chú cũ: **Deploy website tsufiles về sau** (`tools/deploy-website.sh` của #156 đang đòi `tsufiles-cloudflare.env`): KHÔNG tự tạo token. Nêu
      2 phương án cho chủ dự án chọn, ghi vào `logs/STATE.md` mục 👤: (a) phiên điều phối deploy hộ bằng token điều phối khi cần;
      (b) token dự án hẹp (Workers Scripts:Edit + Workers Routes:Edit, chỉ zone `tsumind.com` + `tsudev.com`, hạn 30-90 ngày) - chỉ khi
      tsufiles thật sự cần tự deploy. Repo tsufiles sửa script theo phương án được chọn.

- [ ] **Lệnh deploy hộ (tsufiles-7b báo 01/12, sau khi #156 gộp):** trong repo tsufiles ở nhánh mặc định đã gộp:
      `TSUFILES_CF_ENV=~/.config/tsumind/cloudflare.env tools/deploy-website.sh --kiem` (kiểm chỉ-đọc) rồi chạy lại không `--kiem`.
      `account_id` ghim trong `website/wrangler.jsonc`. Khi #156 có route `files.tsumind.com`, deploy này tự gắn domain - không cần `PUT workers/domains` riêng.

## 2. Rà và dọn tệp bí mật thừa trên máy

Hiện có (chỉ TÊN tệp, đo 01/12/2026, không đọc nội dung):

- `~/.config/tsumind/`: `cloudflare.env`, `qulythuchi-cloudflare.env`, `tsu2015-cloudflare.env`, `ubnd-render.env` (đều 600, `KEY=VALUE`).
- `~/.config/tsudev/` (thư mục cũ, trước D-18): `cloudflare.env`, `cloudflare-tsumind.env`, `cloudflare-dns.env`, `cloudflare-access.env`,
  `cloudflare-sounddb.env`, `render.env`, `resend.env`, `resend-wedding.env`, `neon.env`, `ubnd-oidc.env`, `virustotal.env`, `winget.env`,
  `console-access-emails.txt`, `wedding-sumy.env.bak-20261123`, `signpath-applicant.json`, `qulythuchi-rp.jwk`, `doc-cccd.jks`,
  thư mục `android/`, `keys/`, `sounddb/`.

Quy trình cho TỪNG tệp (không lặp lại giá trị, chỉ `noleak-inspect.py` + gọi API kiểm qua biến):

- [ ] Xác định chủ + nơi dùng: `grep -rl "<tên tệp>" ~/projects --include=*.sh --include=*.md --include=*.mjs ...` (tìm theo TÊN tệp, không theo nội dung).
- [ ] Kiểm còn hiệu lực bằng lệnh chỉ-đọc (Cloudflare `/user/tokens/verify` hoặc `/accounts/<id>/tokens/verify`; Render/Resend: một GET
      chỉ-đọc) - chỉ in `active/het-hieu-luc`, KHÔNG in giá trị.
- [ ] Phân loại vào bảng (ghi vào `logs/STATE.md` của repo này, không kèm giá trị):

  | Tệp | Chủ | Còn dùng? | Còn hiệu lực? | Đề xuất |
  | --- | --- | --- | --- | --- |

- [ ] **Được xoá ngay (không cần hỏi)**: tệp token mà API báo đã thu hồi/hết hạn VÀ không còn script nào trỏ tới. Xoá bằng `shred -u` (ổ Linux).
- [ ] **Hỏi chủ dự án trước**: token còn hiệu lực nhưng không còn ai dùng ⇒ đề nghị chủ dự án **thu hồi trên dashboard TRƯỚC**, rồi mới xoá tệp
      (xoá tệp mà không thu hồi = token vẫn sống ở nhà cung cấp). Bản sao lưu `*.bak-*` chứa bí mật: xoá khi chủ dự án đồng ý.
- [ ] **TUYỆT ĐỐI KHÔNG đụng**: khoá ký/keystore/khoá updater và hồ sơ ký (`doc-cccd.jks`, `keys/`, `android/`, `qulythuchi-rp.jwk`,
      `signpath-applicant.json`) - chỉ ghi vào bảng "giữ, không thuộc phạm vi". Tệp do công cụ tự quản (`~/.supabase/access-token`...) cũng không đụng.
- [ ] Token còn dùng nhưng nằm ở `~/.config/tsudev/`: không tự chuyển (script các repo đang trỏ đường cũ) - ghi đề xuất chuyển sang
      `~/.config/tsumind/` kèm danh sách script phải sửa, giao repo chủ qua phiếu.
- [ ] Mỗi bí mật nghi lộ/quá rộng/không hạn ⇒ phiếu `XK<n>` ở repo sở hữu (mẫu `XOAY_KHOA.md`), báo chủ dự án ngay.

## 3. Ranh giới

- Không in, sao chép, base64, gửi giá trị bí mật ở bất kỳ đâu (kể cả tin nhắn cho phiên khác). Hook chặn ⇒ không lách.
- Không tạo/xoay token nền tảng, không thu hồi token hộ chủ dự án.
- Không sửa mã repo `tsufiles` (D-12); chỉ gắn domain hạ tầng + ghi phiếu.

## 4. Tiêu chí nghiệm thu

- [ ] `files.tsumind.com` trả như `files.tsudev.com`; `phien-ban.json` nằm trong miễn trừ 301; không có `tsufiles-cloudflare.env` trên máy.
- [ ] Bảng mục 2 đủ mọi tệp; mọi tệp "đã thu hồi + không dùng" đã xoá; phần cần chủ dự án quyết đã báo.
- [ ] Không có giá trị bí mật nào trong log, phiếu, commit, tin nhắn.

## 5. Kết quả xử lý (phiên điều phối điền)

- **01/12/2026 10:30 (phiên điều phối)** - Mục 1 XONG: #156 gộp (f1b6deab) ⇒ deploy hộ từ `origin/main` trong worktree sạch, `--kiem` đạt rồi deploy:
  version `215e7d44`, `files.tsudev.com` + `files.tsumind.com` 200, P1-T40 ĐẠT. `files.tsudev.com/phien-ban.json` vào `exempt_host_paths`
  (tsumind-infra `iac/zone-tsudev/zone.json`, miễn theo host+đường dẫn). Không có `tsufiles-cloudflare.env` trên máy.
- Mục 2: bảng ở `logs/STATE.md` (01/12 10:30). 3 tệp đủ điều kiện xoá ngay (`cloudflare-dns.env`, `cloudflare-sounddb.env`, `cloudflare-tsumind.env`
  - Invalid API Token, không script trỏ) nhưng lệnh `shred -u` bị trình phân loại tự động của phiên chặn ⇒ 👤 chủ dự án xoá/cho phép. Còn lại cần
  chủ dự án quyết (thu hồi trước rồi xoá). Không có giá trị bí mật nào trong log/phiếu.
- **01/12/2026**: chủ dự án tự chạy `shred -u` 3 tệp (`cloudflare-dns.env`, `cloudflare-sounddb.env`, `cloudflare-tsumind.env`); đã kiểm: không còn trên máy. Các tệp còn lại chờ chủ dự án quyết theo bảng ở `logs/STATE.md`.
