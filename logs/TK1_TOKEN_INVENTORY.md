# Kiểm kê token máy agent - TK1 (ADR-0003, 01/12/2026)

> Đo 01/12/2026 CHỈ bằng `python3 ~/.claude/hooks/noleak-inspect.py <tệp>` (tên khoá, độ dài, quyền, định dạng) + `ls`. Cột "Dùng bởi"
> = repo trong `~/projects` có tệp nhắc TÊN tệp token (grep tên tệp, KHÔNG đọc nội dung tệp bí mật; bỏ `logs/`, `.standards/`,
> `node_modules`); có thể còn sót tham chiếu gián tiếp (biến môi trường đặt tên khác). Không ghi giá trị, không ghi ID tài khoản.
> Không thu hồi, không tạo token nào trong đợt này. Nhãn tầng theo ADR-0003 (`SECURITY_BASELINE.md` 12.6) - ADR đang ĐỀ XUẤT (PR #134).

## 1. `~/.config/tsumind/` (thư mục `700`)

| Tệp | Khoá | Quyền | Dùng bởi | Hiện là | Đích theo ADR-0003 |
| --- | --- | --- | --- | --- | --- |
| `cloudflare-tsumind-pages.env` | `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` | 600 | `tsugamelabs/tsudev-game-kit` | Account API token, chỉ Pages Edit, hết hạn 31/12/2026 | **Tầng 1** nhóm `pages` - giữ; là đích chuyển của mọi deploy Pages |
| `cloudflare.env` | `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` | 600 | `tsumind-infra` (chủ), `tsuswico/scripts`, `qulythuchi/scripts`, `tsucontact/website`, `sound-db/docs`, `tsugamelabs/tsudev-game-kit` | Token HẠ TẦNG của `tsumind-infra` (zone/DNS/rulesets/Access/custom domain), hạn 01/03/2027 | **Tầng 1 nhóm hạ tầng nhạy - chỉ phiên điều phối/`tsumind-infra`**. Repo khác dùng để deploy ⇒ chuyển sang `cloudflare-tsumind-pages.env` (hoặc nhóm Workers khi có). Hạn > 30 ngày trái 4.2 ⇒ 👤 lần xoay tới đặt <= 30 ngày (nhóm ghi production) |
| `qulythuchi-cloudflare.env` | `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` | 600 | `qulythuchi` | Token dự án (quy tắc 30/11) | Dữ liệu cá nhân production ⇒ **tầng 2 tạm**, đích **tầng 0** (CI + required reviewer); phiếu qulythuchi TK1 đã có |
| `tsu2015-cloudflare.env` | `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` | 600 | `tsu2015` | Token dự án; tệp 3979 byte nhưng chỉ 2 khoá (nhiều dòng chú thích) | Web tĩnh Pages ⇒ **tầng 1** `pages` (Workers nếu cần); phiếu tsu2015 TK1 đã có |
| `tsutramon-cloudflare.env` | `CLOUDFLARE_API_TOKEN` (không có `ACCOUNT_ID`) | 600 | `tsutramon`, `tsutramon-pro3` | Token dự án | **Tầng 1** (+ ghim `account_id` trong repo); phiếu tsutramon TK1 đã có |
| `tsuswico-cloudflare.env` | `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` | 600 | `tsuswico/scripts`, `tsuswico/website` | Token dự án mới (sau quy tắc 30/11) | **Tầng 1** `pages` trừ khi R2 bucket riêng (tầng 2). Đồng thời gỡ chỗ `tsuswico` dùng `cloudflare.env` |
| `resend.env` | `RESEND_API_KEY` | 600 | (không thấy theo tên; bản mới 01/12 thay `~/.config/tsudev/resend.env`) | Khoá Resend hệ TsuMIND | **Tầng 2 hợp lệ** nếu là khoá "sending access" một domain; nếu "full access" ⇒ tầng 1 nhóm `resend-tsumind-full` chỉ điều phối dùng (👤 xác nhận loại khoá) |
| `ubnd-render.env` | `RENDER_API_KEY` | 600 | `ubnd`, `ubnd-wt-*` | Khách (UBND) | **Tầng 2 - giữ** (dự án khách; không gộp) |
| `sound-db-upload.env` | `ANDROID_KEYSTORE`, `ANDROID_KEY_ALIAS`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD` | 600 | `sound-db` | Khoá ký upload Android | **Ngoài phạm vi** (khoá ký phát hành) |
| `qulythuchi-android-apk.env` | `ANDROID_APK_KEYSTORE_PASSWORD` | 600 | `qulythuchi/scripts` | Khoá ký APK | **Ngoài phạm vi** |
| `qulythuchi-android-upload.env` | `ANDROID_UPLOAD_KEYSTORE_PASSWORD` | 600 | `qulythuchi/scripts` | Khoá ký upload | **Ngoài phạm vi** |
| `qulythuchi-rp.jwk` | (khoá JWK, không inspect nội dung) | 600 | `qulythuchi` | Khoá ký RP/OIDC của dịch vụ | **Ngoài phạm vi** (khoá ứng dụng, không phải token nền tảng) |
| `tsufiles-khoa-chinh.env`, `tsufiles-khoa-du-phong.env` | `TSUFILES_KHOA_*_MATKHAU` | 600 | `tsufiles` | Mật khẩu khoá ký updater | **Ngoài phạm vi** - không gộp, không xoay |
| `backup-age.env` | `AGE_IDENTITY`, `AGE_RECIPIENT` | 600 | (chưa thấy theo tên) | Khoá age cho bản sao lưu tsumind | **Ngoài phạm vi** (khoá mã hoá sao lưu, 12.2) |
| `bp-profile/` (thư mục) | - | 700 | - | Hồ sơ trình duyệt | Không kiểm kê (không phải tệp `.env`) |

## 2. `~/.config/tsudev/` (thư mục cũ trước D-18, `700`)

| Tệp | Khoá | Quyền | Dùng bởi | Hiện là | Đích theo ADR-0003 |
| --- | --- | --- | --- | --- | --- |
| `cloudflare.env` | - | - | - | **ĐÃ XOÁ** 01/12/2026 (hết hạn) sau khi game-kit #19, nuicam3d #149, tsumind #447 gỡ tham chiếu | Xong. Lần quét tên còn thấy chuỗi ở `sound-db`, `tsudev` (thư mục máy của `tsumind`) - phiếu con nhắc gỡ nốt |
| `cloudflare-access.env` | `CLOUDFLARE_ACCESS_TOKEN` | 600 | `tsudev` (thư mục `tsumind`) | **Hết hiệu lực** | 👤 token mới `~/.config/tsumind/cloudflare-access.env` = **tầng 1 nhóm `access`** (hạ tầng nhạy, chỉ điều phối); sau đó xoá tệp cũ |
| `resend.env` | `RESEND_API_KEY` | 600 | `app-la-ban` | Khoá Resend cũ | Chuyển `app-la-ban` sang `~/.config/tsumind/resend.env` (hoặc khoá domain riêng = tầng 2) rồi xoá tệp cũ |
| `resend-wedding.env` | `RESEND_API_KEY` | 600 | (không thấy theo tên; `wedding-sumy` có thể đọc qua biến) | Khách | **Tầng 2 - giữ**, nên dời sang `~/.config/tsumind/` khi TM-L |
| `render.env` | `RENDER_API_KEY` | 600 | (không thấy theo tên) | Render - chưa rõ tài khoản | 👤 xác nhận còn dùng không; không dùng ⇒ thu hồi |
| `neon.env` | `NEON_DATABASE_URL` | 600 | (không thấy theo tên) | Chuỗi kết nối DB (chứa mật khẩu) | Không phải token nền tảng; nên ở kho bí mật Workers/CI của dự án dùng nó. 👤 xác nhận dự án |
| `ubnd-oidc.env` | (định dạng `pem-private-key`, không phải `KEY=VALUE`) | 600 | `ubnd` | Khoá riêng OIDC của khách | Ngoài phạm vi ADR (khoá ứng dụng khách). Lưu ý: tên `.env` nhưng là PEM - nên đổi đuôi `.pem` khi TM-L (phiên `ubnd` quyết) |
| `virustotal.env` | `VT_API_KEY` | 600 | `app-la-ban`, `tsucwico`, `tsufiles*`, `tsutramon*` | Khoá API dịch vụ quét (cá nhân) | **Tầng 1** nhóm `virustotal-tsumind-scan` (không có phạm vi theo dự án) - dời sang `~/.config/tsumind/` khi TM-L |
| `winget.env` | `WINGET_TOKEN` | 600 | (không thấy theo tên) | PAT GitHub cho PR winget | **Tầng 2** (GitHub cô lập được: fine-grained chỉ fork `winget-pkgs`); 👤 kiểm loại PAT + hạn |
| `wedding-sumy.env.bak-20261123` | (không inspect - bản sao lưu) | 600 | - | Bản sao lưu rõ của khách | 👤 xoá hoặc mã hoá `age` (12.2: sao lưu phải mã hoá) |
| `console-access-emails.txt`, `signpath-applicant.json` | - | 600 | - | Không phải token | Ngoài phạm vi |
| `doc-cccd.jks`, `android/`, `keys/`, `sounddb/` | - | 600/700 | - | Khoá ký | **Ngoài phạm vi** |

## 3. Account API token Cloudflare chưa rà (tên trên bảng điều khiển, chủ dự án báo 01/12/2026)

| Tên token | Ghi chú | Đích |
| --- | --- | --- |
| `pkg-tsudev-s3-access` | R2 S3 cho kho gói `linux-packages` | **Tầng 2** (bucket riêng) - kiểm chỉ bucket `pkg-*`, hạn |
| `sumy-media-upload` | Dự án khách (wedding-sumy) | **Tầng 2 - giữ** |
| `20260816-tsudev-s3-access` | R2 S3, chưa rõ bucket | 👤 xác định bucket/dự án; không dùng ⇒ thu hồi |
| `R2 Account Token` | R2 cấp account | Phạm vi account cho R2 trái 4.3 (R2 cô lập được theo bucket) ⇒ thay bằng token theo bucket rồi thu hồi |

## 4. Lộ trình gộp (không gián đoạn - chuyển + kiểm chứng TRƯỚC, thu hồi SAU)

1. **Chờ ADR-0003 chấp nhận** (chủ dự án merge PR #134). Trước đó quy tắc 30/11 vẫn hiệu lực.
2. 👤 Chủ dự án tạo token tầng 1 còn thiếu: `cloudflare-tsumind-workers.env` (Workers Scripts + D1 + KV Edit, <= 30 ngày) nếu repo nào
   deploy Workers; `cloudflare-access.env` mới (nhóm hạ tầng nhạy); tầng 3 `cloudflare-tsumind-doc.env` (chỉ đọc) cho `--kiem`.
3. Phát phiếu con (`logs/handover/20261201-TK1-PHIEU-CON_ban-nhap.md`): mỗi repo chuyển script đọc tầng 2 → tầng 1, ghim `account_id`,
   `--kiem`; ưu tiên gỡ `cloudflare.env` (hạ tầng) khỏi `tsuswico`, `qulythuchi`, `tsucontact`, `sound-db`, `game-kit`.
4. Tầng 0 lần lượt: `qulythuchi` (dữ liệu cá nhân) → repo đồng bộ/Pro → web tĩnh Pages.
5. Sau kiểm chứng từng repo: thu hồi `qulythuchi-cloudflare`, `tsu2015-cloudflare`, `tsutramon-cloudflare`, `tsuswico-cloudflare`
   (trừ cái nào phiếu con chứng minh đạt tầng 2); `R2 Account Token`; tệp cũ ở `~/.config/tsudev/` (TM-L).
6. Đo các ô "(đo lại)" (Vercel, Render, Supabase, Neon) trước khi tạo token tầng 2 nào cho các nền tảng đó.
