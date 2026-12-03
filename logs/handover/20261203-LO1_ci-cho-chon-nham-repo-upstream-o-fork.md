# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - `ci-cho.sh` chọn nhầm repo upstream khi repo là fork

- **Mã phiếu**: 20261203-LO1 (`LO` lỗi ở repo khác)
- **Từ**: `tsumind-org/tsufiles` (phiên NB1R) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 03/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên / hạn**: vừa - bản vá kế của `scripts/ci-cho.sh`
- **AKB**: không

## 1. Bối cảnh

Lần chạy thật đầu tiên của `.standards/scripts/ci-cho.sh 197` (bộ quy ước v12.3.0) ở tsufiles in `ci-cho: KnifeLemon/Filee, đích: 197`
rồi thoát mã **1** (như "có check đỏ") ngay. Nguyên nhân: dòng 62 `REPO="${REPO:-$(gh repo view --json nameWithOwner ...)}"` - repo có
remote `upstream` (hard fork) và chưa đặt `gh repo set-default` nên `gh repo view` trả repo upstream. API `pulls/197` của repo upstream
không có PR đó ⇒ script coi là lỗi đích nhưng trả mã 1 thay vì 4 (lỗi dùng/công cụ).

## 2. Việc / đề xuất cụ thể

- [ ] Lấy REPO từ `git remote get-url origin` (chuẩn hoá về `owner/name`) trước, `gh repo view` chỉ làm dự phòng; hoặc kiểm `gh repo
      set-default --view` và dừng mã 4 kèm gợi ý `gh repo set-default <org/repo>` khi khác `origin`.
- [ ] Không đọc được PR/SHA của đích ⇒ thoát mã **4** (không phải 1), in rõ "không thấy PR <n> ở <repo>".
- [ ] Thêm ca vào `scripts/test-ci-cho.sh`: repo có `upstream` khác `origin`.

## 3. Bằng chứng

- `git remote -v` tsufiles: `origin tsumind-org/tsufiles`, `upstream KnifeLemon/Filee`. Sau `gh repo set-default tsumind-org/tsufiles`
  (hoặc `REPO=tsumind-org/tsufiles`) script chạy đúng: `ci-cho: XANH 197 (745931ac75c8) - 16 check github-actions`.

## 4. Bài học rút ra

- Script dùng `gh` trên repo fork phải ghim repo đích (`-R`/`REPO`/`origin`), không dựa vào mặc định của `gh` (bộ nhớ agent tsufiles
  đã có bài học tương tự "gh needs -R" cho NuGet lock).

## 6. Tiêu chí xong

- `ci-cho.sh` chạy đúng trên repo fork chưa đặt `gh repo set-default`; đích không tồn tại ⇒ mã 4.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
- **Ghi chú cho phiên gửi**:
