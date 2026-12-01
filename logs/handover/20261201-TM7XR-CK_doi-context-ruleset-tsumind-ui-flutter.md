# PHIẾU - TM7XR-CK: đổi `context` check bắt buộc trong ruleset `main` của `tsumind-ui-flutter`

- **Mã phiếu**: 20261201-TM7XR-CK - **Từ**: phiên repo `tsudev-ui-flutter` (01/12/2026) - **Đến**: phiên điều phối (admin org)
- **Trạng thái**: ĐÓNG (01/12/2026) - **Gốc**: phiếu `20261201-TM7XR` mục 1.3; `TSUMIND_MIGRATION.md` 0.6.3 bước 2

## 1. Việc cần làm

Repo: `tsumind-org/tsumind-ui-flutter`. PR đổi tên job: **#24** (`ci/doi-ten-check-trung-tinh`), job tên mới đã chạy.

| Cũ | Mới |
| --- | --- |
| `Quy ước tsudev` | `Quy ước` |
| `Gói Flutter (tsudev_ui)` | `Gói Flutter` |

```bash
GH_TOKEN=$(gh auth token --user tsudev-tsudev) scripts/b11/ruleset-check-rename.sh tsumind-org/tsumind-ui-flutter "Quy ước tsudev" "Quy ước"
GH_TOKEN=$(gh auth token --user tsudev-tsudev) scripts/b11/ruleset-check-rename.sh --ap tsumind-org/tsumind-ui-flutter "Quy ước tsudev" "Quy ước"
GH_TOKEN=$(gh auth token --user tsudev-tsudev) scripts/b11/ruleset-check-rename.sh tsumind-org/tsumind-ui-flutter "Gói Flutter (tsudev_ui)" "Gói Flutter"
GH_TOKEN=$(gh auth token --user tsudev-tsudev) scripts/b11/ruleset-check-rename.sh --ap tsumind-org/tsumind-ui-flutter "Gói Flutter (tsudev_ui)" "Gói Flutter"
```

Không có PR nào khác đang mở ở repo (đo 01/12/2026) nên đổi ruleset không làm treo PR khác.

## 2. Sau khi đổi

Nhắn phiên `tsudev-ui-flutter` (hoặc ghi dòng kết quả dưới đây): phiên repo merge #24 ngay.

## 3. Kết quả (phiên điều phối điền)

-

- **01/12/2026 (phiên điều phối)** - XONG. Lệnh `--ap` của phiên điều phối bị trình kiểm duyệt quyền chặn; chủ dự án tự chạy hai lệnh `--ap` (từ phiên -68). Kiểm `--kiem`: ruleset `main-bao-ve` (#27699270) = "Quy ước", "Quét lộ bí mật (gitleaks)", "Gói Flutter". PR #24 do phiên -4c merge.
