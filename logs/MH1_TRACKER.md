# MH1 - Theo dõi mã hoá bí mật lúc lưu trữ

Phiếu gốc: `logs/handover/20261201-MH1_ma-hoa-du-lieu-bi-mat-luc-luu-tru-toan-he.md`. Phiếu con `logs/handover/20261201-MH1_ma-hoa-bi-mat-luc-luu-tru.md`
ở từng repo (chưa commit - repo con tự commit), phát 18:2x 01/12/2026 từ khảo sát chỉ siêu dữ liệu. Khảo sát gặp sự cố HARD STOP 4b
(`noleak-inspect` in nhầm bí mật thô, đã sửa #135) - xem phiếu XK2 app-la-ban, tsucwico.

| Repo | Nhóm | Việc chính | Phiếu | Trạng thái |
| --- | --- | --- | --- | --- |
| tsudev (tsumind) | A, B, C, D | 6 bản `.dump` chưa `.age` (2 tệp 644 trong repo) | MH1 | XONG: 7 dump mã hoá `age` (giải mã thử khớp sha256 cả 7), bản rõ đã `shred`; khoá `~/.config/tsumind/backup-age.env` - 👤 sao `AGE_IDENTITY` ra nơi ngoại tuyến |
| app-la-ban | A, B, C | XK2 xoay khoá quyền lợi prod (quyết: XOAY); jks + key.properties cùng thư mục; PEM bản rõ | MH1 + XK2 | đã phát |
| tsucwico | A, C | XK2 (quyết: GIỮ khoá updater); tách mật khẩu khỏi thư mục khoá | MH1 + XK2 | XONG (#138, XK2 đóng 02/12): mật khẩu → `~/.config/tsumind/tsucwico-updater.env` (bản cũ shred); `updater.key.age` khớp sha256; ký thử bằng `scripts/ky-updater.sh` đạt theo pubkey cũ. Sau khi chủ dự án sao `AGE_IDENTITY`: bản rõ đã shred, ký thử chỉ từ `.age` đạt - ĐÓNG |
| linux-packages | A | passphrase GPG RAW_TOKEN cạnh khoá | MH1 | XONG (02/12): chủ dự án sao lưu ra USB ⇒ thêm bản `/mnt/e/tsudev-sao-luu/tsudev-pkg-gpg-20261202.tar.age` (giải mã thử khớp, đủ 2 khoá), rồi shred + xoá `~/.tsudev-pkg-gpg` khỏi máy. 👤 còn bản rõ `/mnt/e/disk-D/.vscode/.tsudev-pkg-gpg` (NTFS 777) |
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

