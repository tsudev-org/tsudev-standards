# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - KN: ổ C đầy vì bản build trong VHDX WSL - quy ước chống đầy cho mọi repo

- **Mã phiếu**: KN-0016

- **Loại**: KN (kinh nghiệm dùng lại được, tác động toàn hệ)
- **Từ**: `tsudisk` (phiên tsudisk-1c, 04/12/2026, chủ dự án ủy quyền chọn phương án)
- **Tới**: bộ quy ước `tsumind-standards` (phiên điều phối) ⇒ lan xuống mọi repo qua sync
- **Trạng thái**: ĐÓNG (phần bộ quy ước)
- **Liên quan**: phiếu DD1 26/11 (`tsucwico/logs/handover/20261126-DD1_don-o-dia-toan-may.md`, mục 3 chưa làm), AKB `LES-20261126-2231-b6f6`

> **⛔ ĐÍNH CHÍNH 04/12/2026 (tsudisk báo lại, phiên bộ quy ước ghi)**: KHÔNG bật sparse VHD, KHÔNG chạy `bat-sparse-wsl.ps1`, không đưa vào
> bộ quy ước. Script vi phạm `DISK_AND_WSL_SAFETY.md` (ổ C trống dưới 15%, không `wsl --export` trước, chờ cố định 5 giây); theo tsudisk, sparse
> VHD còn thử nghiệm và từng bị chặn vì nguy cơ hỏng dữ liệu. tsudisk đã xoá script, chưa ai chạy. Các dòng liên quan bên dưới đã gạch bỏ.

## 1. Bối cảnh (số đo 04/12/2026)

- Ổ C 390 GB còn trống 37 GB. `ext4.vhdx` của WSL Ubuntu nặng **262 GB** trên C; trong WSL dùng 255 GB, trong đó `~/projects` 193 GB.
- 188 GB là thư mục build/thư viện đã bị `.gitignore` (0 tệp git theo dõi): `target/` Rust ~165 GB (tsuscan 43, tsutmylink 37, tsulink 29,
  tsucwico 11, ubnd-app 7,5, tsuguard 13, lotus-share 5), .NET `bin/obj` tsufiles ~12 GB, `node_modules` ~20 GB.
- Gần như toàn bộ là bản build của 4 ngày gần nhất ⇒ chủ dự án yêu cầu KHÔNG xoá (tốn thời gian build lại). Sau DD1 (26/11, dọn 30 GB)
  VHDX đã phình lại đầy trong ~8 ngày: dọn một lần không đủ, cần chặn phình.
- VHDX chưa ở chế độ thưa (thuộc tính `Archive`, không `SparseFile`) ⇒ dọn trong WSL KHÔNG trả dung lượng cho ổ C.

## 2. Việc / đề xuất cụ thể

- ~~👤 Chủ dự án chạy script bật sparse VHD~~ - **HUỶ**, xem đính chính đầu phiếu.
- [x] Bộ quy ước thêm mục "Chống đầy ổ đĩa máy dev" (gợi ý `FREE_TIER_STACK.md` hoặc `TESTING_QUALITY.md`), MUST cho repo Rust:
      - `Cargo.toml` workspace: `[profile.dev] debug = "line-tables-only"` (giữ số dòng trong backtrace, `target/debug` nhỏ ~40-60%);
        `[profile.dev.package."*"] debug = false` (thư viện phụ thuộc không cần debuginfo). Repo cần gỡ lỗi sâu thì ghi lý do trong `AGENTS.md`.
      - Fuzz: `fuzz/target` chỉ giữ một target triple; `cargo fuzz` xong việc dài ⇒ `cargo clean --manifest-path fuzz/Cargo.toml` nếu > 3 GB.
      - Build chéo (`x86_64-pc-windows-msvc`, `aarch64-linux-android`) chỉ khi phát hành; xong ⇒ `cargo clean --target <triple>`.
      - Repo không ai làm > 14 ngày ⇒ `cargo clean` toàn bộ (ghi STATE).
- [x] Mọi repo: worktree `.claude/worktrees/*`, `ubnd-wt-*`, `.wt-*` xong việc phải `git worktree remove` (mỗi cái kéo theo `target/`/`node_modules` riêng).
- [x] Ghi vào `AGENT_PROTOCOL.md` đóng phiên: "dọn build của nhánh đã gộp" không bắt buộc, nhưng KHÔNG để lại worktree.

## 3. Bằng chứng

- `git check-ignore` trên 90 thư mục build > 50 MB: IGNORED 188,3 GB; TRACKED 0; UNTRACKED 0.
- Đã cài trên máy (ngoài repo): `~/.local/bin/tsu-don-build` + systemd user timer `tsu-don-build.timer` (Chủ nhật 12:00): `cargo sweep --time 14`
  + `--installed` cho mọi `target/` (bỏ qua `.claude/worktrees`, bỏ qua khi đang có cargo/rustc/dotnet build). Đính chính: không còn dọn
  `%TEMP%` Windows và `fstrim`. Nhật ký `~/.local/state/tsu-don-build.log`.

## 4. Bài học rút ra

- **(Giả thuyết, CHƯA kiểm chứng) `cargo sweep --dry-run` phá tín hiệu của chính nó**: nó đọc tệp fingerprint ⇒ với mount `relatime` atime được làm mới ⇒ lần chạy thật ngay
  sau báo "Cleaned 46 KiB" dù dry-run vừa báo 5,75 GiB. Muốn dọn theo tuổi: chạy thẳng (không dry-run), hoặc dùng `--time` lớn.
- Dọn trong WSL không làm nhỏ VHDX ⇒ không hứa "trả lại ổ C". Thu nhỏ VHDX chỉ theo `DISK_AND_WSL_SAFETY.md` D1-D2.
- Dọn một lần chỉ mua được ~1 tuần với 6-8 repo Rust hoạt động song song; phải chặn ở nguồn (debuginfo, worktree, build chéo).

## 5. Phương án và lý do

Không xoá bản build gần đây theo yêu cầu chủ dự án; `debug = "line-tables-only"` là cách giảm lớn nhất mà không mất khả năng đọc backtrace;
sửa `Cargo.toml` là việc của agent từng repo ⇒ đi qua bộ quy ước (không sửa hộ repo khác).

## 6. Tiêu chí xong

- ~~Ổ C trống >= 100 GB sau khi bật sparse~~ (huỷ); các repo Rust build lại với profile mới; bộ quy ước có mục chống đầy; repo Rust đã sync áp dụng.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `DISK_AND_WSL_SAFETY.md` mục 6 (bộ quy ước v13.32.0), gồm profile Rust, fuzz, build chéo, worktree và mốc 14 ngày. Khác đề nghị:
  dọn khi đóng phiên là `MUST` theo yêu cầu chủ dự án 04/12/2026. Từng repo Rust áp profile khi đồng bộ bản này.
- **Ngày**: 04/12/2026
