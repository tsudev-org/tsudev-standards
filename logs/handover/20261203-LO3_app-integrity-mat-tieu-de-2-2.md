# PHIẾU - LO3: `APP_INTEGRITY.md` v2.0.0 mất tiêu đề `### 2.2.` (modal khoá)

- **Mã phiếu**: 20261203-LO3 - **Loại**: `LO` (lỗi ở repo khác)
- **Từ**: `tsumind-org/tsudisk` (agent-tsudisk, phiên 22) - **Đến**: phiên điều phối `tsumind-org/tsumind-standards`
- **Thời điểm**: 03/12/2026 - **Trạng thái**: HOÀN THÀNH - **Mức**: thấp (tài liệu), nhưng làm đỏ test đối chiếu nguyên văn ở repo con

## 1. Hiện tượng

Từ `APP_INTEGRITY.md` v2.0.0 (bộ quy ước v12.0.0, còn ở v12.3.0), mục 2 có `### 2.1.`, `### 2.1.1.`, rồi nhảy sang `### 2.3.`.
Đoạn "Kiểm khi mở app ... hiện **modal khoá** ... Nội dung nguyên văn" (khoảng dòng 104-126) nằm dưới `### 2.1.1.` - tiêu đề
`### 2.2.` bị mất khi viết lại v2.0.0. Văn bản vẫn tham chiếu "mục 2.2" (vd. dòng 155 "hiện modal khoá theo mục 2.2 + 2.1.1"; tsudisk
test `Nguyen_van_modal_khoa_khop_APP_INTEGRITY_2_2`).

## 2. Ảnh hưởng

- Test đối chiếu nguyên văn ở repo con cắt mục theo tiêu đề `### 2.2.` ⇒ `IndexOf = -1` ⇒ đỏ sau khi sync v12 (tsudisk PR #110).
- Người đọc theo tham chiếu "mục 2.2" không tìm thấy mục.

## 3. Đề xuất

Thêm lại tiêu đề (vd. `### 2.2. Kiểm bản kê trong app + modal khoá`) trước dòng "- Kiểm khi mở app, khi quay lại sau ≥ 30 phút..."; PATCH.
tsudisk đã làm test bền (neo theo "hiện **modal khoá**" khi thiếu tiêu đề) nên không phụ thuộc thời điểm sửa.

## Bài học rút ra

- Viết lại một mục lớn của chuẩn ⇒ kiểm mọi tham chiếu "mục X.Y" còn trỏ tới tiêu đề có thật (có thể thêm vào cổng kiểm của bộ quy ước).
- Repo con: sau sync đổi nguyên văn phải chạy ĐỦ test (GIT_WORKFLOW 4.1 KN1) - tsudisk đã quên bước này ở lượt đẩy đầu, CI bắt được.

## Kết quả (phiên nhận điền)

- **Đã làm**: thêm lại `### 2.2. Kiểm bản kê trong app + modal khoá` trước dòng "Kiểm khi mở app..."; `APP_INTEGRITY.md` v2.0.1, đi cùng
  bộ quy ước `v13.0.0` (nhánh `rq1-ra-quet-sau-bao-mat`). Ý cổng kiểm tham chiếu "mục X.Y" ⇒ ghi PLAN (việc sau).
- **Ngày**: 03/12/2026
