# Phiếu DL1 - Đề xuất bổ sung TSUMIND_MIGRATION mục 0.5: bẫy thư mục dữ liệu khi đổi định danh

- **Từ**: agent-qulythuchi, 01/12/2026 (chủ dự án uỷ quyền lập phiếu) - **Trạng thái**: ĐÓNG phần bộ quy ước 02/12/2026 -
  `TSUMIND_MIGRATION.md` v1.2 mục 0.5.1 (v10.11.0); phiếu con thêm tsufiles, tsutramon
- **Căn cứ**: qulythuchi PR #111, `qulythuchi/docs/security-reviews/20261201-b8-thu-muc-du-lieu-windows.md` mục 4,
  AKB `LES-20261201-1835-d44c`. Phiếu con DL1 đã đặt ở `lotus-share`, `sound-db`, `tsuscan` (`logs/handover/20261201-DL1_*`).

## 1. Sự cố

qulythuchi PR #100 (TM7) đổi `CompanyName` trong `Runner.rc` - tưởng chỉ là chữ hiển thị - nhưng `path_provider_windows`
lấy `%APPDATA%\<CompanyName>\<ProductName>` làm thư mục dữ liệu ⇒ bản kế tiếp mất khoá flutter_secure_storage + CSDL.
Không cổng CI nào bắt (test chạy trên thư mục tạm). Bắt được trước phát hành; đã sửa bằng bước chép lần chạy đầu.

## 2. Đề xuất ghi vào mục 0.5 / D-16 / P4-T05 (bảng "định danh nào quyết định thư mục dữ liệu")

| Nền tảng | Định danh ngầm quyết định nơi lưu | Đổi được không |
| --- | --- | --- |
| Flutter Windows | `CompanyName` + `ProductName` trong `Runner.rc` (path_provider, shared_preferences, flutter_secure_storage_windows) | Được, PHẢI kèm bước chép lần chạy đầu có test (mẫu qulythuchi `legacy_dir_native.dart`) |
| Flutter Linux | `APPLICATION_ID` (CMake): `~/.local/share/<id>` + libsecret `account=<id>.secureStorage` biên dịch cứng | Khuyến nghị GIỮ (chuyển khoá cần mã native) |
| macOS (sandbox) | Bundle ID ⇒ container riêng | GIỮ, trừ khi có đường khôi phục (đồng bộ/xuất-nhập) |
| Android | `applicationId` | = app mới, không chuyển dữ liệu trên máy |
| Tauri | `identifier` ⇒ `appDataDir` | Cần kiểm từng repo (tsucwico, tsuswico...) |

Quy tắc đề xuất: "PR đổi bất kỳ định danh nào trong bảng `MUST` có test nâng cấp từ bản phát hành cuối (hoặc test
bước chuyển) và phiếu rà soát nếu dữ liệu ≥ D2; `MUST NOT` gộp vào PR 'đổi chữ thương hiệu'."

## 3. Việc của phiên điều phối

- [ ] Quyết định + đưa vào bộ quy ước (bản kế), báo các repo app (gồm repo Tauri/.NET chưa kiểm: tsucwico, tsuswico,
      tsufiles, tsutramon, tsucontact).
