# PHIẾU - NB1: dữ liệu tuyệt đối ở thiết bị + cập nhật một chạm + vị trí cài đặt chuẩn + dọn tên TsuDEV (chủ dự án 02/12/2026)

- **Mã phiếu**: 20261202-NB1 - **Từ**: phiên điều phối `tsudev-standards-6d` (thảo luận với chủ dự án) - **Đến**: phiên điều phối kế tiếp
- **Trạng thái**: MỞ - **Mức**: CAO (đổi kiến trúc toàn hệ ⇒ Opus, ADR; MAJOR bộ quy ước)
- **Yêu cầu chủ dự án (02/12/2026, nguyên ý)**: (1) kiểm bộ quy ước đã đổi hết TsuDEV/tsudev/TsuDev/TSUDEV → TsuMIND/tsumind/TsuMind/
  TSUMIND chưa; đổi cả tên tệp/thư mục (vd. `tsudev-standards` → `tsumind-standards`); (2) bản cũ + có mạng ⇒ modal yêu cầu cập nhật;
  bấm cập nhật ⇒ tự tải, tự giải nén/cài NGẦM, không giao diện che màn hình, người không rành công nghệ vẫn dùng tiếp được; (3) mọi
  lập trình viên/agent tuân thủ tuyệt đối: **không có đường đưa dữ liệu/tài nguyên người dùng lên internet**; (4) thống nhất vị trí
  cài đặt/lưu trữ chuyên nghiệp, an toàn trên ổ hệ thống (C:) theo vị trí mặc định của hệ điều hành.

## 1. Đo hiện trạng (02/12/2026)

| Ý | Hiện có | Thiếu |
| --- | --- | --- |
| Tên | Org/repo/tên miền/định danh đã đổi (D-15..D-18). Nội dung bộ quy ước (trừ `logs/`, CHANGELOG): 116 tệp / 804 dòng còn `tsudev`; ~245 dòng là SÓT thật (tiêu đề `SECURITY.md`, `00-INDEX.md` "BỘ QUY ƯỚC TSUDEV", nhãn huy hiệu "Đã ủng hộ TsuDEV" 4 SVG, `@tsudev/link`, `tsudev_ui`, `tokens/products/tsudev.json`, "hệ sinh thái tsudev" rải rác) | Phase TM12 |
| Thư mục máy | `~/projects/tsudev-standards`, `tsudev`, `tsudev-lotus`, `tsudev-org-dotgithub`, `tsudev-ui-flutter` (remote đều đã `tsumind-org/...`) | Phase TM-L (đã có, chưa làm) |
| Modal cập nhật | `APP_INTEGRITY.md` I2 + mục 2.2: khoá ngay, toàn màn, 2 nút "Cập nhật ngay"/"Xuất dữ liệu", `426` | Chưa bắt buộc cập nhật NGẦM một chạm (hiện "updater đã ký hoặc mở url") |
| Dữ liệu ở thiết bị | `PRODUCT_POLICY.md` mục 7 N2 + `APP_INTEGRITY` Q-I4 | Còn 3 ngoại lệ (tài khoản 7.7, chứng thực app gửi máy chủ, báo lỗi tự bật); không có cổng tự kiểm đường mạng |
| Vị trí cài đặt | Chỉ có thư mục dữ liệu khi đổi định danh (`TSUMIND_MIGRATION` 0.5, 0.5.1) | Không có chuẩn vị trí cài/dữ liệu/lối tắt |

## 2. Quyết định chủ dự án (AskUserQuestion 02/12/2026)

- **D-NB1 Dữ liệu: "Tuyệt đối - chỉ kiểm phiên bản"**. Bỏ tài khoản TsuMIND cho người dùng sản phẩm, bỏ báo lỗi qua mạng, bỏ gửi chứng
  thực lên máy chủ. Mạng chỉ dùng: GET bản kê phiên bản có chữ ký + tải gói cập nhật đã ký (và cơ chế của chính cửa hàng).
- **D-NB2 Cập nhật một chạm, cài theo người dùng**: bấm "Cập nhật ngay" ⇒ app tự tải + kiểm chữ ký + cài ngầm + tự khởi động lại, tiến
  trình trong chính modal; Windows cài theo người dùng (không Program Files, không UAC, không cửa sổ trình cài đặt).
- **D-NB3 Vị trí cài đặt thống nhất** trên ổ hệ thống theo vị trí mặc định của hệ điều hành (chủ dự án lấy ví dụ thư mục Start Menu của
  Office - đó là thư mục LỐI TẮT toàn máy; bản tương đương theo người dùng là `%APPDATA%\Microsoft\Windows\Start Menu\Programs`).
