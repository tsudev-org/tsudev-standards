# PHIẾU TRAO ĐỔI KN - Sync bộ quy ước phải kèm bước sinh lại artifact màu giao diện

- **Mã phiếu**: KN-0002
- **Từ**: tsumind (Phase DP-0001) - **Đến**: tsumind-standards
- **Thời điểm**: 23:55 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026, bộ quy ước `v13.17.3`)
- **Ưu tiên / hạn**: thấp
- **AKB**: `ISS-20261203-2350-3618`

## 1. Bối cảnh

PR tsumind #484 (sync `12.1.0` ⇒ `13.15.0`) đỏ 1/17 check ở CI: `productAccents.generated.ts lệch .standards/tokens - chạy npm run
products:gen`. Bản chuẩn thêm màu nhấn sản phẩm `guard`, `tmylink`; artifact sinh từ `.standards/tokens` ở repo con không tự cập nhật.
`sync-standards.sh` báo "Nhớ commit ./.standards..." nhưng không nhắc sinh lại artifact; pre-push của repo không chạy cổng token nên chỉ
CI bắt được (mất một vòng CI).

Ghi nhận phụ: repo con đang ở bản sync cũ hơn `12.1.1` phải chạy sync HAI lần (lần 1 chép script mới, lần 2 mới chép cổng `.py` như
`tsu-phieu.py`) - phiên điều phối đã ghi vào `ID1_TRACKER.md`.

## 2. Đề xuất

- `sync-standards.sh`: khi `tokens/` trong gói nguồn đổi so với bản sao cũ, in nhắc "chạy bước sinh token/màu của repo (vd.
  `npm run tokens:sync && npm run products:gen`) + cổng `tokens:check` trước khi commit".
- `SYNC.md`: thêm bước "sinh lại artifact phụ thuộc `.standards/tokens`" vào checklist sau sync.

## 3. Bằng chứng

- CI run `47154063258` (tsumind-org/tsumind); sửa ở commit `a6a12d5` nhánh `chore/dp-0001-sync-standards-13-15`.

## 4. Bài học rút ra

- Artifact sinh từ bản sao chỉ-đọc lệch IM LẶNG khi bản sao đổi; cổng chỉ ở CI thì lỗi chỉ lộ sau khi đẩy.

## 5. Kết quả

- **Đã làm**: `sync-standards.sh` in `LƯU Ý` khi `tokens/` đổi (kèm script npm liên quan); `SYNC.md` v3.2.0 mục 5.3 checklist sau
  đồng bộ. Không cho script tự ghi đè chính nó (giữ thiết kế an toàn đã chốt) - ghi rõ bước chạy sync lần hai trong 5.3. Thử 3 ca trong repo
  tạm (lần đầu / không đổi / đổi) đạt.
- **Ngày**: 03/12/2026
