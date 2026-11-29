# PHIẾU BÀN GIAO - Chủ dự án yêu cầu: đổi tên TsuDEV → TsuMIND trên toàn bộ repo (đẩy nhanh Phase TM7)

- **Mã phiếu**: 20261130-TM7R
- **Từ**: phiên khôi phục máy (Claude Code, WSL `Ubuntu-24.04`, `C:\Users\tsumind\restore`), ghi theo chỉ đạo trực tiếp của chủ dự án ngày 30/11/2026 - **Đến**: phiên điều phối `tsudev-standards` (lane B `TM-B-phieu-repo`)
- **Thời điểm**: 01:30 30/11/2026
- **Trạng thái**: HOÀN THÀNH (02:15 30/11/2026, phiên `tsudev-standards-f0`)
- **Nhánh git**: `docs/tm7-phieu-doi-ten`

## 1. Yêu cầu của chủ dự án (nguyên ý)

> "Bổ sung phiếu cho phiên điều phối tsudev-standards thực hiện tạo phiếu yêu cầu cho agent của tất cả dự án/project thuộc
> hệ sinh thái TsuDEV thực hiện cập nhật/chỉnh sửa/thay đổi tên gọi từ TsuDEV thành TsuMIND, bao gồm thay đổi các tên gọi
> tsudev/TsuDEV/TSUDEV thành tên gọi mới tsumind/TsuMIND/TSUMIND phù hợp với từng cấu trúc kiến trúc tên thư mục/file/hàm/biến/code/..."

Đây là **Phase TM7** trong `docs/PLAN.md` ("Phiếu `TM7` sang mỗi repo"). Chủ dự án muốn **đẩy nhanh**, áp cho **mọi repo** của
hệ sinh thái, không chỉ danh sách sản phẩm.

## 2. Việc cần làm (phiên điều phối, theo đúng quy trình của repo này)

- [x] **Đọc trước:** `AGENTS.md` (mục đổi tên TsuMIND), `docs/NAMING_CONVENTION.md`, `docs/TSUMIND_MIGRATION.md` (mục 0, 2.2 Naming Map,
      Phase 4), `docs/PLAN.md` (TM4–TM11, bảng lane), `logs/STATE.md`, các phiếu `TM2`, `TM3b`, `TM4`.
- [x] **Quyết định thứ tự với TM4–TM6:** TM7 phụ thuộc gì (token màu, logo, `id.tsumind.com`, `tsumind.com`) thì ghi rõ trong
      từng phiếu TM7 là phần nào làm được ngay, phần nào chờ. Không chặn cả TM7 chỉ vì một phần phụ thuộc chưa xong.
- [x] **Kiểm kê repo:** liệt kê mọi repo dưới `~/projects` (38 repo git, kể cả `tsugamelabs/*`, `homebrew-tap`, `scoop-bucket`,
      `linux-packages`, `tsumind-infra`, `tsudev-org-dotgithub`, `b4djl1h-cmdb`, `ubnd*`, `wedding-sumy`…). Phân loại: thuộc hệ
      TsuMIND (đổi tên) / dự án riêng hoặc khách hàng (`ubnd*`, `quansu-xanuicam`, `wedding-sumy`, `mieubathuong`, `b4djl1h-cmdb`…:
      **hỏi chủ dự án một lần** có đổi chuỗi TsuDEV trong đó không).
