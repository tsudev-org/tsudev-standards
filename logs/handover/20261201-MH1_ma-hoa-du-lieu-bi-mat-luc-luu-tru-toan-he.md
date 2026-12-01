# PHIẾU - MH1: mã hoá mọi khoá/bí mật lúc lưu trữ, toàn hệ sinh thái TsuMIND

- **Mã phiếu**: 20261201-MH1 - **Từ**: phiên `tsufiles` (tsufiles-7b), theo yêu cầu trực tiếp của chủ dự án 01/12/2026
- **Đến**: phiên điều phối TsuMIND ⇒ giao phiếu con cho agent của MỌI repo trong `~/projects` (như AM1)
- **Trạng thái**: MỞ - chờ phiên điều phối phát phiếu
- **Căn cứ**: `SECURITY_BASELINE.md` 12.1-12.4 (Zero Secret Exposure, bảo vệ lúc lưu trữ, phát hiện -> báo -> xoay)
- **Lời chủ dự án**: "giao cho agent của tất cả dự án/project thuộc hệ sinh thái TsuMIND thực hiện mã hoá tất cả dữ liệu/file
  cần thiết nhằm đảm bảo an toàn tuyệt đối bảo mật cho tất cả dự án/project"

## 1. Phạm vi (mỗi repo tự kiểm kê, chỉ tên + siêu dữ liệu)

| Nhóm | Ví dụ | Đích |
| --- | --- | --- |
| A. Khoá ký phát hành | updater (ECDSA/Ed25519/minisign/Tauri), keystore APK/AAB, code signing, GPG ký APT/RPM, khoá Sparkle | Khoá bí mật **mã hoá bằng passphrase** (PKCS#8 AES-256 + PBKDF2 >= 200000 vòng; keystore có mật khẩu mạnh; GPG có passphrase). **CÙNG khoá** - KHÔNG xoay |
| B. Token/API key `.env` | `~/.config/tsumind/*.env`, `.dev.vars`, `.env` trong repo (gitignore) | Linux disk, tệp 600 / thư mục 700, `KEY=VALUE`; không bản rõ trên `/mnt/c|d|e` hay đám mây |
| C. Bản sao lưu | `/mnt/e/tsudev-sao-luu/**`, OneDrive, Google Drive, USB | Chỉ dạng mã hoá (`age -p` -> `.age`, hoặc PKCS#8/keystore đã mã hoá + passphrase để NƠI KHÁC) |
| D. Dữ liệu người dùng D3 | DB cục bộ, tệp xuất có thông tin cá nhân | Theo phân loại D3 của repo; không đưa ra đám mây bản rõ |

## 2. Quy trình cho agent mỗi repo

1. Kiểm kê: `python3 ~/.claude/hooks/noleak-inspect.py <tệp>` (KHÔNG `cat/grep/Read` tệp bí mật). Khoá PEM: chỉ xem dòng
   đầu `head -1` (`BEGIN ENCRYPTED PRIVATE KEY` = đã mã hoá; `BEGIN PRIVATE KEY`/`EC PRIVATE KEY`/`RSA PRIVATE KEY`/OpenSSH
   không passphrase = bản rõ).
2. Mã hoá khoá bản rõ (nhóm A), không in passphrase:
   - Sinh passphrase ngẫu nhiên vào `~/.config/tsumind/<repo>-khoa-<ten>.env` (600) bằng `openssl rand` trong shell, rồi
     `set -a; . <tệp>; set +a`.
   - PEM: `openssl pkcs8 -topk8 -in <bản rõ> -v2 aes-256-cbc -v2prf hmacWithSHA256 -iter 200000 -passout env:<BIẾN> -out <tên>.enc.pem`.
   - Keystore Android: đổi sang mật khẩu mạnh bằng `keytool -storepasswd`/`-keypasswd`, mật khẩu qua tệp `.env` như trên.
3. **Kiểm chứng TRƯỚC khi xoá bản rõ**: khoá công khai của bản mã hoá trùng khoá công khai đang nhúng trong app; ký thử bằng
   ĐÚNG công cụ phát hành (script ký của repo, cả .NET/Node/Gradle nếu có) và tự xác minh chữ ký. Chỉ khi đạt mới
   `shred -u` bản rõ. Không đạt ⇒ dừng, giữ bản rõ, báo chủ dự án.
4. Cập nhật script ký (đường dẫn mặc định, đọc passphrase qua `env:`/biến, không qua argv) và tài liệu phát hành của repo.
5. Bản sao lưu bản rõ (nhóm C) ⇒ KHÔNG tự xoá ổ ngoài/đám mây; lập phiếu `logs/handover/YYYYMMDD-XK<n>_*.md` (mẫu
   `XOAY_KHOA.md`) và báo chủ dự án.
6. PR riêng mỗi repo, ghi một dòng vào `logs/STATE.md`; việc chủ dự án làm (cất passphrase vào trình quản lý mật khẩu,
   xoá bản trên đám mây) ghi 👤.

## 3. Cấm

- Xoay/tạo khoá ký phát hành mới (CLAUDE.md mục 7) - chỉ mã hoá lại CÙNG khoá. Đổi khoá công khai trong app = sai phiếu.
- In/ghi giá trị bí mật, kể cả một phần; để passphrase cùng nơi với khoá trên đám mây.
- Đụng tệp do công cụ tự quản (vd. `~/.supabase/access-token`, `~/.config/gh/hosts.yml`, keyring `wrangler`).
- `shred` bản rõ trước bước 3.

## 4. Mẫu đã làm (tsufiles, 01/12/2026)

- Khoá chính updater: mã hoá PKCS#8, khoá công khai không đổi, ký thử bằng `tools/sign-checksums-vn.sh` + .NET
  `ImportFromEncryptedPem` đạt, bản rõ đã `shred -u` (PR tsufiles #165).
- Khoá dự phòng (vòng khoá UQ3, #161) mã hoá ngay từ khi tạo.
- Bài học (phiếu tsufiles XK1): chủ dự án chép khoá mã hoá **cùng tệp passphrase bản rõ** lên một OneDrive ⇒ mã hoá vô
  nghĩa. Mọi repo hướng dẫn rõ: tệp khoá và passphrase ở HAI nơi; passphrase vào trình quản lý mật khẩu.
- Máy chưa cài `age` ⇒ phiên điều phối đề nghị chủ dự án `sudo apt install age` (agent không tự sudo).

## 5. Kết quả (phiên điều phối điền)

| Repo | Phiếu con | Khoá/tệp đã mã hoá | XK mở | PR |
| --- | --- | --- | --- | --- |
| tsufiles | (đã làm) | khoá chính + khoá dự phòng updater | XK1 | #165 |
