# PHIẾU - XK3: giai đoạn B (xoay bí mật) CHƯA làm - bí mật có từ thời máy nhiễm vẫn còn nguyên trên WSL

- **Mã phiếu**: 20261202-XK3 - **Từ/Đến**: phiên điều phối → chủ dự án + phiên repo sở hữu - **Trạng thái**: MỞ - **Mức**: CAO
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

-