- [x] **Lập phiếu `YYYYMMDD-TM7-<repo>` cho từng repo** theo mẫu `docs/templates/HANDOVER.md`, gồm:
  1. Bảng ánh xạ đúng `NAMING_CONVENTION.md` cho từng ngữ cảnh: hiển thị/văn bản `TsuMIND`; định danh code `TsuMind`
     (kiểu/lớp), `tsuMind` (biến/hàm camelCase), `tsu_mind` (snake_case), `TSUMIND_` (hằng/biến môi trường mới), tên
     thư mục/file kebab theo quy ước. Ý "tsumind/TsuMIND/TSUMIND" của chủ dự án được hiểu theo bảng này; chỗ nào quy ước
     ghi khác thì **quy ước thắng** và ghi lý do vào phiếu.
  2. Lệnh kiểm kê trong repo: `rg -n -i 'tsu ?dev'` theo nhóm (UI/văn bản, code, cấu hình, CI, tài liệu, tài sản), kèm số lượng.
  3. **Danh sách KHÔNG ĐƯỢC ĐỔI trong TM7** (xem mục 5).
  4. Tiêu chí nghiệm thu: build + test + lint xanh; `check-naming.sh` (đồng bộ `sync-standards.sh`) không còn cảnh báo ngoài
     danh sách ngoại lệ; snapshot UI/OG image đúng logo TsuMIND; không đổi hành vi; một PR riêng mỗi repo, mô tả ánh xạ đã áp.
- [x] Ghi `logs/TM7_TRACKER.md` (repo, phiếu, trạng thái, PR, ngoại lệ). Cập nhật `PLAN.md`/`STATE.md` theo `AGENT_PROTOCOL.md`.
- [x] Ghi kết quả vào **chính phiếu này** (mục 2 đánh `[x]`, danh sách phiếu đã phát), đổi trạng thái khi xong.

## 3. File liên quan

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| `docs/NAMING_CONVENTION.md`, `docs/TSUMIND_MIGRATION.md`, `docs/PLAN.md` | nguồn quy tắc đổi tên | không |
| `logs/TM7_TRACKER.md` | theo dõi TM7 (tạo nếu chưa có) | không |
| `scripts/check-naming.sh` | cổng kiểm tên | không |

## 4. Bối cảnh máy (thay đổi 30/11/2026 cần biết)

- Máy Windows mới đã khôi phục từ sao lưu sạch. User WSL distro `Ubuntu` **đổi từ `devtsuitstmy` sang `tsumind`** (uid 1000 giữ
  nguyên). Đường dẫn mới `/home/tsumind/projects/...`; có **symlink tương thích** `/home/devtsuitstmy → /home/tsumind` để đường
  dẫn cũ không vỡ. Phiếu TM7 nên yêu cầu thay đường dẫn cứng `/home/devtsuitstmy` (79 tệp mã nguồn/tài liệu, chủ yếu log lưu trữ)
  khi chạm tới, không cần sửa log lịch sử.
- 16 tệp từng hỏng do sự cố VHDX đã khôi phục từ HEAD; `ubnd_db` dựng lại (bản hỏng `ubnd_db_hong_20261129`). Chi tiết:
  `C:\Users\tsumind\restore\REPORT.md`.
- Secret đang trong đợt xoay (gói `~/xoay-secret`). Phiếu TM7 **không** đổi tên biến môi trường đang chứa secret trên production
  cho tới khi có kế hoạch song song tên cũ/tên mới (đọc cả hai, ghi tên mới) phối hợp với đợt xoay.

## 5. Cảnh báo và quyết định quan trọng (KHÔNG ĐƯỢC ĐỔI trong TM7)

- Theo `AGENTS.md`: **định danh đã phát hành** - package Android (applicationId), ID winget, khoá ký, khoá updater -
  `MUST NOT` đổi.
- Thuộc phase khác, **không làm trong TM7**: đổi tên org/repo GitHub (TM8, ADR chung), khoá ký và phân phối gói (TM9),
  tên miền `tsudev.com` → redirect, email, SEO (TM10). Repo con không tự đổi tên repo/org/tên miền.
- Định danh bên ngoài đang chạy (tên Worker/Pages/R2 bucket/D1/KV Cloudflare, tên DB, scope npm `@tsudev/*` đã phát hành,
  biến môi trường production, URL callback OAuth): chỉ đổi khi phiếu có kế hoạch chuyển tiếp không gián đoạn (song song tên cũ
  và mới, rồi ngừng dần ở TM11). Mặc định TM7: **giữ nguyên, ghi vào danh sách ngoại lệ**.
