# MH1 - Theo dõi mã hoá bí mật lúc lưu trữ

Phiếu gốc: `logs/handover/20261201-MH1_ma-hoa-du-lieu-bi-mat-luc-luu-tru-toan-he.md`. Phiếu con `logs/handover/20261201-MH1_ma-hoa-bi-mat-luc-luu-tru.md`
ở từng repo (chưa commit - repo con tự commit), phát 18:2x 01/12/2026 từ khảo sát chỉ siêu dữ liệu. Khảo sát gặp sự cố HARD STOP 4b
(`noleak-inspect` in nhầm bí mật thô, đã sửa #135) - xem phiếu XK2 app-la-ban, tsucwico.

| Repo | Nhóm | Việc chính | Phiếu | Trạng thái |
| --- | --- | --- | --- | --- |
| tsudev (tsumind) | A, B, C, D | 6 bản `.dump` chưa `.age` (2 tệp 644 trong repo) | MH1 | đã phát |
| app-la-ban | A, B, C | XK2 xoay khoá quyền lợi prod (quyết: XOAY); jks + key.properties cùng thư mục; PEM bản rõ | MH1 + XK2 | đã phát |
| tsucwico | A, C | XK2 (quyết: GIỮ khoá updater); tách mật khẩu khỏi thư mục khoá | MH1 + XK2 | đã phát |
| linux-packages | A | passphrase GPG RAW_TOKEN cạnh khoá | MH1 | đã phát |
| qulythuchi | A, B | 2 `.pass` RAW_TOKEN cạnh keystore; JWK riêng | MH1 | đã phát |
| lotus-share | A, B | jks + key.properties cùng thư mục; identity.pem; symlink hỏng | MH1 | đã phát |
| sound-db | A, B | jks + env cùng thư mục; JWK riêng | MH1 | đã phát |
| tsudisk | A, B | jks; tệp token thô cũ | MH1 | đã phát |
| tsutramon | A, C | xác nhận không bản rõ khoá ECDSA | MH1 | đã phát |
| tsufiles | D | settings.json 644 | MH1 | đã phát (MH1 chính đã xong #165) |
| tsuguard | D | kiểm history.anchor.json | MH1 | đã phát |
| tsu2015, tsuswico, tsuscan, tsucontact, tsumind-infra | B | `.env` KEY=VALUE/600 | MH1 | đã phát |
| game-kit (+5 game, nuicam3d) | B | `.env`, bản clone trùng | MH1 | đã phát |

Không có việc: homebrew-tap, scoop-bucket, tsudev-org-dotgithub, tsudev-ui-flutter, tsulink. Ngoài phạm vi (khách/UBND): chỉ ghi nhận, không phát.
Chặn chung: máy chưa có `age`/`minisign` (👤 `sudo apt install age minisign`).
