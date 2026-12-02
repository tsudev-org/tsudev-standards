# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Bản chạy trong WSL đóng trong gói Windows đã ký (ứng viên mẫu chung cho ADR-0009)

- **Mã phiếu**: 20261202-KN1
- **Từ**: tsuguard (phiên `tsuguard`) - **Đến**: tsumind-standards
- **Thời điểm**: 22:50 02/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Ưu tiên / hạn**: vừa - trước bản quy ước kế tiếp sửa ADR-0009
- **AKB**: DEC-20261202-2244-3281 (quyết định), LES-20261202-2244-a761 (bài học cài cho máy dev), ISS-20261202-2236-d8d9 (lỗi userinfo cổng egress - đã sửa ở 71d129b)

## 1. Bối cảnh

ADR-0009 dừng phát hành Linux nhưng không nói gì về WSL. Tsu Guard là sản phẩm Windows; người dùng Windows (gồm cả máy chủ dự án)
để mã nguồn trong WSL, nên cổng Git, hook Claude Code và daemon phải chạy BÊN TRONG WSL thì mới bảo vệ được. Phiên điều phối tạm
xác định: phát triển và test phần WSL thì tiếp tục, còn mọi gói/tệp Linux đưa ra ngoài thì vẫn dừng tới khi chốt kênh phân phối.
Chủ dự án ủy quyền toàn phần nên phiên tsuguard đã chốt kênh bằng ADR-0011.

## 2. Việc / đề xuất cụ thể

- [ ] Xem xét đưa vào ADR-0009 (hoặc `PACKAGING.md`) một mục chung "Sản phẩm Windows có phần chạy trong WSL", theo cách làm dưới đây.
- [ ] Ghi rõ: binary Linux đóng TRONG gói Windows đã ký, đặt vào thư mục người dùng của WSL ⇒ KHÔNG tính là "phát hành Linux".
  Asset `linux-*` riêng, `.deb`/`.rpm`, kho APT thì VẪN tính.

Cách làm (ADR-0011 của tsuguard):

1. CI (không phải máy dev) dựng `x86_64-unknown-linux-musl` tĩnh, chạy được trên mọi bản WSL, không phụ thuộc glibc.
2. Gói `.exe`/winget/Scoop đã ký Authenticode mang `wsl/<app>` + `wsl/SHA256`. Bản kê phiên bản (E1) chỉ có MỘT mục Windows.
3. `<app>.exe wsl install [--distro]`: `wsl.exe -l -q` ⇒ chép qua `\\wsl.localhost\<bản>\home\<user>\.local\bin\` (không sudo,
   không `/usr`), kiểm sha256 sau khi chép, rồi gọi bước cài trong WSL.
4. Updater Windows cài xong ⇒ `wsl sync` mọi bản WSL đã đăng ký. Bản Linux không tự cập nhật, không dùng mạng (ADR-0008).
5. Gỡ: `wsl uninstall` trong từng bản WSL rồi mới gỡ Windows.

## 3. Bằng chứng

- `tsumind-org/tsuguard` PR #11, commit `720508f`: `docs/adr/0011-phan-phoi-ban-wsl-qua-goi-windows.md`, `docs/ARCHITECTURE.md` mục 6.
- Máy chủ dự án đang chạy thật phần WSL (bản tự dựng cục bộ, không phân phối): hook Claude Code + daemon `systemd --user`.

## 4. Bài học rút ra

- Một kênh, một chữ ký, một bản kê: tránh hai đường cập nhật và tránh dạy người dùng thói quen `curl | sh`.
- Musl tĩnh thì bỏ được ma trận phiên bản glibc của từng bản WSL.
- Với máy dev đang tự bảo vệ mình: cài bằng `cargo install --locked` vào `~/.cargo/bin`, KHÔNG trỏ hook vào `target/debug` của repo
  (`cargo clean` là mất bảo vệ, và agent sửa repo cũng sửa luôn mã đang canh chính nó).
- Cổng quét URL phải bỏ phần `userinfo@` trước khi tách host (lỗi đã sửa ở 71d129b).

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Asset `linux-*` riêng trong Release | Đơn giản | Là phát hành Linux; hai kênh ký/cập nhật | - |
| `.deb`/APT trong WSL | Quen thuộc với người dùng Linux | Trái ADR-0009; cần kho APT + khoá ký riêng | - |
| **Đóng trong gói Windows đã ký** | Một kênh; đúng ADR-0008/0009 | Gói to thêm ~6 MB; phải xử lý nhiều bản WSL | tsuguard |

## 6. Tiêu chí xong

- Bộ quy ước ghi quyết định (đưa thành mẫu chung, hoặc giữ là quyết định riêng của tsuguard) vào ADR-0009/`PACKAGING.md` hoặc STATE.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: nhận phiếu, commit vào bộ quy ước (PR #191, nhánh `ph3-tieng-viet-phieu-trao-doi`); ghi vào `logs/STATE.md` là ứng
  viên mẫu chung. Chưa sửa ADR-0009/`PACKAGING.md`: đưa thành mẫu chung là đổi quyết định nền tảng ⇒ 👤 chủ dự án đồng ý trước.
  Được đồng ý ⇒ phiên điều phối thêm mục "Sản phẩm Windows có phần chạy trong WSL" vào ADR-0009 (bản MINOR kế tiếp), kèm bốn điểm
  của mục 2 và câu "binary Linux đóng trong gói Windows đã ký không tính là phát hành Linux; asset `linux-*`, `.deb`/`.rpm`, APT vẫn tính".
- **Chốt**: chủ dự án đồng ý làm mẫu chung (02/12/2026) ⇒ ADR-0009 mục 2.4.1, bộ quy ước `v12.1.0` (PR #191).
- **Ngày**: 02/12/2026
- **Ghi chú cho phiên gửi**: trong lúc chờ, ADR-0011 là quyết định riêng của tsuguard và vẫn có hiệu lực ở repo đó (không trái
  ADR-0009). Bài học `cargo install --locked` thay cho trỏ hook vào `target/debug` rất đáng giá - sẽ đưa vào AKB toàn hệ khi gom phiếu KN.
