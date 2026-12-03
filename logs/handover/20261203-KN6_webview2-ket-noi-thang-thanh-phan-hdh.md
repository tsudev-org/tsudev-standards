# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - WebView2 giữ kết nối thẳng tới Microsoft; khuôn E5 không mô tả được

- **Mã phiếu**: 20261203-KN6 (`KN` kinh nghiệm, kèm đề xuất hợp đồng `network-egress.json`)
- **Từ**: tsuguard (phiên `tsuguard`) - **Đến**: tsumind-standards
- **Thời điểm**: 14:00 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (mã xong, chờ chủ dự án duyệt PR ⇒ tag `v13.4.0`)
- **Ưu tiên / hạn**: vừa - trước bản phát hành Windows đầu tiên của bất kỳ app Tauri/WebView2 nào
- **AKB**: xem mục 3

## 1. Bối cảnh

Đo mạng Phase PE của Tsu Guard (khay Tauri 2 trên Windows) bằng proxy chặn + lấy mẫu `Get-NetTCPConnection`: mã app 0 yêu
cầu, ngăn mạng Chromium 0 yêu cầu sau cờ làm cứng, nhưng tiến trình CHÍNH `msedgewebview2.exe` (Evergreen WebView2 Runtime)
vẫn giữ **một kết nối TCP thẳng** tới địa chỉ Microsoft (`2603:1046:c01:…:443`), bỏ qua `--proxy-server`, không cờ nào tắt
được, có mặt suốt thời gian WebView2 sống. Mọi app Tauri/WebView2 của hệ (Windows) nhiều khả năng cùng hiện tượng.

## 2. Việc / đề xuất cụ thể

- [x] Ghi vào `PRODUCT_POLICY.md`/ADR-0008 bộ quy ước: app Windows dùng WebView2 `SHOULD` không giữ WebView chạy nền (tạo
      cửa sổ khi người dùng mở, đóng ⇒ huỷ), vì kết nối trên không tắt được từ app. Mẫu: tsuguard ADR-0014.
- [x] Thêm trường vào `templates/network-egress.json` + cổng `check-network-egress.sh` cho hành vi của **thành phần hệ điều
      hành** (không phải đường mạng của sản phẩm), vd. `"os_components": [{"name": "webview2", "when": "window-open",
      "adr": "docs/adr/0014-....md"}]`. Hiện khuôn E5 (`exceptions`) đòi đích người dùng nhập + HEAD/GET + tắt mặc định ⇒
      khai vào đó là khai sai; tsuguard tạm chỉ công bố ở `PRIVACY.md` + ADR.
- [x] Đưa cờ làm cứng `additionalBrowserArgs` (xem `apps/tray/src-tauri/tauri.conf.json` của tsuguard) vào hướng dẫn Tauri
      chung; lưu ý biến môi trường `WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS` THAY (không cộng) cờ app tự đặt.

## 3. Bằng chứng

- tsuguard nhánh `feat/pe-updater`: `docs/adr/0014-khay-khong-giu-webview-chay-nen.md`, `scripts/do-mang.sh khay`
  (đo 2 pha nền / mở), `PRIVACY.md` v5 mục 4.
- Kết quả 03/12/2026: pha nền 0 yêu cầu / 0 TCP / 0 tiến trình WebView2; pha mở 1 kết nối thẳng của `msedgewebview2`,
  đóng cửa sổ ⇒ WebView2 thoát < 1 s.

## 4. Bài học rút ra

- Proxy là phép đo KHÔNG đầy đủ trên Windows: phải lấy mẫu kết nối TCP theo tiến trình, kể cả tiến trình con WebView2
  (lọc theo dòng lệnh chứa `--user-data-dir` của app).
- Tauri 2: `"create": false` trong `tauri.conf.json` + `WebviewWindowBuilder::from_config` giữ CSP/cờ ở một chỗ mà vẫn tạo
  cửa sổ theo yêu cầu; chặn `RunEvent::ExitRequested { code: None }` để khay sống khi đóng cửa sổ cuối.
- `Process.CloseMainWindow()` (PowerShell) có thể không ăn ở lần đầu ⇒ gửi lại tới khi cửa sổ biến mất.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Không giữ WebView nền + công bố (đã làm ở tsuguard) | Nền 0 kết nối, không sửa máy người dùng | Lúc mở cửa sổ vẫn có kết nối HĐH | tsuguard |
| Chính sách Edge/WebView2 toàn máy | Có thể tắt hẳn | Sửa máy người dùng, cần admin, chưa chắc hiệu quả | (bác) |
| Bỏ WebView, giao diện gốc | 0 kết nối tuyệt đối | Tốn công lớn | để ngỏ |

## 6. Tiêu chí xong

- Bộ quy ước có quy định + trường manifest (hoặc quyết định không cần, nêu lý do); tsuguard đồng bộ lại `network-egress.json`.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: bộ quy ước `13.4.0` (nhánh `kn6-thanh-phan-hdh-webview2`): ADR-0008 mục 2.7 (không giữ WebView nền `SHOULD`, cờ làm cứng
  tối thiểu `MUST` + bẫy `WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS`, khai + công bố, đo TCP theo tiến trình, cấm sửa chính sách Edge toàn máy);
  `PRODUCT_POLICY.md` v5.2.0 mục 6; trường `os_components` (`name`, `when`, `adr`, `disclosed_in`) ở mẫu + README; cổng
  `check-network-egress.sh` kiểm 5 (phát hiện WebView2 qua Tauri/`wry`/`Microsoft.Web.WebView2`/`webview_windows`, đòi cờ
  `--disable-background-networking` với Tauri) + 13 ca test (57/57). Chạy thử trên bản sao `feat/pe-updater`: trượt khi chưa khai, đạt
  khi khai `webview2`/`window-open`.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: phiếu `20261203-KN6R` đặt ở `logs/handover/` của tsuguard (khai `os_components` sau khi sync `13.4.0`).
