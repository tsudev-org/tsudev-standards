# PHIẾU - TM7XR-CK4: đổi `context` check bắt buộc trong ruleset của `tsulink`

- **Mã phiếu**: 20261202-TM7XR-CK4 - **Từ**: phiên repo `tsulink` (agent-tsulink, 02/12/2026) - **Đến**: phiên điều phối (admin org)
- **Trạng thái**: ĐÓNG (02/12) - **Gốc**: `TSUMIND_MIGRATION.md` 0.6.3 bước 2; phiếu `20261201-TM7XR` mục 1.3 (repo tsulink)

## 1. Đổi tên check (0.6.3)

Repo: `tsumind-org/tsulink`, ruleset `main-bao-ve` (#28091463). PR đổi tên job: **#19** (`ci/tm7xr-doi-ten-job-quy-uoc`, chỉ sửa
1 dòng `name:` trong `.github/workflows/ci.yml`). PR TM7 #18 đã merge (`0393e21`, thẻ `v0.8.0`).

| Cũ | Mới |
| --- | --- |
| `Quy ước tsudev` | `Quy ước` |

```bash
GH_TOKEN=$(gh auth token --user tsudev-tsudev) scripts/b11/ruleset-check-rename.sh tsumind-org/tsulink "Quy ước tsudev" "Quy ước"
# đạt thì chạy lại với --ap
```

PR khác đang mở (đo 02/12/2026): Dependabot #11 (codeql-action), #12 (blake3, zip) ⇒ sau khi đổi ruleset cần `@dependabot rebase`
để chạy job tên mới. Phiên tsulink tự merge #19 khi check xanh (ADR-0002) - không cần phiên điều phối merge.

## 2. Kết quả (phiên điều phối điền)

- 02/12/2026: đã kiểm PR #19 (1 dòng `name:`, tài khoản máy), chạy thử rồi `--ap`: ruleset `main-bao-ve` (#28091463) `Quy ước tsudev` → `Quy ước`, đọc lại khớp; `--kiem` còn 3 check: `Quy ước`, `Quét lộ bí mật (gitleaks)`, `Rust (fmt, clippy, test, vector)`. Đã nhắn tsulink-e0.
