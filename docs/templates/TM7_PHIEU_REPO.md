# PHIẾU BÀN GIAO - TM7: đổi tên TsuDEV → TsuMIND trong repo `{{REPO}}`

<!-- Mẫu phiếu TM7 do repo bộ quy ước phát sang từng repo (logs/handover/ của repo đó).
     Điền {{...}}; mục 4 là phần riêng của repo. Theo dõi chung: tsudev-standards logs/TM7_TRACKER.md. -->

- **Mã phiếu**: {{NGAY}}-TM7-{{REPO}}
- **Từ**: phiên điều phối `tsudev-standards` (lane B `TM-B-phieu-repo`, phiếu gốc `20261130-TM7R`) - **Đến**: phiên agent của repo `{{REPO}}`
- **Thời điểm**: {{GIO}}
- **Trạng thái**: MỞ
- **Nhánh git**: tự tạo `chore/tm7-doi-ten-tsumind` từ `main` (một PR riêng, không trộn tính năng)

## 0. Vì sao

Chủ dự án 30/11/2026: đổi tên gọi TsuDEV → **TsuMIND** trên toàn bộ repo của hệ sinh thái, gồm tên hiển thị và tên
thư mục/tệp/hàm/biến/code theo đúng kiến trúc từng ngữ cảnh. Đây là Phase TM7 (`.standards/docs/PLAN.md`), làm ngay
(D-08). Nguồn quy tắc: `.standards/docs/NAMING_CONVENTION.md` (mục 3.4, 5, 8, 9, 13), `.standards/docs/TSUMIND_MIGRATION.md`
(mục 2.2, Phase 4). Ý "tsumind/TsuMIND/TSUMIND" của chủ dự án được hiểu theo bảng mục 2; chỗ quy ước ghi khác thì **quy ước
thắng**, ghi lý do vào PR.

Phân loại repo: **{{NHOM}}**.

## 1. Việc cần làm

- [ ] **B0. Đồng bộ quy ước** lên bản có cổng kiểm tên đầy đủ: `./scripts/sync-standards.sh --ref v10.4.0` (chạy hai lượt;
      chưa có nhãn `v10.4.0` thì dùng `--ref main` và ghi lại để nâng nhãn sau). PR riêng nếu repo quen tách đồng bộ.
- [ ] **B1. Kiểm kê** (dán số vào PR):
      `NAMING_LEGACY=full .standards/scripts/check-naming.sh | tail -3` và theo nhóm:
      `git grep -I -i -c -E 'tsu ?dev' -- . ':!.standards/' | awk -F: '{print $1}' | sed -E 's|/.*||' | sort | uniq -c | sort -rn`.
      Số đo lúc phát phiếu ở mục 4.
- [ ] **B2. Lập `allowlist-legacy.txt`** ở gốc repo (mỗi dòng một biểu thức đầu dòng `<tệp>:`), chỉ cho phần giữ nguyên văn:
      `^logs/`, `^CHANGELOG.md:` (mục phát hành cũ), tài liệu lịch sử, và dòng trong danh sách KHÔNG ĐỔI (mục 3) không gắn được
      `TMNC-EXCEPTION`. Ngoại lệ tại chỗ: comment `TMNC-EXCEPTION: <lý do>` trên cùng dòng.
- [ ] **B3. Văn bản hiển thị** (UI, i18n, About, title bar, README, tài liệu, mô tả cửa hàng nháp): `TsuDEV` → `TsuMIND`;
      tên sản phẩm có `Tsu` viết liền (`Tsu Cwico` → `TsuCwico`). Câu tác giả/chủ sở hữu: "Nguyễn Trang Tình Sử (Tsu)" giữ nguyên.
- [ ] **B4. Định danh code chưa phát hành** theo bảng mục 2 (lớp, hàm, biến, namespace, module, khoá cấu hình, khoá i18n, CSS,
      tên tệp/thư mục `tsudev*` thuộc repo). Đổi tên tệp bằng `git mv`. Khoá lưu trạng thái người dùng (localStorage,
      SharedPreferences, registry, tệp cấu hình): **đọc khoá cũ nếu khoá mới trống, ghi khoá mới** - không làm mất cài đặt.
- [ ] **B5. Tài sản thương hiệu**: thay logo/favicon/icon/OG TsuDEV bằng bộ TsuMIND trong `.standards/assets/brand/tsumind/`
      (sau B0) theo `.standards/docs/BRAND_ASSETS.md` mục 16; giữ màu nhấn riêng của sản phẩm (`tokens/products/<id>.json`).
- [ ] **B6. Đường dẫn máy cũ**: thay `/home/devtsuitstmy` bằng `$HOME`/đường dẫn tương đối khi chạm tới (symlink tương thích còn
      giữ; không sửa log lịch sử).
- [ ] **B7. CI**: thêm bước `NAMING_LEGACY=full NAMING_STRICT=1 .standards/scripts/check-naming.sh` vào workflow PR **sau khi**
      B3-B5 xong (cổng đỏ thường trực thì vô tác dụng).
- [ ] **B8. Phần chờ** (mục 5): ghi từng mục vào `docs/PLAN.md` của repo dưới `## Phase TM7b - ...` kèm điều kiện mở khoá,
      không làm trước.
- [ ] **B9. Báo về**: ghi mục 7 phiếu này (PR, số dòng trước/sau, ngoại lệ, phần chờ); nếu có phiên `tsudev-standards` đang
      chạy thì `SendMessage` một dòng; không thì phiên điều phối tự đo lại khi cập nhật `logs/TM7_TRACKER.md`.

