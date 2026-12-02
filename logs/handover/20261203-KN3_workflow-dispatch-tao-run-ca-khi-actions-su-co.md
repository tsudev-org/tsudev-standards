# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - BỔ SUNG KN2: `workflow_dispatch` tạo được run NGAY CẢ KHI Actions sự cố (`ci-cho.sh`)

- **Mã phiếu**: 20261203-KN3 - bổ sung cho `20261203-KN2` (tsufiles, cùng sự cố) (`KN` kinh nghiệm dùng lại được) - **Từ**: tsulink (phiên `tsulink-10`) - **Đến**: tsumind-standards
- **Thời điểm**: 03/12/2026 - **Trạng thái**: ĐÓNG - **Ưu tiên**: trung bình (ảnh hưởng mọi repo có ruleset bắt check)
- **AKB**: `tsulink#ISS-20261203-0124-95b0`, `tsulink#LES-20261203-0045-18ee`

## 1. Bối cảnh

Sự cố GitHub "Incident with Webhooks and Actions" (từ 16:26 UTC 02/12/2026, Actions `major_outage`): sự kiện `pull_request`
không sinh run ⇒ PR không có check, ruleset BLOCKED hàng giờ. Agent dễ phản ứng sai: sửa workflow, đẩy commit rỗng, đóng/mở PR,
hoặc gộp lách ruleset. Đo: `gh workflow run ci.yml --ref <nhánh>` VẪN tạo run ngay (gắn SHA đầu nhánh, ruleset tính check).

## 2. Việc / đề xuất

> Gộp với KN2 thành MỘT quy tắc + MỘT script. Khác biệt chính so với KN2: KN2 cho rằng lúc sự cố chỉ chờ được (đóng/mở PR vô
> ích - đúng, vì đi qua hàng đợi sự kiện). Đo ở tsulink: `workflow_dispatch` đi qua API, KHÔNG qua hàng đợi webhook, nên tạo run
> ngay lúc `major_outage` - job xếp hàng và chạy khi có runner. Đề xuất script chung (`kich-lai-ci.sh` của KN2) thêm nhánh
> dispatch khi workflow có `workflow_dispatch`, giữ đóng/mở PR làm dự phòng cho repo chưa có.

- [ ] Quy ước (GIT_WORKFLOW/CI): workflow CI bắt buộc PHẢI có `workflow_dispatch:` (job không dựa `github.event.pull_request`).
- [ ] Phân phối `scripts/ci-cho.sh` (bản ở tsulink `scripts/ci-cho.sh`, PR tsumind-org/tsulink#32) qua `SYNC_SCRIPTS`: chạy NỀN
  một lần, ghi trạng thái githubstatus, 10 phút không có run cho SHA đầu PR ⇒ dispatch một lần, chờ xong ⇒ `gh pr checks`.
- [ ] AGENT_PROTOCOL mục chờ CI: PR không check > 10 phút ⇒ xem `https://www.githubstatus.com/api/v2/components.json` TRƯỚC;
  CẤM commit rỗng/đóng-mở PR lặp/bypass ruleset; dùng `ci-cho.sh`.
- [ ] Cổng `check-standards.sh`: LƯU Ý khi workflow có `pull_request` mà thiếu `workflow_dispatch`.

## 3. Bằng chứng

- tsulink #31/#32: 0 run qua sự kiện; dispatch run 46939678452 (#31), 46939687741 (#32) tạo được lúc `major_outage`.

## 4. Bài học rút ra

- "CI kẹt" phần lớn là phía GitHub - chẩn đoán bằng githubstatus trước khi đụng workflow.
- Có đường kích hoạt thứ hai (dispatch qua API) là rẻ và không hạ bảo mật (chỉ người có quyền ghi repo gọi được, chạy đúng mã nhánh).
- Chờ bằng MỘT tiến trình nền có hạn giờ, không để mô hình kiểm lặp.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. `workflow_dispatch` + `ci-cho.sh` | Tự hồi phục, không lách ruleset | Có thể run trùng khi sự kiện tới trễ (vô hại) | tsulink |
| B. Commit rỗng/đóng-mở PR | Không đổi workflow | Cũng đi qua hàng đợi sự kiện đang nghẽn - vô ích lúc sự cố, rác lịch sử | (loại) |
| C. Bypass ruleset để gộp | Nhanh | Hạ bảo mật, trái ADR-0002/0005 | (loại) |

## 6. Tiêu chí xong

- Bộ quy ước phát hành bản có quy tắc + `ci-cho.sh` phân phối; repo con đồng bộ thêm `workflow_dispatch`.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: ĐÓNG. Gộp với KN2: `scripts/ci-cho.sh` phân phối qua `sync-scripts.list` (nhiều PR, chạy nền một lần, dispatch một lần/SHA sau 10 phút); cổng `check-standards.sh` mục 5h LƯU Ý workflow `pull_request` thiếu `workflow_dispatch`; `AGENT_PROTOCOL` 4.3.2 + `GIT_WORKFLOW` 4.6/6. Bộ quy ước v12.3.0 - tsulink sync rồi có thể bỏ bản riêng.
