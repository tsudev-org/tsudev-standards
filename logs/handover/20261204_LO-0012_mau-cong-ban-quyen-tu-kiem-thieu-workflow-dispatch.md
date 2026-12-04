# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Mẫu `bao-ve-ban-quyen-tu-kiem.yml` thiếu `workflow_dispatch` (5d mâu thuẫn 5h)

- **Mã phiếu**: LO-0012
- **Từ**: scoop-bucket (phiên tiếp Phase TM9b) - **Đến**: tsumind-standards
- **Thời điểm**: 20:20 04/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: thấp
- **AKB**: không

## 1. Bối cảnh

Khi nâng cổng bản quyền theo phiếu DUY1R (scoop-bucket PR #52), chép nguyên văn `templates/ban-quyen/bao-ve-ban-quyen-tu-kiem.yml`
thì mất dòng `workflow_dispatch:`. Mục 5h của `check-standards.sh` (GIT_WORKFLOW 4.6) đòi mọi workflow chạy cho `pull_request` có
`workflow_dispatch`. Hai mục 5d và 5h vì vậy không thể cùng đạt: khớp bản chuẩn thì 5h báo lưu ý, giữ dòng đó thì 5d báo "lệch bản chuẩn".

## 2. Việc / đề xuất cụ thể

- [x] Thêm `workflow_dispatch:` vào `templates/ban-quyen/bao-ve-ban-quyen-tu-kiem.yml` (ngay sau khối `pull_request.paths`), nâng bản vá.
- [x] (Tuỳ chọn) Rà các mẫu workflow khác trong `templates/` có `pull_request` mà thiếu `workflow_dispatch`.

## 3. Bằng chứng

- `origin/main` (13.32.0) `templates/ban-quyen/bao-ve-ban-quyen-tu-kiem.yml`: `on:` chỉ có `pull_request`.
- scoop-bucket giữ dòng này (đã gộp ở PR #40); kết quả `check-standards.sh` trên nhánh PR #52:

```
5d. ... LƯU Ý cổng bản quyền lệch bản chuẩn: .github/workflows/bao-ve-ban-quyen-tu-kiem.yml
5h. ... ĐẠT   mọi workflow chạy cho pull_request đều có workflow_dispatch
```

## 4. Bài học rút ra

- Bản mẫu "chép nguyên văn" phải tự đạt mọi cổng của chính bộ quy ước. Nên thêm test chạy mục 5h trên `templates/**/*.yml`.
- Sửa mẫu xong, repo con không phải làm gì: sau khi đồng bộ, 5d tự đạt (scoop-bucket đã có đúng dòng này).

## 6. Tiêu chí xong

- Repo con chép mẫu mới thì cả 5d lẫn 5h đều ĐẠT.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: bộ quy ước v13.34.0 - thêm `workflow_dispatch:` vào mẫu; mục 5h ở bản trung tâm kiểm mọi mẫu workflow trong `templates/` (đã rà: chỉ mẫu này thiếu).
- **Ngày**: 04/12/2026
- **Ghi chú cho phiên gửi**: không phải làm gì; đồng bộ 13.34.0 thì 5d tự đạt.
