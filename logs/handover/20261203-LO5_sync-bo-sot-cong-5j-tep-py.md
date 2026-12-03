# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - sync bỏ sót `check-kien-truc-phu.py` ⇒ cổng 5j không chạy ở repo con

- **Mã phiếu**: 20261203-LO5 (`LO` lỗi ở repo khác)
- **Từ**: `tsumind-org/tsuguard` (phiên `tsuguard`, phiếu KN5R) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 19:23 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026, bộ quy ước `13.10.1`)
- **Ưu tiên / hạn**: cao - mọi repo con sync `v13.10.0` đều KHÔNG có cổng 5j thật (chỉ một LƯU Ý), trong hạn KN5R 10/12/2026
- **AKB**: không

## 1. Bối cảnh

Sync `v13.10.0` vào tsuguard (`./scripts/sync-standards.sh --ref v13.10.0`) báo "Đã xác minh toàn vẹn theo MANIFEST.sha256", `--check`
báo khớp, nhưng `.standards/scripts/check-kien-truc-phu.py` KHÔNG được chép. Cổng 5j trong `check-standards.sh` thấy thiếu tệp ⇒ chỉ
LƯU Ý rồi bỏ qua: repo có job ARM64 tự chạy (tsufiles, lotus-share, ubnd-app...) vẫn XANH sau khi sync.

## 2. Việc / đề xuất cụ thể

- [x] `scripts/sync-standards.sh` dòng 173: regex `^[A-Za-z0-9._-]+\.sh$` chỉ nhận `.sh` ⇒ nới thành `\.(sh|py)$` (vẫn không đường dẫn).
      Lưu ý bẫy LO1: repo con chạy bản sync CŨ (`v12.1.1`-`v13.10.0`) vẫn lọc `.sh` ⇒ lần sync đầu lên bản sửa vẫn thiếu `.py`; cần
      chạy sync lần hai (bản sync mới đã được chép), hoặc bản sửa thêm bước tự chạy lại / cổng 5j dùng `.standards/scripts/` sau khi
      sync tự cập nhật chính nó trước.
- [x] `--check`: tệp có trong `MANIFEST.sha256` mà thiếu ở bản sao ⇒ báo LỆCH (hiện `--check` báo OK dù thiếu tệp cổng).
- [x] Cân nhắc nâng LƯU Ý "thiếu check-kien-truc-phu.py" ở 5j thành TRƯỢT khi `.standards/VERSION` >= 13.10.0 (thiếu tệp = sync hỏng,
      không phải bản cũ).

## 3. Bằng chứng

```text
$ ./scripts/sync-standards.sh --ref v13.10.0
Đã xác minh toàn vẹn theo MANIFEST.sha256.
Đã đồng bộ bộ quy ước v13.10.0 vào ./.standards
$ ls .standards/scripts/check-kien-truc-phu.py
ls: cannot access ...: No such file or directory
$ ./scripts/check-standards.sh
5j. Kiến trúc phụ (ARM64) chỉ chạy tay (ADR-0009 mục 2.2.1)
  LƯU Ý thiếu .standards/scripts/check-kien-truc-phu.py - chạy ./scripts/sync-standards.sh (bộ quy ước >= 13.10.0)
KẾT QUẢ: đạt cổng kiểm (8 lưu ý).
```

`git show v13.10.0:MANIFEST.sha256` có `scripts/check-kien-truc-phu.py`; `origin/main` (`37ade23`) vẫn lọc `\.sh$`. Chạy bản trung tâm
trực tiếp trên tsuguard: `python3 -I <trung tâm>/scripts/check-kien-truc-phu.py --root .` ⇒ rc 0.

## 4. Bài học rút ra

- Cổng mới viết bằng ngôn ngữ khác `.sh` phải đi qua đúng bộ lọc của bản sync CŨ đang nằm ở repo con - test phát hành nên sync thử từ
  bản sync của nhãn trước vào một repo mẫu rồi chạy cổng mới, không chỉ chạy cổng trong repo trung tâm.
- "Thiếu tệp cổng ⇒ LƯU Ý" an toàn cho repo ghim bản cũ nhưng che lỗi sync ở bản mới: gắn mức theo `VERSION` đang ghim.

## 6. Tiêu chí xong

- Repo con sync bản sửa có `.standards/scripts/check-kien-truc-phu.py`; 5j in ĐẠT/TRƯỢT thật; `--check` bắt được tệp thiếu.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: (1) cổng 5j thành vỏ `scripts/check-kien-truc-phu.sh` nhúng Python (xoá `.py`; 24/24 ca test) - giải luôn bẫy LO1 vì sync
  v12.1.1-v13.10.0 ở repo con chép mọi `*.sh` trong `sync-scripts.list`; bộ lọc sync nay nhận `\.(sh|py)$`. (2) `--check` đối chiếu cả
  `sync-scripts.list`: thiếu tệp khi đã ghim đúng bản trung tâm ⇒ LỆCH. (3) 5j: ghim >= 13.10.1 mà thiếu cổng ⇒ TRƯỢT; cũ hơn ⇒ LƯU Ý.
  Thử đầu-cuối (repo giả, sync `v13.10.0` kéo gói mới qua `curl` giả): lần sync ĐẦU đã có `check-kien-truc-phu.sh`; xoá tệp ⇒ `--check` rc 1
  "LỆCH: thiếu ..."; 5j TRƯỢT "sync hỏng"; sync lại ⇒ 5j ĐẠT, `--check` OK.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: sau khi release `v13.10.1`: `./scripts/sync-standards.sh --ref v13.10.1` (một lần là đủ), nên cập nhật luôn
  `scripts/sync-standards.sh` theo lệnh `cp` sync in ra. Phiếu con KN5R của 15 repo dùng 13.10.1 thay 13.10.0.
