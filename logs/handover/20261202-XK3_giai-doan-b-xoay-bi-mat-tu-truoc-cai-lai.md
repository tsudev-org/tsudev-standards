# PHIẾU - XK3: giai đoạn B (xoay bí mật) CHƯA làm - bí mật có từ thời máy nhiễm vẫn còn nguyên trên WSL

- **Mã phiếu**: 20261202-XK3 - **Từ/Đến**: phiên điều phối → chủ dự án + phiên repo sở hữu - **Trạng thái**: ĐANG XOAY - **Mức**: CAO
- **Căn cứ**: `SECURITY_BASELINE.md` 12.3, runbook sự cố tsuguard (`docs/INCIDENT-RUNBOOK.md` giai đoạn B), phiếu tsuguard `TG1`

## 1. Hiện trạng (đo 02/12/2026, CHỈ ngày sửa tệp + sổ hạn - không xem giá trị)

Windows cài lại 29/11, nhưng **ổ WSL giữ nguyên** ⇒ mọi tệp bí mật tạo trước 29/11 (thời `infatica_agent.exe` chạy trên Windows,
đọc được `\\wsl$`) vẫn đang dùng, chưa xoay:

| Nhóm | Tệp (`~/.config/tsudev/...` trừ khi ghi khác) | Ngày | Ai xoay |
| --- | --- | --- | --- |
| **Khoá ký phát hành** | `android/upload.jks` (upload Play), `keys/versions-signing-2026.env`, `keys/tsu-versions-2026.env`, `keys/id.env`, `doc-cccd.jks`, `signpath-applicant.json` | 17-27/11 | 👤 CHỈ chủ dự án (agent cấm xoay khoá ký) - từ thiết bị sạch, kèm phát hành chuyển khoá theo ADR của repo |
| Khoá RP/JWK | `sounddb/rp-private.jwk`, `~/.config/tsumind/qulythuchi-rp.jwk` | 20/11 | 👤 + phiên repo (sound-db, qulythuchi) theo quy trình xoay khoá có kid mới |
| Token nền tảng | `winget.env` (GitHub PAT), `virustotal.env`, `neon.env`, `resend.env`, `resend-wedding.env`, `keys/console*.env`, `keys/edge.env` | 23-26/11 | 👤 tạo mới trên dashboard → ghi đè tệp; thu hồi cũ SAU khi kiểm chứng |
| Tài khoản `gh` | OAuth "GitHub CLI" của 3 tài khoản còn trên máy (cấu hình từ 10/07) | trước 29/11 | 👤 `gh auth refresh` hoặc đăng nhập lại để cấp token mới, thu hồi grant cũ ở Settings → Applications |

Token tạo SAU 29/11 (`~/.config/tsumind/*` ngày 30/11-02/12, `lotus-share-ci`, `tsumind-workers-deploy`) không thuộc diện này.

## 2. Hệ quả

- tsuguard (phiếu TG1): phần cấm còn lại (khoá ký, build phát hành trên máy, repo Public) **GIỮ** tới khi phiếu này đóng.
- Thứ tự đề xuất: khoá ký Android + updater/versions (rủi ro chuỗi cung ứng cao nhất) → PAT winget + OAuth gh → JWK RP → token còn lại.
- Mỗi mục xoay xong: cập nhật sổ hạn (`so-han.py`), ghi ngày vào bảng này; phiên repo tạo phiếu `XK<n>` riêng nếu cần đổi mã.

## 3. Kết quả

### 3.1. Phân nhóm theo ADR-0019 (phiên bộ quy ước, 04/12/2026, chủ dự án ủy quyền xoay XK3)

Kiểm kê lại 04/12 (chỉ ngày tệp + tên khoá qua `noleak-inspect.py`, không xem giá trị):