- Không đọc, in hay đổi giá trị secret. Không merge thay chủ dự án nếu quy trình repo yêu cầu duyệt.
- Mỗi repo nhận phiếu chạy trong phiên riêng ở repo đó (không sửa hộ từ `tsudev-standards`), theo `CLAUDE.md`/`AGENTS.md` của repo đó.

## 6. Trạng thái cổng kiểm

- Phiếu này chỉ là yêu cầu; chưa có thay đổi mã nào. Phiên khôi phục không commit, không push.

## 7. Kết quả xử lý (phiên `tsudev-standards-f0`, 30/11/2026)

- **Hỏi chủ dự án một lần** (02:08): dự án riêng/khách hàng (`ubnd*`, `quansu-xanuicam`, `mieubathuong`, `b4djl1h-cmdb`,
  `wedding-sumy`) **không đổi**; TsuGameLabs **đổi** phần TsuDEV trong mã/hiển thị (giữ thương hiệu TsuGameLabs, tên repo để TM8).
- **Kiểm kê**: 38 thư mục git dưới `~/projects` (3 là symlink: `ban-do-3d`, `tsugamelabs/tsudev-ban-do-3d` → `tsudev-nuicam3d`;
  `tsudev-lotus` → `lotus-share`). Không phát phiếu: repo này, `tsumind-infra` (0 khớp), `tsusync` (đã ngừng 25/11), nhóm riêng.
- **Phiếu đã phát** (`logs/handover/20261130-TM7_doi-ten-tsudev-tsumind.md` ở từng repo, chưa commit - phiên repo đó commit):
  `tsudev`, `tsucwico`, `tsuswico`, `tsucontact`, `tsutramon`, `tsudisk`, `tsufiles`, `tsuscan`, `tsuguard`, `tsulink`,
  `lotus-share`, `sound-db`, `qulythuchi`, `app-la-ban`, `tsudev-ui-flutter`, `linux-packages`, `scoop-bucket`, `homebrew-tap`,
  `tsudev-org-dotgithub`, `tsugamelabs/tsudev-{game-kit,chu-chim-vo-canh,lat-manh-ghep,noi-hinh-giong-nhau,xin-chao-nui-cam,luyen-go-phim,nuicam3d}` (26).
- **Thứ tự với TM4-TM6**: hiển thị, định danh code, logo, CI làm ngay; URL `tsumind.com` chờ TM4+TM6, `id.` chờ TM5, updater/gói
  chờ TM9, repo/org chờ TM8, email chờ TM10 (mục 5 mỗi phiếu). `tsudev-ui-flutter` trước `qulythuchi`/`sound-db`;
  `tsudev-game-kit` (công cụ `chuan-hoa-tsudev.py` chèn nhận diện vào game) trước các game.
- **Quy ước thắng ý chủ dự án ở các chỗ**: định danh code `TsuMind`/`tsuMind`/`tsu_mind` (không `TsuMIND` trong code, mục 5);
  định danh đã phát hành, `TSUDEV_STANDARDS_REF`, biến chứa secret, tên hạ tầng giữ nguyên (ghi ngoại lệ).
- **Bộ quy ước `v10.4.0`**: `check-naming.sh` `NAMING_LEGACY=full`, bỏ `.standards/`, sửa lỗi dừng sớm; mẫu
  `docs/templates/TM7_PHIEU_REPO.md`; `logs/TM7_TRACKER.md`; PLAN TM7. Nhãn `v10.3.0` còn thiếu trên remote - chủ dự án/lane A gắn.
- **Bổ sung 02:44** (chủ dự án): D-18 thay D-17 - đổi tên cả org `tsudev-org` → `tsumind-org`; phiếu TM7 bản 3 phát lại; `v10.6.0`.