## 2. Bảng ánh xạ cho repo này

| Ngữ cảnh | Cũ | Mới |
| --- | --- | --- |
| Hiển thị (UI, tài liệu, README, metadata hiển thị) | `TsuDEV`, `Tsu Dev`, `TSUDEV` (hiển thị) | `TsuMIND` |
| Sản phẩm hiển thị | {{SP_CU}} | {{SP_MOI}} |
| Kiểu/lớp/namespace (PascalCase) | `TsuDev*`, `TsuDEV*`, `Tsudev*` | `TsuMind*` (MIND là một từ thường: `TsuMindClient`) |
| Hàm/biến camelCase (TS/JS, Dart, Kotlin, Swift) | `tsuDev*`, `tsudev*` | `tsuMind*` |
| snake_case (Python, Rust, SQL, khoá cấu hình, sự kiện) | `tsudev_*`, `tsu_dev_*` | `tsu_mind_*` cho định danh code; `tsumind_*` cho khoá cấu hình/bảng/sự kiện (`NAMING_CONVENTION.md` mục 5) |
| Hằng / biến môi trường **không chứa secret** | `TSUDEV_*` | `TSUMIND_*` (hoặc tiền tố sản phẩm {{ENV}}) |
| Tệp, thư mục, CSS, slug, khoá i18n | `tsudev-*`, `.tsudev-*`, `tsudev.*` | `tsumind-*`, `.tsumind-*`, `tsumind.*` |
| Gói Dart / npm **chưa phát hành** | `tsudev_ui`, `@tsudev/*` | `tsumind_ui`, `@tsumind/*` |
| Reverse-DNS **mới** (sản phẩm/gói chưa phát hành) | `com.tsudev.*` | `com.tsumind.*` |

## 3. KHÔNG ĐƯỢC ĐỔI trong TM7

- Định danh **đã phát hành** (`MUST NOT`, `AGENTS.md`): applicationId/bundle ID Android/iOS, ID winget, tên gói Scoop/Homebrew/
  APT/RPM, khoá ký, khoá công khai updater, launchd label, URL scheme. Gắn `TMNC-EXCEPTION`.
- Phase khác: tên repo/org GitHub, `git remote`, URL `github.com/tsudev-org/...` (TM8); khoá ký, phân phối gói, bản cầu nối
  updater (TM9); tên miền `tsudev.com` → `tsumind.com` ở URL đang chạy, email `@tsudev.com`, SEO/redirect (TM6/TM10).
- Định danh hạ tầng đang chạy: tên Worker/Pages/R2/D1/KV, tên DB, Durable Object, Cloudflare Access team domain, URL callback
  OAuth, biến môi trường production **chứa secret** (đang trong đợt xoay `~/xoay-secret`; chỉ đổi khi có kế hoạch đọc-cả-hai
  ghi-tên-mới, phối hợp đợt xoay). Mặc định: giữ, ghi ngoại lệ.
- Biến của bộ quy ước (`TSUDEV_STANDARDS_REF`, tên trong `.standards/`): đổi ở trung tâm, repo con không tự đổi.
- Tên do bên thứ ba quy định, trích dẫn nguyên văn (changelog cũ, log, issue), dòng upstream của repo fork (`.standards-upstream`).
- Không đọc, in hay đổi giá trị secret. Không merge thay chủ dự án nếu repo yêu cầu duyệt.

## 4. Riêng repo `{{REPO}}` (đo {{GIO}}, không tính `.standards/`)

{{RIENG}}

## 5. Phụ thuộc: làm ngay / chờ

| Phần | Trạng thái | Mở khoá khi |
| --- | --- | --- |
| B0-B7 (hiển thị, code, logo, CI) | **làm ngay** | logo + token TsuMIND đã có từ `v10.2.0` |
| URL `tsudev.com` → `tsumind.com` trong mã/tài liệu đang dùng | chờ | TM4 (zone) + TM6 (`tsumind.com`, subdomain sản phẩm) trả `200` qua `curl` |
| Đăng nhập `id.tsumind.com`, OAuth, issuer | chờ | TM5 xong |
| Updater, ID gói mới, bản cầu nối | chờ | TM9 (ADR + kênh mới) |
| Tên repo/org, remote, URL GitHub | chờ | ADR TM8 chủ dự án chốt |
| Email `@tsumind.com` | chờ | TM10 |
{{PHU_THUOC}}
## 6. Tiêu chí nghiệm thu

- [ ] Build + test + lint của repo xanh; không đổi hành vi (trừ chuỗi hiển thị), cài đặt người dùng cũ vẫn đọc được.
- [ ] `NAMING_LEGACY=full NAMING_STRICT=1 .standards/scripts/check-naming.sh` thoát 0 (mọi dòng còn lại nằm trong
      `allowlist-legacy.txt` hoặc có `TMNC-EXCEPTION`); `./scripts/check-standards.sh` + `sync-standards.sh --check` đạt.
- [ ] Ảnh chụp UI/OG image/favicon hiện logo và chữ TsuMIND (đính kèm PR nếu repo có giao diện).
- [ ] Một PR riêng `chore(brand): đổi tên TsuDEV → TsuMIND (TM7)`, mô tả: ánh xạ đã áp, số dòng trước/sau, ngoại lệ, phần chờ.
- [ ] Mục 7 phiếu này đã điền; `docs/PLAN.md` có Phase TM7b cho phần chờ.

## 7. Kết quả xử lý (agent repo `{{REPO}}` điền)

-
