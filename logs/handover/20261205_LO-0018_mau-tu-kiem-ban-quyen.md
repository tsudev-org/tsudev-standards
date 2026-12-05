# PHIẾU LO-0018 - mẫu `bao-ve-ban-quyen-tu-kiem.yml` không chạy khi PR sửa workflow cổng

- **Mã phiếu**: LO-0018
- **Từ**: tsudev (website chính `tsumind-org/tsumind`) - **Đến**: tsumind-standards
- **Thời điểm**: 05/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: thấp

## 1. Bối cảnh

Khi làm phiếu HD-0036 (chép cổng bản quyền chuẩn v13.44.1 vào tsumind-org/tsumind, PR #510), so mẫu `templates/ban-quyen/` với bản
đang chạy ở repo thì thấy mẫu `bao-ve-ban-quyen-tu-kiem.yml` LÙI so với bản repo:

- `on.pull_request.paths` của mẫu bỏ dòng `'.github/workflows/bao-ve-ban-quyen*'` ⇒ PR chỉ sửa workflow cổng (hoặc workflow tự kiểm)
  không chạy `node --test` - đúng loại PR rủi ro nhất với cổng.
- Mẫu bỏ chú thích giải thích vì sao tách workflow (job skipped trùng tên `Bảo vệ bản quyền` được tính ĐẠT cho required check).
- Mẫu `bao-ve-ban-quyen.yml` có một dòng trống thừa ở cuối tệp (prettier repo con sẽ đổi ⇒ lệch nguyên văn).

## 2. Việc / đề xuất cụ thể

- [x] Thêm lại `'.github/workflows/bao-ve-ban-quyen*'` vào `paths` của mẫu tự kiểm.
- [x] Bỏ dòng trống cuối `bao-ve-ban-quyen.yml`.
- tsumind-org/tsumind GIỮ hai workflow hiện có cho tới khi mẫu sửa (PR #510 chỉ chép `.mjs` + `.test.mjs`).

## 3. Bằng chứng

- `diff .standards/templates/ban-quyen/bao-ve-ban-quyen-tu-kiem.yml .github/workflows/bao-ve-ban-quyen-tu-kiem.yml` ở repo tsudev.

## 4. Bài học rút ra

- Chép "nguyên văn" từ mẫu chung vẫn phải so với bản đang chạy trước: mẫu có thể lùi một rào chắn mà bản cục bộ đã có.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: bộ quy ước `13.46.1` - mẫu tự kiểm thêm lại path `.github/workflows/bao-ve-ban-quyen*` + chú thích tách workflow (giữ `workflow_dispatch` theo LO-0012); bỏ dòng trống cuối `bao-ve-ban-quyen.yml`. tsudev: sau khi đồng bộ `13.46.1` thì thêm `workflow_dispatch:` vào bản `.github/workflows/bao-ve-ban-quyen-tu-kiem.yml` của repo (bản repo đang thiếu so với mẫu) để cổng 5d khớp.
- **Ngày**: 05/12/2026