| Bí mật | Nhóm | Hiện trạng / việc | Ai |
| --- | --- | --- | --- |
| `neon.env`, `resend.env` (`~/.config/tsudev`) | B/C | Tệp cũ đã mất, thay bằng `~/.config/tsumind/neon-tsumind.env` (03/12), `resend.env` (01/12, khoá chỉ gửi thư - đúng tối thiểu quyền, nên không liệt kê/thu hồi được khoá khác qua API) | 👤 xác nhận trên dashboard: Resend đã xoá khoá tạo trước 29/11; Neon đã đặt lại mật khẩu role sau 29/11 |
| `keys/edge.env`, `keys/console.env` | A | ✅ nhóm A ĐÃ XOAY 05/12/2026 (phiên tsumind báo; còn phiếu `XD-0007` về tuyên bố liên tục khoá). Phiếu con `XK-0001` ở `tsudev/logs/handover/` (mã đã hỗ trợ `EDGE_SIGNING_KEY_PREV`); `console-access.env` chỉ là định danh Access, không cần xoay | Phiên `tsudev` |
| `qulythuchi-rp.jwk` | A | ✅ `XK-0002` ĐÓNG 04/12/2026 (qulythuchi PR #117): khoá RP đã GỠ - bỏ máy chủ hoàn toàn theo ADR-0008 (ADR-0025 repo); còn phiếu `XD-0004` ở `tsudev` (NULL `rpPublicJwk` ở Neon) | Phiên `qulythuchi` |
| `sounddb/rp-private.jwk` | A | ✅ `XK-0003` ĐÓNG 04/12/2026 (sound-db PR #89): khoá RP đã GỠ - mã kênh RP gỡ, secret Worker `RP_PRIVATE_JWK` đã xoá, tệp khoá huỷ bằng `shred`; còn phiếu `XD-0005` ở `tsudev` (`OAuthClient.rpPublicJwk` của client `sounddb`) | Phiên `sound-db` |
| `resend-wedding.env` | C | Phiếu con `XK-0004` ở `wedding-sumy` (tài khoản khách) | 👤 tạo khoá + phiên `wedding-sumy` |
| `winget.env` (`WINGET_TOKEN`, PAT cổ điển) | C | ✅ XOAY 05/12/2026: PAT cổ điển `public_repo` của tài khoản RIÊNG `nttslinux` (không thuộc org - PAT fine-grained không mở được PR vào `microsoft/winget-pkgs`), đặt cho nơi thật sự dùng: tsudisk (Environment `packages`) + tsucontact; PAT cũ thu hồi qua `POST /credentials/revoke` (kiểm 401), tệp `shred`, sổ hạn hết 05/03/2027 | xong |
| `virustotal.env` (`VT_API_KEY`) | C | Dùng ở `app-la-ban/tools/build/kiem-virustotal.sh` + secret CI | tài khoản miễn phí KHÔNG có nút đặt lại ⇒ agent đã gửi yêu cầu hỗ trợ VirusTotal 05/12/2026 (email trả lời của tài khoản GitHub đăng nhập VT); chờ trả lời rồi 👤 Copy khoá mới, "bắt đầu VT". Lưu ý điều khoản khoá miễn phí cấm dùng trong quy trình thương mại; agent cập nhật tệp + secret |
| OAuth "GitHub CLI" của 3 tài khoản | C | ✅ XOAY 05/12/2026: cả 4 login (`tsudev-tsudev`, `dieuhanhcongviecxanuicam`, `nguyentrangtinhsu`, `tsumind-tsudev`) - chủ dự án chạy thu hồi từng token qua `POST /credentials/revoke` (HTTP 202; auto mode chặn agent tự gọi), agent `gh auth login --web` + chủ dự án nhập mã thiết bị; gỡ nhãn thừa `b4djl1h` (token cũ của `tsudev-tsudev`); `gh auth switch` về `tsumind-tsudev` sau mỗi lần đăng nhập; `kiem-tai-khoan-may.sh` OK. Bẫy: `gh auth login` tự đổi tài khoản active | xong |
| `android/upload.jks`, `keys/versions-signing-2026.env`, `keys/tsu-versions-2026.env`, `keys/id.env`, `doc-cccd.jks`, `signpath-applicant.json` | D | Giữ nguyên quy tắc: agent KHÔNG xoay | 👤 theo kế hoạch chuyển khoá từng repo (Play: yêu cầu đặt lại upload key) |

Đóng XK3 khi: 4 phiếu con `ĐÓNG`, các dòng 👤 nhóm C xong, nhóm D có kế hoạch được chủ dự án chốt.

### 3.2. Kiểm kê bổ sung (04/12/2026 chiều, chủ dự án ủy quyền làm tiếp)

- **Ngoài bảng 1, đã lộ**: `~/.config/tsudev/wedding-sumy.env.bak-20261123` (11/10) + `wedding-sumy/.env` (23/11), `.env.local` (17/07):
  DB, `ADMIN_PASSWORD`, `SESSION_SECRET`, Upstash, Turnstile, Resend ⇒ đã ghi vào `XK-0004` (mục 1b).
- **Phạm vi XK-0001 rộng hơn**: Worker `tsudev`, `tsudev-console`, `tsudev-id`, `tsudev-newsroom-cron` còn giữ khoá OAuth GitHub/Google,
  `INTERNAL_*`, `NEON_API_KEY`, `TELEGRAM_BOT_TOKEN`... (chỉ tên, qua API) ⇒ đã ghi vào `XK-0001` mục 1b kèm nhóm A/B/C và cách đặt bằng
  API với token tầng 1 (không `wrangler login`). `console-env-sync.sh` của repo đó còn dùng đăng nhập wrangler chung - sửa trong cùng Phase.
- `ubnd-oidc.env` (30/11, sau mốc) không thuộc diện; lưu ý tên `.env` nhưng nội dung là khoá PEM - phiên `ubnd*` nên đổi đuôi `.pem`.
- Chưa xoay được trong phiên này: nhóm A của `XK-0001` là thao tác production nhiều Worker + Render của repo khác ⇒ làm thành Phase riêng ở
  phiên `~/projects/tsudev` với ngữ cảnh mới (AGENT_PROTOCOL 4.2), không làm ở cuối ngữ cảnh phiên bộ quy ước.

