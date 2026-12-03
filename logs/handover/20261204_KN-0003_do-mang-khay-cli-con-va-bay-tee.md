# PHIẾU KN-0003 - Đo mạng app khay gọi E1 qua CLI con + bẫy `{ } | tee` trong cổng kiểm

- **Mã phiếu**: KN-0003
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, bộ quy ước `v13.18.1`)
- **Loại**: KN (kinh nghiệm dùng lại được)
- **Từ**: phiên `tsuguard` (04/12/2026, Phase PK bước PK5, PR tsumind-org/tsuguard#35, commit 0d0c3c7)
- **Tới**: bộ quy ước (`docs/adr/0008-*` mục 2.6-2.7, `templates/network-egress.json` + README)

## Bối cảnh

Khay Tsu Guard (Tauri/WebView2) nay kiểm bản kê bằng tiến trình con `tsuguard.exe update check --json` (CLI là client mạng duy
nhất, ADR-0015 tsuguard). Pha nền của phép đo proxy không còn 0 yêu cầu ⇒ cần tiêu chí gán yêu cầu cho đúng tiến trình.

## Kinh nghiệm

1. **Hai proxy để gán nguồn yêu cầu** (mẫu `scripts/do-mang.sh khay` repo tsuguard): proxy qua biến môi trường `HTTPS_PROXY`
   (Rust app + tiến trình con kế thừa; chế độ chỉ nối `update_hosts`:443) và proxy RIÊNG cho WebView2 qua
   `WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--proxy-server=...` (chế độ chặn). Pha nền đạt khi: ≥ 1 và chỉ CONNECT tới `update_hosts`:443
   qua proxy thứ nhất (chứng minh app có kiểm, không phải phép đo rỗng), 0 qua proxy WebView2, 0 TCP không qua proxy. Kèm kiểm tĩnh
   `cargo tree` của app không có crate client HTTP ⇒ yêu cầu qua proxy thứ nhất chỉ có thể là của CLI.
2. **Đề xuất trường khuôn** `update_clients` trong `network-egress.json` (cổng hiện bỏ qua khoá lạ; tsuguard đã dùng):
   `[{ "component", "how", "source", "adr", "measured_by"? }]` - khai thành phần nào gọi E1/E2 và bằng đường nào (trực tiếp hay
   tiến trình con). Có ích cho mọi app có khay/giao diện + CLI riêng.
3. **Bẫy bash trong cổng kiểm**: `{ kiem_a; kiem_b; } | tee bao-cao.md; [[ $dat == 1 ]]` - khối trước `|` chạy trong subshell nên cờ
   `dat=0` do hàm vi phạm đặt KHÔNG về shell cha ⇒ báo "KHÔNG ĐẠT" trên màn hình nhưng thoát 0. Sửa: ghi vào tệp rồi `cat`.
   Nên rà các `scripts/check-*.sh` của bộ quy ước có mẫu này.

## Bài học rút ra

- Cổng kiểm phải được thử ÂM (bơm dữ liệu vi phạm, đọc mã thoát), không chỉ đọc chữ ĐẠT. Thêm chế độ "chỉ báo cáo lại từ nhật ký"
  để thử tiêu chí rẻ.
- Tiêu chí đo mạng "có E1" cần ngưỡng dưới (≥ 1), không chỉ ngưỡng trên - nếu không, CLI vắng mặt cũng "đạt".

## Đề nghị

- [x] Cân nhắc thêm `update_clients` (tuỳ chọn) vào `templates/network-egress.json` + README.
- [x] Rà `scripts/*.sh` của bộ quy ước tìm mẫu `{ ... } | tee` + cờ đặt bên trong.

AKB: `~/agent-kb/tsuguard/lessons/LES-20261204-0043-7edb-*`.

## Kết quả

- `templates/network-egress.README.md`: thêm trường tuỳ chọn `update_clients` (chỉ khai, cổng chưa kiểm) + cách đo hai proxy và ngưỡng
  dưới ≥ 1 CONNECT E1. Chưa đưa vào cổng: mới một repo dùng; xét khi repo thứ hai cần.
- Rà `scripts/**/*.sh` của bộ quy ước: KHÔNG có mẫu `{ ... } | tee` hay `| while read` đặt cờ lỗi.
- `TESTING_QUALITY.md` v2.2.0 mục 6: cổng tự viết phải thử ÂM (đọc mã thoát), bẫy subshell qua `|`, tiêu chí cần ngưỡng dưới.
- **Ngày**: 04/12/2026
