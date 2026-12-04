# PHIẾU KN-0019 - Lọc tag/mã băm của Release trước khi sinh manifest kho gói

- **Mã phiếu**: KN-0019
- **Từ**: homebrew-tap (phiên `homebrew-tap-5f`) - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Liên quan**: RQ1, `PACKAGING.md` mục 4 (CI sinh manifest từ `SHA256SUMS`); PR tsumind-org/homebrew-tap#20

## 1. Phát hiện

`homebrew-tap/tools/cap-nhat.py` lấy `tag_name` của `releases/latest` rồi chèn thẳng vào tệp Ruby của cask (`version "..."`). Cask là mã
Ruby chạy trên máy người cài. Nếu tài khoản phát hành hoặc một Release bị chiếm, tag dạng `1"; system("...")` sẽ thành mã thực thi phân
phối qua `brew upgrade`. Mã băm từ `SHA256SUMS` cũng được chèn mà không kiểm định dạng.

## 2. Cách sửa đã áp (PR #20)

- Phiên bản phải khớp `[0-9][0-9A-Za-z.-]{0,63}` (`re.fullmatch`), mã băm đúng `[0-9a-f]{64}`; sai ⇒ dừng, không ghi.
- Test không cần mạng (`tools/test_cap_nhat.py`) với ca chèn mã: `1"; system("x")`, `#{`id`}`, xuống dòng, chuỗi rỗng.

## 3. Đề xuất cho bộ quy ước

- [x] `PACKAGING.md` mục sinh manifest: `MUST` lọc phiên bản và mã băm theo danh sách ký tự cho phép trước khi ghi vào manifest
      (cask Ruby, Scoop JSON, winget YAML, `nfpm`), kèm test ca chèn mã.
- [x] Gửi phiếu tới `scoop-bucket`, winget, `linux-packages` để tự kiểm công cụ sinh manifest của mình (JSON/YAML ít nguy hiểm hơn Ruby,
      nhưng chuỗi lạ vẫn có thể đổi URL tải hoặc làm vỡ tệp).

## 4. Bài học rút ra

- Dữ liệu từ Release của chính tổ chức mình vẫn là dữ liệu không tin cậy khi nó được chèn vào mã chạy trên máy người dùng: lọc theo danh
  sách cho phép, không theo danh sách cấm.

## 5. Kết quả (phiên nhận điền)

- **Đã làm**: `PACKAGING.md` v1.6.0 mục 4 điểm 2 (bộ quy ước v13.30.0); phiếu `LO-0009` (scoop-bucket), `LO-0010` (linux-packages). Winget nộp ở kho
  `microsoft/winget-pkgs`: quy tắc trên áp cho workflow phát hành của từng sản phẩm.
- **Ngày**: 04/12/2026
