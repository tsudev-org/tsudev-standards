# MH1 - Theo dõi mã hoá bí mật lúc lưu trữ

Phiếu gốc: `logs/handover/20261201-MH1_ma-hoa-du-lieu-bi-mat-luc-luu-tru-toan-he.md`. Phiếu con `logs/handover/20261201-MH1_ma-hoa-bi-mat-luc-luu-tru.md`
ở từng repo (chưa commit - repo con tự commit), phát 18:2x 01/12/2026 từ khảo sát chỉ siêu dữ liệu. Khảo sát gặp sự cố HARD STOP 4b
(`noleak-inspect` in nhầm bí mật thô, đã sửa #135) - xem phiếu XK2 app-la-ban, tsucwico.

| Repo | Nhóm | Việc chính | Phiếu | Trạng thái |
| --- | --- | --- | --- | --- |
| tsudev (tsumind) | A, B, C, D | 6 bản `.dump` chưa `.age` (2 tệp 644 trong repo) | MH1 | XONG: 7 dump mã hoá `age` (giải mã thử khớp sha256 cả 7), bản rõ đã `shred`; khoá `~/.config/tsumind/backup-age.env` - 👤 sao `AGE_IDENTITY` ra nơi ngoại tuyến |
| app-la-ban | A, B, C | XK2 xoay khoá quyền lợi prod (quyết: XOAY); jks + key.properties cùng thư mục; PEM bản rõ | MH1 + XK2 | đã phát |
| tsucwico | A, C | XK2 (quyết: GIỮ khoá updater); tách mật khẩu khỏi thư mục khoá | MH1 + XK2 | XONG (#138, XK2 đóng 02/12): mật khẩu → `~/.config/tsumind/tsucwico-updater.env` (bản cũ shred); `updater.key.age` khớp sha256; ký thử bằng `scripts/ky-updater.sh` đạt theo pubkey cũ. Sau khi chủ dự án sao `AGE_IDENTITY`: bản rõ đã shred, ký thử chỉ từ `.age` đạt - ĐÓNG |
| linux-packages | A | passphrase GPG RAW_TOKEN cạnh khoá | MH1 | đã phát |
| qulythuchi | A, B | 2 `.pass` RAW_TOKEN cạnh keystore; JWK riêng | MH1 | XONG (#111): `.pass` → `~/.config/tsumind/qulythuchi-android-*.env`, `keytool -storepass:env`, vân tay khớp |
| lotus-share | A, B | jks + key.properties cùng thư mục; identity.pem; symlink hỏng | MH1 | đã phát |
| sound-db | A, B | jks + env cùng thư mục; JWK riêng | MH1 | XONG (#86): mật khẩu keystore → `~/.config/tsumind/sound-db-upload.env`, ký thử trước/sau cùng chứng chỉ, không xoay |
| tsudisk | A, B | jks; tệp token thô cũ | MH1 | đã phát |
| tsutramon | A, C | xác nhận không bản rõ khoá ECDSA | MH1 | XONG (#125): 49 tệp khoá so khoá công khai - 0 trùng; backup gitleaks sạch |
| tsufiles | A, D | settings.json 644 | MH1 | XONG (#165/#167/#169): khoá ký PKCS#8 mã hoá AES-256 (không cần `age`), app ghi dữ liệu 600/700 |
| tsuguard | D | kiểm history.anchor.json | MH1 | đã phát |
| tsuswico | A, B | `.env` KEY=VALUE/600 | MH1 | XONG (#110): Sigstore keyless, CHƯA có SignPath/Authenticode; deploy bằng token hạ tầng (→ TK1) |
| tsu2015, tsuscan, tsucontact, tsumind-infra | B | `.env` KEY=VALUE/600 | MH1 | đã phát |
| game-kit (+5 game, nuicam3d) | B | `.env`, bản clone trùng | MH1 | XONG (game-kit #19): không tệp bí mật trong repo; `ban-do-3d` là symlink |

Không có việc: homebrew-tap, scoop-bucket, tsudev-org-dotgithub, tsudev-ui-flutter, tsulink. Ngoài phạm vi (khách/UBND): chỉ ghi nhận, không phát.
`age` 1.2.1 + `minisign` 0.12 đã có ở `~/.local/bin` (sound-db cài 01/12 bằng `apt-get download` + kiểm SHA-256 với chỉ mục apt đã ký, không cần sudo).

**Mẫu tham chiếu khoá ký không cần `age`** (tsufiles #167/#169): khoá ký giữ dạng PKCS#8 mã hoá (AES-256, PBKDF2 200000) - openssl/.NET đọc thẳng,
không giải mã ra tệp tạm; passphrase ở tệp `KEY=VALUE` 600/700 khác nơi với khoá; script ký từ chối tệp sai quyền hoặc nằm trên `/mnt`.
