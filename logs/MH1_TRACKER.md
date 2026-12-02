# MH1 - Theo dõi mã hoá bí mật lúc lưu trữ

Phiếu gốc: `logs/handover/20261201-MH1_ma-hoa-du-lieu-bi-mat-luc-luu-tru-toan-he.md`. Phiếu con `logs/handover/20261201-MH1_ma-hoa-bi-mat-luc-luu-tru.md`
ở từng repo (chưa commit - repo con tự commit), phát 18:2x 01/12/2026 từ khảo sát chỉ siêu dữ liệu. Khảo sát gặp sự cố HARD STOP 4b
(`noleak-inspect` in nhầm bí mật thô, đã sửa #135) - xem phiếu XK2 app-la-ban, tsucwico.

| Repo | Nhóm | Việc chính | Phiếu | Trạng thái |
| --- | --- | --- | --- | --- |
| tsudev (tsumind) | A, B, C, D | 6 bản `.dump` chưa `.age` (2 tệp 644 trong repo) | MH1 | XONG: 7 dump mã hoá `age` (giải mã thử khớp sha256 cả 7), bản rõ đã `shred`; khoá `~/.config/tsumind/backup-age.env` - 👤 sao `AGE_IDENTITY` ra nơi ngoại tuyến |
| app-la-ban | A, B, C | XK2 xoay khoá quyền lợi prod (quyết: XOAY); jks + key.properties cùng thư mục; PEM bản rõ | MH1 + XK2 | ĐANG (02/12): keystore - mật khẩu → `~/.config/tsumind/app-la-ban-android.env`, ký thử khớp vân tay (#130); XK2 Worker hai khoá + cron mã hoá lại (#129), **staging đã xoay**, prod chờ gộp #129 (check "Quy ước tsudev" đỏ từ trước - URL `tsudev-org`). 👤 mã hoá 3 PEM (hook chặn `openssl` trên tệp khoá - lệnh ở phiếu con mục 5); `cf.env` hết hiệu lực |
| tsucwico | A, C | XK2 (quyết: GIỮ khoá updater); tách mật khẩu khỏi thư mục khoá | MH1 + XK2 | XONG (#138, XK2 đóng 02/12): mật khẩu → `~/.config/tsumind/tsucwico-updater.env` (bản cũ shred); `updater.key.age` khớp sha256; ký thử bằng `scripts/ky-updater.sh` đạt theo pubkey cũ. Sau khi chủ dự án sao `AGE_IDENTITY`: bản rõ đã shred, ký thử chỉ từ `.age` đạt - ĐÓNG |
| linux-packages | A | passphrase GPG RAW_TOKEN cạnh khoá | MH1 | XONG (02/12): chủ dự án sao lưu ra USB ⇒ thêm bản `/mnt/e/tsudev-sao-luu/tsudev-pkg-gpg-20261202.tar.age` (giải mã thử khớp, đủ 2 khoá), rồi shred + xoá `~/.tsudev-pkg-gpg` khỏi máy. bản rõ E: `disk-D/.vscode/.tsudev-pkg-gpg` đã so khớp `.age` rồi xoá |
| qulythuchi | A, B | 2 `.pass` RAW_TOKEN cạnh keystore; JWK riêng | MH1 | XONG (#111): `.pass` → `~/.config/tsumind/qulythuchi-android-*.env`, `keytool -storepass:env`, vân tay khớp |
| lotus-share | A, B | jks + key.properties cùng thư mục; identity.pem; symlink hỏng | MH1 | XONG (02/12, #139 đã gộp theo lệnh chủ dự án): mật khẩu → `~/.config/tsumind/lotus-share-android.env`, vân tay khớp, ký thử đạt, `key.properties` đã shred; `identity.pem` 600/700 đạt; symlink không hỏng |
| sound-db | A, B | jks + env cùng thư mục; JWK riêng | MH1 | XONG (#86): mật khẩu keystore → `~/.config/tsumind/sound-db-upload.env`, ký thử trước/sau cùng chứng chỉ, không xoay |
| tsudisk | A, B | jks; tệp token thô cũ | MH1 | XONG (02/12): `doc-cccd.jks` thuộc UBND (cccd-reader) - ngoài phạm vi; `winget.env` đạt; `token1.txt` không còn tồn tại; ký bằng Sigstore keyless |
| tsutramon | A, C | xác nhận không bản rõ khoá ECDSA | MH1 | XONG (#125): 49 tệp khoá so khoá công khai - 0 trùng; backup gitleaks sạch |
| tsufiles | A, D | settings.json 644 | MH1 | XONG (#165/#167/#169): khoá ký PKCS#8 mã hoá AES-256 (không cần `age`), app ghi dữ liệu 600/700 |
| tsuguard | D | kiểm history.anchor.json | MH1 | XONG (02/12): anchor chỉ hash/mac/seq (không bí mật); khoá lịch sử bọc DPAPI; mọi tệp 600/700 |
| tsuswico | A, B | `.env` KEY=VALUE/600 | MH1 | XONG (#110): Sigstore keyless, CHƯA có SignPath/Authenticode; deploy bằng token hạ tầng (→ TK1) |
| tsu2015, tsuscan, tsucontact, tsumind-infra | B | `.env` KEY=VALUE/600 | MH1 | XONG (02/12): không tệp bí mật trong repo; mọi `~/.config/tsumind/*.env` KEY=VALUE/600/700; sao lưu E: chỉ `.age` |
| game-kit (+5 game, nuicam3d) | B | `.env`, bản clone trùng | MH1 | XONG (game-kit #19): không tệp bí mật trong repo; `ban-do-3d` là symlink |

Không có việc: homebrew-tap, scoop-bucket, tsudev-org-dotgithub, tsudev-ui-flutter, tsulink. Ngoài phạm vi (khách/UBND): chỉ ghi nhận, không phát.
`age` 1.2.1 + `minisign` 0.12 đã có ở `~/.local/bin` (sound-db cài 01/12 bằng `apt-get download` + kiểm SHA-256 với chỉ mục apt đã ký, không cần sudo).

**Mẫu tham chiếu khoá ký không cần `age`** (tsufiles #167/#169): khoá ký giữ dạng PKCS#8 mã hoá (AES-256, PBKDF2 200000) - openssl/.NET đọc thẳng,
không giải mã ra tệp tạm; passphrase ở tệp `KEY=VALUE` 600/700 khác nơi với khoá; script ký từ chối tệp sai quyền hoặc nằm trên `/mnt`.

**UBND (02/12, theo lệnh trực tiếp của chủ dự án)**: bản rõ `/mnt/e/tsudev-sao-luu/ubnd-app-khoa/` → `ubnd-app-khoa-20261202.tar.age` (giải mã thử khớp
từng byte, khoá khớp `~/.ubnd-app`, pub khớp `tauri.conf.json`), bản rõ đã ghi đè + xoá; phiếu ubnd-app XK5 ĐÓNG (chưa commit - repo UBND tự commit).
`~/.config/tsudev/doc-cccd.jks` (600) của UBND - chỉ ghi nhận. Bẫy: uutils `shred -u` panic trên NTFS sau khi ghi đè ⇒ dùng `shred -n 3 -z` rồi `rm`.
Phiếu con đã điền mục 4 nhưng CHƯA commit ở các repo con (repo con tự commit khi có phiên).

## Quét sao lưu dạng rõ trên ổ Windows (02/12/2026, chủ dự án ủy quyền toàn phần)

Quét theo tên tệp (không đọc nội dung) `/mnt/c/Users/*` (trừ AppData), `/mnt/d`, `/mnt/e`, `/mnt/g`. Không thấy dấu hiệu đồng bộ đám mây trên E: ⇒ không
có căn cứ xoay khoá (xoay khoá APT/RPM, keystore, updater sẽ làm hỏng máy người dùng đã cài). Mỗi mục: `tar` → `age -r $AGE_RECIPIENT` →
giải mã thử khớp TỪNG BYTE + so từng tệp → `shred -n 3 -z` + `rm` (uutils `shred -u` panic trên NTFS). `AGE_IDENTITY` đã có bản ngoại tuyến
(STATE dòng 209). Ghi chú chỗ mới: `E:\disk-D\.vscode\DA-CHUYEN-SANG-AGE-20261202.txt`.

| Bản rõ cũ | `.age` mới (`/mnt/e/tsudev-sao-luu/`) | Dự án |
| --- | --- | --- |
| `disk-D/.vscode/.tsudev-pkg-gpg` | `tsudev-pkg-gpg-20261202.tar.age` | linux-packages |
| `disk-D/.vscode/.app-la-ban` (jks, key.properties, symbols, email kiểm thử) | `app-la-ban-khoa-20261202.tar.age` | app-la-ban |
| `disk-D/.vscode/.qulythuchi` (2 jks + 2 `.pass`, JWK, SA Google) | `qulythuchi-khoa-20261202.tar.age` | qulythuchi |
| `disk-D/.vscode/.tsudev-lotus` | `lotus-share-khoa-20261202.tar.age` | lotus-share |
| `disk-D/.vscode/.tsuscan`, `E:/khoa-tsudev` (khoá ký model) | `tsuscan-khoa-vscode-…`, `tsuscan-khoa-tsudev-20261202.tar.age` | tsuscan |
| `disk-D/.config/khoa-sound-db` | `sound-db-khoa-20261202.tar.age` | sound-db |
| `disk-D/.config/virustotal` | `virustotal-20261202.tar.age` | dùng chung |
| `disk-D/.vscode/.Google Cloud Console` (SA `tsudev-com-*`) | `google-cloud-console-khoa-20261202.tar.age` | dùng chung |
| `disk-D/.vscode/.anhoa-sao-luu` (dump `.gpg` + mật khẩu cạnh) | `anhoa-sao-luu-20261202.tar.age` | ngoài danh sách repo |
| `disk-D/.vscode/.b4djl1h-cmdb` (TLS key, keystore + mật khẩu) | `b4djl1h-cmdb-khoa-20261202.tar.age` | ngoài danh sách repo |
| `disk-D/.vscode/.ubnd` (khoá ký release/versions), `ubnd-mat-khau-A-cong.txt` | `ubnd-khoa-ky-…`, `ubnd-mat-khau-a-cong-20261202.tar.age` | UBND |
| `C:/Users/tsumind/Downloads/ubnd-dong-bo-sheet-*.json` (SA Google) | `ubnd-dong-bo-sheet-sa-20261202.tar.age` | UBND |
| `E:/tsudev-sao-luu/ubnd-app-khoa/` | `ubnd-app-khoa-20261202.tar.age` | ubnd-app (XK5 đóng) |

**👤 Còn lại cho chủ dự án (agent KHÔNG tự làm):**
1. ⛔ HARD STOP 4a: `E:/tsudev-backup.key` + bản giống hệt trên điện thoại (`C:/Users/tsumind/CrossDevice/OPPO Reno2 F/storage/Download/age-key/`) là một
   khoá `age` thô, KHÁC `backup-age.env` (đã thử: không mở được `.age` mới). Có thể là khoá mở các `.age` cũ (`khoa-render-20261115`, `truoc-drop-20261105`,
   `truoc-p1-20261114`). Chép vào trình quản lý mật khẩu, rồi xoá khỏi thư mục Download điện thoại và gốc ổ E:. Đừng xoá trước khi xác định nó mở tệp nào.
2. `E:/disk-D/.vscode/quansu-bi-mat/` (8 tệp): agent không liệt kê, không mở, không mã hoá. Nếu là tài liệu thuộc bí mật nhà nước thì không được lưu trên
   máy kết nối Internet - chủ dự án tự xử lý theo quy định.
3. Khoá service account Google (`tsudev-com-3c28a460…`, `tsudev-com-f98bde88…`, `ubnd-dong-bo-sheet-b877b283…`) là khoá dài hạn từng nằm dạng rõ: vào
   Google Cloud Console xoá khoá nào không còn dùng (ADR-0003 ưu tiên thông tin xác thực ngắn hạn).
4. NTFS không bảo đảm ghi đè thật (nhật ký, Shadow Copy, Thùng rác): coi các bản rõ cũ là đã từng nằm trên đĩa Windows; xoay khoá chỉ khi ổ E: từng đồng bộ
   đám mây, cắm máy khác, hoặc bị mất.

