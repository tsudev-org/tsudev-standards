# BẢN NHÁP - phiếu con TK1 cho từng repo (CHƯA PHÁT)

- **Mã phiếu**: 20261201-TK1-PHIEU-CON
- **Từ**: phiên `tsudev-standards` (TK1) - **Đến**: phiên điều phối
- **Thời điểm**: 01/12/2026
- **Trạng thái**: ĐÃ PHÁT 02/12/2026 (ADR-0003 chấp nhận, PR #134): 13 tệp `logs/handover/20261202-TK1-ADR3_chuyen-token-theo-adr-0003.md`
  (mẫu mục 3 + mục HT1; `tsudev-lotus` = liên kết tới `lotus-share`, chung một phiếu)
- **Nhánh git**: không

## 1. Cách phát

Với mỗi dòng bảng mục 2: tạo `~/projects/<thư mục>/logs/handover/20261201-TK1_chuyen-token-theo-adr-0003.md` từ mẫu mục 3, thay
`<repo>`, `<token hiện dùng>`, `<đích>`. Tệp để CHƯA COMMIT trong repo con (phiên repo con tự commit); không sửa mã repo con. Rồi nhắn
phiên đang chạy của repo đó (ListAgents → SendMessage) nếu có.

## 2. Danh sách (14 repo)

Nguồn: phiếu điều phối TK1 mục 7 (rà 01/12/2026) + kiểm kê `logs/TK1_TOKEN_INVENTORY.md`. Bỏ: `qulythuchi`, `tsu2015`, `tsutramon`,
`tsugamelabs/tsudev-game-kit` (đã có phiếu TK1); `tsugamelabs/tsudev-ban-do-3d`, `tsugamelabs/tsudev-nuicam3d` (game-kit tự lo);
dự án khách/UBND `ubnd`, `ubnd-ap-an-hoa`, `ubnd-ttpvhcc-qr`, `wedding-sumy`, `b4djl1h-cmdb`, `quansu-xanuicam`, `mieubathuong`
(giữ tầng 2 - phiên điều phối tự xử lý theo luồng khách nếu cần: chỉ ghim tài khoản + `--kiem` + hạn ngắn).

| # | Repo (GitHub) | Thư mục máy | Token thấy dùng (theo tên tệp/biến, 01/12/2026) | Đích gợi ý |
| --- | --- | --- | --- | --- |
| 1 | `app-la-ban` | `~/projects/app-la-ban` | `~/.config/tsudev/resend.env`, `virustotal.env` | Resend → `~/.config/tsumind/resend.env` (tầng 2 nếu khoá theo domain); VirusTotal tầng 1 |
| 2 | `ban-do-3d` | `~/projects/ban-do-3d` | Cloudflare (biến `CLOUDFLARE_API_TOKEN`) | Tầng 1 `pages`/`workers`; đích tầng 0 |
| 3 | `linux-packages` | `~/projects/linux-packages` | R2 S3 (`pkg-tsudev-s3-access`) | **Tầng 2** (bucket riêng) - kiểm token chỉ bucket `pkg-*`; GPG kho gói ngoài phạm vi |
| 4 | `lotus-share` | `~/projects/lotus-share` | Cloudflare | Tầng 1; đích tầng 0 |
| 5 | `sound-db` | `~/projects/sound-db` | `~/.config/tsumind/cloudflare.env` (hạ tầng) + chuỗi `~/.config/tsudev/cloudflare.env` (đã xoá) trong `docs/` | Bỏ token hạ tầng → tầng 1 `pages`/`workers`; sửa tài liệu trỏ tệp đã xoá. Khoá `sound-db-upload.env` ngoài phạm vi |
| 6 | `tsucontact` | `~/projects/tsucontact` | `~/.config/tsumind/cloudflare.env` (hạ tầng) ở `website/` | Tầng 1 `pages`; đích tầng 0 |
| 7 | `tsucwico` | `~/projects/tsucwico` | `virustotal.env`, Cloudflare | VirusTotal tầng 1; Cloudflare tầng 1; khoá updater ngoài phạm vi |
| 8 | `tsudev-lotus` | `~/projects/tsudev-lotus` | Cloudflare | Tầng 1; khoá APK ngoài phạm vi |
| 9 | `tsumind` | `~/projects/tsudev` | `~/.config/tsudev/cloudflare-access.env` (hết hiệu lực); Cloudflare/Workers; có thể Neon/Resend (dịch vụ Pro/IdP) | Access → tầng 1 nhóm `access` (chỉ điều phối); deploy IdP/Pro có dữ liệu cá nhân ⇒ **tầng 0 sớm** (required reviewer) |
| 10 | `tsudisk` | `~/projects/tsudisk` | Cloudflare | Tầng 1; đích tầng 0 |
| 11 | `tsufiles` | `~/projects/tsufiles` | Cloudflare (`TSUFILES_CF_ENV`), `virustotal.env` | Tầng 1 `pages`; `tsufiles-khoa-*` ngoài phạm vi |
| 12 | `tsumind-infra` | `~/projects/tsumind-infra` | `~/.config/tsumind/cloudflare.env` (chủ sở hữu) | Đổi tên/ghi nhận là **tầng 1 nhóm hạ tầng nhạy** (`cloudflare-tsumind-ha-tang.env`), chỉ phiên điều phối/infra dùng; hạn <= 30 ngày lần xoay tới |
| 13 | `tsuscan` | `~/projects/tsuscan` | Cloudflare | Tầng 1; đích tầng 0 |
| 14 | `tsuswico` | `~/projects/tsuswico` | `~/.config/tsumind/cloudflare.env` (hạ tầng) ở `scripts/` + `tsuswico-cloudflare.env` | **Ưu tiên**: gỡ token hạ tầng; `tsuswico-cloudflare.env` → tầng 1 `pages` (giữ tầng 2 chỉ khi có R2 bucket riêng) |

Ghi chú: phiên điều phối đếm "22 repo" ở chỉ dẫn; sau khi bỏ 4 repo đã có phiếu, 2 repo game và 7 repo khách thì còn 14 như trên.

## 3. Mẫu phiếu con

```markdown
# PHIẾU BÀN GIAO - TK1: chuyển token nền tảng theo ADR-0003 (tài khoản × nhóm quyền) + deploy production qua CI

- **Mã phiếu**: 20261201-TK1
- **Từ**: phiên điều phối (theo ADR-0003 tsumind-standards, đã chấp nhận <ngày>) - **Đến**: phiên repo `<repo>`
- **Thời điểm**: <ngày phát>
- **Trạng thái**: MỞ
- **Nhánh git**: chưa tạo (gợi ý `chore/tk1-token-tang`)

## 1. Bối cảnh

ADR-0003 (`.standards/docs/adr/0003-pham-vi-token-theo-tai-khoan-nhom-quyen.md`, `SECURITY_BASELINE.md` 12.6) thay quy tắc 30/11/2026
"mỗi dự án một token": Cloudflare Pages/Workers/D1, Vercel, Render chỉ cấp quyền theo cả account ⇒ token riêng dự án không cô lập được
gì mà nhân số token phải xoay. Bốn tầng: 0 CI production; 1 máy agent `~/.config/tsumind/<nen-tang>-<tai-khoan>-<nhom-quyen>.env`;
2 riêng dự án chỉ khi cô lập được thật/khách/dữ liệu cá nhân; 3 chỉ đọc.
Repo này đang dùng: <token hiện dùng> (kiểm kê `tsumind-standards/logs/TK1_TOKEN_INVENTORY.md`).

## 2. Việc cần làm

- [ ] Đồng bộ `.standards/` lên bản có ADR-0003.
- [ ] Liệt kê mọi chỗ đọc token nền tảng (script deploy, `package.json`, workflow, tài liệu) - grep TÊN tệp/biến, không đọc giá trị.
- [ ] Xếp tầng từng token (ghi lý do vào `AGENTS.md` mục B.1 "Token nền tảng"): <đích>.
      Token chỉ Pages/Workers/D1 ⇒ tầng 1 (`cloudflare-tsumind-pages.env`, hoặc nhóm `workers` khi chủ dự án tạo).
      Giữ tầng 2 chỉ khi: R2 bucket/zone/repo/domain riêng, dự án khách, hoặc dữ liệu cá nhân production chưa lên tầng 0.
- [ ] `MUST NOT` dùng `~/.config/tsumind/cloudflare.env` (token hạ tầng của `tsumind-infra`) để deploy.
- [ ] Script deploy: đọc tầng 2 (nếu có lý do) → tầng 1; ghim `account_id`/`project_ref` trong repo; `--kiem` chỉ đọc trước khi ghi,
      báo lỗi khi tài khoản của token khác giá trị ghim; không `wrangler login` chung; không in giá trị token.
- [ ] Đích tầng 0: workflow deploy production trong GitHub Actions khi merge `main` (`environment: production` chỉ nhánh `main`,
      Environment secret của repo này - không org secret, action ghim SHA, OIDC khi nền tảng hỗ trợ; dữ liệu cá nhân production ⇒
      required reviewer là chủ dự án). Token CI là token KHÁC token máy agent - 👤 chủ dự án tạo và nhập vào Environment secret.
- [ ] Thiếu token tầng cần ⇒ ghi việc 👤 vào `logs/STATE.md` kèm đúng tầng + nhóm quyền + hạn, làm việc khác tiếp. Agent KHÔNG tự
      tạo/xoay token.

## 3. Tiêu chí xong

- Không còn chỗ nào trong repo đọc token ngoài tầng đã xếp; `--kiem` chạy đạt với token mới; một lần deploy thật (hoặc deploy CI)
  thành công và kiểm chứng trang/dịch vụ chạy.
- `AGENTS.md` B.1 ghi tầng token + nơi ghim `account_id`.
- Báo phiên điều phối: token cũ nào đã hết chỗ dùng (tên tệp, không giá trị) để chủ dự án thu hồi.

## 4. Cảnh báo

- **KHÔNG thu hồi token cũ trước khi chuyển xong + kiểm chứng** (không gián đoạn dịch vụ); việc thu hồi do chủ dự án làm.
- Khoá ký phát hành (updater, keystore, code signing, GPG kho gói) ngoài phạm vi: không gộp, không xoay.
- Kiểm token chỉ bằng `python3 ~/.claude/hooks/noleak-inspect.py <tệp>` (Zero Secret Exposure 12.1).
```
