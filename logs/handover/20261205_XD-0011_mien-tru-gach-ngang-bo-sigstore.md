# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - XD-0011: cổng gạch ngang chặn bó Sigstore mà XD-0007 bắt buộc

- **Mã phiếu**: XD-0011
- **Từ**: tsumind (website chính, phiên XK1) - **Đến**: tsumind-standards
- **Thời điểm**: 05/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ
- **Ưu tiên / hạn**: cao - chặn PR tsumind-org/tsumind#504 (công bố tuyên bố liên tục khoá, hạn DP-0005 18/12/2026)
- **AKB**: không

## 1. Bối cảnh / xung đột

XD-0007 (`13.42.0`, DISTRIBUTION_TRUST 2.1 điểm 5) BẮT BUỘC công bố bó `<ma>.json.sigstore.json` cạnh tuyên bố khi có khoá nghi lộ.
Bó do `cosign sign-blob --bundle` sinh, phải giữ NGUYÊN BYTE (cosign `verify-blob` kiểm). Trong bó, checkpoint Rekor dùng định dạng
"signed note" chuẩn của nhật ký minh bạch: dòng chữ ký bắt đầu bằng em-dash U+2014 (`\n— rekor.sigstore.dev <chữ ký>`). Đây là
một phần dữ liệu đã ký - sửa là bó hỏng.

`scripts/check-standards.sh` mục 4 quét `*.json` và chỉ miễn `DASH_SKIP='^(migrations/|.*/migrations/|assets/brand/)'` ⇒ job
"Kiểm quy ước" của #504 TRƯỢT: `còn em-dash (U+2014) trong: apps/frontend-main/public/.well-known/tsumind/key-continuity/tsumind.json.sigstore.json`.
Repo con không sửa được `check-standards.sh` (bản đồng bộ, `--check` bắt lệch). Mọi sản phẩm làm theo XD-0007 sẽ gặp đúng lỗi này.

## 2. Đề xuất cụ thể

- [x] Thêm miễn trừ cho tệp chữ ký do máy sinh, theo ĐUÔI chứ không theo thư mục: `DASH_SKIP` thêm `|\.sigstore\.json$`
      (cân nhắc cả `\.intoto\.jsonl$` cho chứng thực nguồn gốc nếu sau này công bố cạnh Release).
- [x] Ghi lý do vào AGENTS.md mục 7.1 (ngoại lệ 4: tệp chữ ký/nhật ký minh bạch do công cụ sinh, bất biến byte).
- [ ] Phát hành bản vá + báo tsumind để sync rồi chạy lại #504.

## 3. Bằng chứng

- Run CI: https://github.com/tsumind-org/tsumind/actions/runs/47506220356 (job "Kiểm quy ước").
- Đoạn bó quanh vị trí U+2014: `...VfiL/1d8Rn2tUpbwdJ+OScJ6mRUfgORPLW7x17tBY6U=\n\n— rekor.sigstore.dev wNI9ajBGAiEA...` (dữ liệu công khai).

## 4. Bài học rút ra

- Cổng quét văn bản phải phân biệt tệp NGƯỜI viết với tệp CÔNG CỤ sinh có ràng buộc byte (chữ ký, bó minh bạch, lockfile). Khi một
  quy ước bắt buộc công bố một định dạng ngoài, rà luôn các cổng quét chung xem định dạng đó có lọt qua được không.

## 6. Tiêu chí xong

- `check-standards.sh` của bản mới không báo em-dash cho `*.sigstore.json`; #504 xanh job "Kiểm quy ước" sau khi sync.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `13.44.1` - `check-standards.sh` mục 4 miễn tệp đuôi `.sigstore.json` khi là JSON hợp lệ, `mediaType`
  bắt đầu bằng `application/vnd.dev.sigstore.bundle` và gạch dài chỉ nằm trong `tlogEntries[*].inclusionProof.checkpoint.envelope` (siết
  hơn đề xuất: chỉ theo đuôi thì đổi tên tệp thường là lách được - rà opus góp ý); in LƯU Ý số bó được miễn.
  AGENTS.md mục 7.1 ngoại lệ 4; `scripts/test-sigstore-exempt.sh` 7 ca (bó thật được miễn; tệp giả, bó giả có mediaType, bó kèm gạch dài
  ngoài checkpoint, JSON hỏng, bó đổi đuôi `.json` đều trượt) chạy trong CI. `*.intoto.jsonl` không cần miễn - `.jsonl` không nằm trong phạm vi quét.
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: sau khi có thẻ `v13.44.1`, chạy `sync-standards.sh` nâng ghim lên `v13.44.1` trong #504 rồi chạy lại job
  "Kiểm quy ước". Bó phải có `mediaType` (cosign v2+ luôn ghi); CI cần `python3` (runner ubuntu có sẵn).