- **D-NB5 Ngoại lệ chức năng chính (02/12/2026, chủ dự án chọn (a))**: Tsu Tmy LINK được giữ **giám sát truy cập bằng HEAD** làm ngoại lệ,
  với ADR riêng của repo tsutmylink + chủ dự án duyệt ADR đó. Điều kiện tối thiểu (ADR-0008 ghi thành khuôn mẫu "E5 - kiểm tra truy cập
  địa chỉ do người dùng/gói đơn vị khai" cho mọi repo tương tự): chỉ HEAD (không GET thân, không POST); chỉ URL trong danh bạ/gói đơn vị
  hoặc người dùng tự nhập; tắt mặc định, người dùng bật rõ ràng (tắt được); chặn loopback/link-local/IP riêng + kiểm chuyển hướng; không
  cookie, không header định danh, User-Agent chung; kết quả chỉ lưu trên thiết bị, không gửi đi đâu; khai miền/lớp địa chỉ trong
  `network-egress.json` để cổng egress nhận diện. Đồng bộ TsuLink trong LAN thuộc E4 (được phép sẵn).
- **D-NB4 Thư mục máy**: lên lịch, nhắn các phiên chốt việc rồi dừng; đổi tên + để symlink tên cũ trong thời gian chuyển tiếp.

## 3. Thiết kế đề xuất (phiên kế tiếp kiểm lại rồi viết ADR; điều chỉnh chi tiết được, KHÔNG nới quyết định mục 2)

### 3.1. ADR-0008 "Dữ liệu tuyệt đối ở thiết bị" (Phase NB1, MAJOR v12.0.0)

- Đường mạng ĐƯỢC PHÉP của sản phẩm (danh sách đóng): (E1) GET bản kê phiên bản có chữ ký - chỉ header `X-Tsu-App` sản phẩm/phiên bản/
  kênh/nền tảng, KHÔNG mã cài đặt, cookie, định danh; (E2) tải gói cập nhật đã ký (GitHub Releases/CDN/cửa hàng); (E3) cơ chế do hệ điều
  hành/cửa hàng tự chạy (Play In-App Updates, Play Billing, App Store, Microsoft Store); (E4) mạng NỘI BỘ không internet (`LOCAL_SYNC`:
  Wi-Fi nội bộ, Bluetooth, QR). Mọi đường khác `MUST NOT`.
- `MUST NOT`: tài khoản/đăng nhập trong sản phẩm, telemetry, báo lỗi qua mạng (thay bằng "Xuất báo lỗi ra tệp" người dùng tự gửi), cấu
  hình từ xa, quảng cáo, SDK bên thứ ba có mạng, phông/CDN tải lúc chạy (đóng gói sẵn), API AI/đám mây nhận dữ liệu người dùng,
  WebView tải trang ngoài kèm dữ liệu.
- Pro: chỉ qua cửa hàng (Play Billing/Microsoft Store - xác minh bằng thư viện cửa hàng) hoặc **mã kích hoạt ngoại tuyến** (tệp giấy phép
  ký Ed25519, app kiểm offline). Viết lại `PRODUCT_POLICY` 3.7 + 7.2-7.7 (bỏ `obfuscatedAccountId` gắn tài khoản; GIỮ mã SKU `tsudev_pro`
  đã công bố nếu đã lên cửa hàng).
- `APP_INTEGRITY`: I3 chứng thực app lên máy chủ ⇒ bỏ (không còn tài nguyên máy chủ để bảo vệ); giữ kiểm chữ ký gói + bản kê; mục 4
  "máy chủ" thu về máy chủ bản kê tĩnh. `AUTH_AND_ACCOUNT`, `CROSS_DEVICE_LOGIN`: chuyển thành LỊCH SỬ (không áp sản phẩm mới), cổng
  `id.tsumind.com` không phục vụ người dùng sản phẩm; `CONTROL_PLANE` giữ `console.` cho chủ dự án. Website: tĩnh, không biểu mẫu gửi
  dữ liệu (liên hệ bằng `mailto:`), không phân tích lưu lượng có cookie.
- **Cổng tự kiểm** `check-network-egress.sh` (repo sản phẩm): tệp khai `network-egress.json` (danh sách miền E1/E2); quét mã tìm
  `http(s)://`, client HTTP/WebSocket, SDK đã biết (Firebase, Sentry, Crashlytics, Amplitude, Supabase, Google Analytics...) ngoài danh
  sách ⇒ TRƯỢT; CSP `connect-src` của web khớp danh sách; Android `network_security_config` + không quyền mạng thừa; test "chế độ máy
  bay" (app chạy đủ tính năng trừ kiểm cập nhật). Test cổng bằng dữ liệu giả; đưa vào gói đồng bộ.
- Chuyển tiếp: sản phẩm đã phát hành có tài khoản/báo lỗi mạng ⇒ bản kế tiếp gỡ; dữ liệu tài khoản trên máy chủ xoá theo Luật 91/2025
  (thông báo trước, xuất cho người dùng nếu yêu cầu) - phiếu con từng repo kiểm kê. Ngoại lệ sản phẩm mà chức năng chính CẦN internet
  ⇒ ADR riêng của repo + chủ dự án duyệt, vẫn không gửi dữ liệu người dùng về máy chủ TsuMIND.

### 3.2. `APP_INTEGRITY` v2.0.0 mục 2.6 "Cập nhật một chạm" + `INSTALL_LOCATIONS.md` (Phase CN2, cùng v12.0.0 hoặc MINOR kế)

- Bấm "Cập nhật ngay" ⇒ trong modal: thanh tiến trình tải (phần trăm, có thể huỷ = quay lại modal), kiểm SHA-256 + chữ ký + phiên bản
  tăng dần, cài ngầm, tự khởi động lại, mở lại đúng màn hình trước. Lỗi ⇒ thông báo ngắn + "Thử lại" + liên kết tải tay. `MUST NOT` mở
  trình duyệt/trình cài đặt/hộp thoại UAC ở luồng chuẩn.
- Theo nền tảng: Windows Velopack (.NET/Flutter/Rust) hoặc Tauri updater `installMode: "quiet"` với gói NSIS `perUser`; MSIX/Microsoft
  Store dùng API cập nhật gói của Store; winget/Scoop ⇒ gọi `winget upgrade --id <id> --silent` / `scoop update <app>` ngầm (không tự ghi
  đè tệp của trình quản lý gói); Linux AppImage thay tệp nguyên tử, APT/RPM ⇒ hướng dẫn một lệnh (không có quyền root ngầm); Android
  ngoài Play ⇒ `PackageInstaller` (hệ điều hành bắt buộc một xác nhận); Play ⇒ In-App Updates `IMMEDIATE` (màn của Google); iOS/macOS App
  Store ⇒ mở trang cửa hàng (giới hạn nền tảng, ghi rõ). Web/PWA ⇒ service worker kích hoạt bản mới + tải lại.
- **Vị trí chuẩn** (tên thư mục hiển thị `TsuMIND`, sản phẩm `<Sp>` theo `NAMING_CONVENTION`):

  | Nền tảng | Chương trình | Dữ liệu người dùng | Bộ đệm/nhật ký | Lối tắt |
  | --- | --- | --- | --- | --- |
  | Windows | `%LOCALAPPDATA%\Programs\TsuMIND\<Sp>` | `%APPDATA%\TsuMIND\<Sp>` (đã chốt ở `TSUMIND_MIGRATION` 0.5) | `%LOCALAPPDATA%\TsuMIND\<Sp>\Cache`, `\Logs` | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\TsuMIND\<Sp>.lnk` |
  | Linux | `~/.local/share/tsumind/<sp>/app` hoặc AppImage `~/Applications` | `$XDG_DATA_HOME/tsumind/<sp>` | `$XDG_CACHE_HOME/tsumind/<sp>`, `$XDG_STATE_HOME/tsumind/<sp>` | `~/.local/share/applications/com.tsumind.<sp>.desktop` |
  | macOS | `/Applications` (hoặc `~/Applications`) | `~/Library/Application Support/TsuMIND/<Sp>` | `~/Library/Caches/com.tsumind.<sp>`, `~/Library/Logs/TsuMIND/<Sp>` | Launchpad |
  | Android/iOS | hộp cát của hệ điều hành | hộp cát (sao lưu đám mây của HĐH TẮT: `allowBackup=false`/`isExcludedFromBackup`) | hộp cát | - |

  `MUST NOT` lưu dữ liệu app vào Documents/Desktop/OneDrive (Known Folder Move tải lên đám mây), ổ khác ổ hệ thống làm mặc định, hay thư
  mục cạnh tệp chạy. Tệp người dùng TỰ chọn xuất ra thì theo lựa chọn của họ. Quyền thư mục dữ liệu: chỉ người dùng hiện tại (ACL kế thừa
  hồ sơ người dùng; Linux 700). Bí mật trên máy: kho khoá của HĐH (DPAPI/Credential Manager, Keychain, libsecret, Android Keystore).
  Đổi vị trí của app đã phát hành ⇒ bước chép lần chạy đầu + test (`TSUMIND_MIGRATION` 0.5.1).

### 3.3. Phase TM12 - dọn chữ `tsudev` sót trong bộ quy ước (PATCH/MINOR)

- Đổi chữ hiển thị + tên gói chưa công bố + `tokens/products/tsudev.json` (kiểm nơi dùng) + tiêu đề tài liệu. **GIỮ** (bất biến, ghi chú
  lý do tại chỗ nếu chưa có): tên repo/tài khoản/org cũ, `tsudev.com` (301), định danh cầu nối `com.tsudev.*`, mã winget `tsudev.*` đã
  công bố, SKU `tsudev_pro` nếu đã lên Play, chuỗi băm `tsudev-pro|`, đường dẫn trong log/handover/CHANGELOG, tên repo `tsudev-lotus`.
  Phương án: bảng phân loại từng dòng (script liệt kê `git grep -in tsudev` trừ mẫu bất biến) → đổi theo lô có kiểm `check-naming.sh`.

**Kết quả TM12 (03/12/2026, `v13.16.0`)** - `python3 scripts/phan-loai-tsudev.py --tong`:

| Nhóm | Trước | Sau |
| --- | --- | --- |
| sot | 272 dòng / 76 tệp | 0 |
| cho-chu (LICENSE, `scorecard.yml`, script/mẫu ký Apple) | - | 8 dòng / 4 tệp (chủ dự án quyết) |
| bat-bien | 613 | 642 |
| lich-su | 1284 | 1455 |

### 3.4. Phase TM-L (đã có trong PLAN) - đổi thư mục máy

Thứ tự: nhắn mọi phiên (đã nhắn 02/12) → chờ dừng → kiểm kê đường dẫn cứng (`~/.claude/CLAUDE.md`, hook, `~/.claude/projects/<đường
dẫn>/memory`, `akb` slug, script, `~/.local/bin`, worktree) → `mv` + `ln -s` tên cũ → sửa đường dẫn cứng → chép thư mục memory sang khoá
đường dẫn mới → `check-standards.sh` + `sync-standards.sh --check` ở một repo con. Symlink gỡ ở TM11.

## 4. Thứ tự Phase

NB1 (ADR-0008 + PRODUCT_POLICY/APP_INTEGRITY/AUTH + cổng egress) → CN2 (cập nhật một chạm + `INSTALL_LOCATIONS.md`) → phát hành
v12.0.0 + phiếu con mọi repo sản phẩm (kiểm kê đường mạng, tài khoản, updater, vị trí) → TM12 → TM-L (khi các phiên dừng).

## Kết quả (phiên nhận điền)

- 02/12/2026 (phiên "tiếp NB1"): mục 3.1 XONG trong PR `v12.0.0` - ADR-0008 theo đúng thiết kế (thêm: `.tsulic` chi tiết, `revoked_lic` trong
  bản kê thay kích hoạt trực tuyến, E5 cấm POST, `neutral_hosts`/`scan_exclude` để repo tự khai nhiễu có kiểm soát). Cổng egress đo trên 28
  repo (bảng `logs/UT1_TRACKER.md`). Chủ dự án thêm yêu cầu thứ tự nền tảng ⇒ ADR-0009 + phiếu UT1 cùng bản. Còn: CN2 (3.2), TM12 (3.3), TM-L (3.4).
- 04/12/2026 (Phase CN2, hàng đợi Q7): mục 3.2 XONG ở `v13.22.0` - cập nhật một chạm đặt ở `APP_INTEGRITY` **2.7** (2.6 đã là huy hiệu bản
  cũ), `INSTALL_LOCATIONS.md` v1.0.0 (thêm bảng theo công cụ đóng gói: Velopack/Scoop/MSIX tự chọn thư mục chương trình ⇒ chương trình
  `SHOULD`, dữ liệu `MUST`), cổng 5e `install_scope`/`silent_update`. Sửa so với phiếu: Tauri NSIS là `installMode: "currentUser"` (không có
  giá trị `perUser`). Phiếu `DP-0003` + 23 phiếu con. TM12 xong ở `v13.16.0`. Còn: TM-L (3.4).
