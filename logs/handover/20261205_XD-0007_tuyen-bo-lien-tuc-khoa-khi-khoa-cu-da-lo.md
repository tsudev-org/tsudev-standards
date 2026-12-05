# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Tuyên bố liên tục khoá khi khoá cũ đã coi như lộ (P7-T08)

- **Mã phiếu**: XD-0007
- **Từ**: tsumind (website chính, phiên Phase XK1) - **Đến**: tsumind-standards
- **Thời điểm**: 12:20 05/12/2026
- **Trạng thái**: ĐÓNG phía bộ quy ước (chờ tsumind ký + công bố theo khuôn v2)
- **Ưu tiên / hạn**: vừa - chặn ký `docs/key-continuity/tsumind.json` (DP-0005, hạn 18/12/2026)
- **AKB**: LES-20261205-1037-2a7a

## 1. Bối cảnh

Chủ dự án uỷ quyền 05/12/2026 xoay toàn bộ khoá trên máy trước mốc 29/11 (XK-0001). Repo `tsumind` đã:

- Xoay xong nhóm A (`EDGE_SIGNING_KEY*`, `INTERNAL_*`, `NEXTAUTH_SECRET`, token cron) qua `_PREV`, đo đầu-cuối, huỷ tệp cũ.
- Sinh khoá bản kê `tsu-versions-2026b`, JWKS đã công bố CẢ hai `kid`; máy chủ vẫn ký bằng `tsu-versions-2026` tới khi app ghim khoá
  mới (phiếu `HD-0029` gửi tsucwico, tsutmylink, tsuguard, tsudisk).
- Sinh khoá bản phát hành mới; việc đặt lên Render + OWNER ký lại các bản đang công bố đang chờ chủ dự án.

Bản nháp `docs/key-continuity/tsumind.json` khai hai khoá `changed: false` và câu "mọi khoá ký GIỮ NGUYÊN". Sau XK1 câu đó SAI.

## 2. Việc / đề xuất cụ thể

Xung đột: `DISTRIBUTION_TRUST.md` mục 5 (dòng 137) - "Không dùng tuyên bố để xoay khoá; xoay khoá là việc riêng, ký chéo khoá cũ ⇒ khoá mới
(P7-T08)". Nhưng khi khoá cũ CÓ THỂ ĐÃ LỘ thì chữ ký chéo bằng khoá cũ không chứng minh được gì (kẻ giữ khoá cũ ký chéo sang khoá của họ
cũng được). Cần bộ quy ước chốt khuôn:

- [ ] Trường hợp "đổi tên + xoay khoá vì nghi lộ": tuyên bố khai khoá cũ `changed: true` + lý do (`compromised_suspected`), khoá mới; ký
      bằng khoá MỚI; còn khoá cũ - có ký hay không?
- [ ] Neo tin cậy thay thế cho khoá mới (đề xuất ở mục 5).
- [ ] `kiem-lien-tuc-khoa.py`: chấp nhận khuôn mới (cổng `keyContinuity.test.ts` ở repo tsumind chạy công cụ này).

## 3. Bằng chứng

- `docs/key-continuity/tsumind.json` (repo tsumind), mục `statement`.
- JWKS: `curl -s https://tsumind.com/.well-known/tsudev/versions-jwks.json | jq '.keys[].kid'` ⇒ `tsu-versions-2026`, `tsu-versions-2026b`.
- Phiếu `tsumind/logs/handover/20261204_XK-0001_xoay-cloudflare-render.md` mục 2, 5.

## 4. Bài học rút ra

- Tuyên bố liên tục khoá chỉ có giá trị khi khoá ký nó còn tin được. Hệ cần một neo tin cậy NGOÀI khoá có thể bị lộ: khoá dự phòng
  cất ngoại tuyến, ghim sẵn trong app từ bản đầu (đề xuất trong HD-0029: "2 khoá ghim: hiện hành + dự phòng").

## 5. Phương án và lý do (bắt buộc với phiếu XD)

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Ký bằng khoá MỚI + khai khoá cũ `changed: true, reason: compromised_suspected`; neo tin cậy = bản app đã cài (HD-0029) + HTTPS `tsumind.com` + commit có chữ ký trên repo | Trung thực, không dựa vào khoá có thể đã lộ | Người chưa có bản app ghim khoá mới chỉ tin được qua HTTPS | tsumind (khuyến nghị) |
| B. Ký chéo bằng cả khoá cũ và mới (P7-T08 nguyên văn) | Đúng khuôn hiện có | Chữ ký khoá cũ vô nghĩa khi nghi lộ, dễ gây tin nhầm | chuẩn hiện hành |
| C. Hoãn tuyên bố tới khi xoay xong mọi khoá, ra một bản duy nhất | Một lần, gọn | Kéo DP-0005 quá hạn 18/12 | - |

## 6. Tiêu chí xong

- Bộ quy ước chốt khuôn (mục DISTRIBUTION_TRUST + `kiem-lien-tuc-khoa.py`), repo tsumind ký và công bố `tsumind.json` theo khuôn đó.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: chốt **phương án A**, bộ quy ước `13.42.0`: `DISTRIBUTION_TRUST.md` v1.7.0 mục 2.1 điểm 5, khuôn `v: 2` trong
  `kiem-lien-tuc-khoa.py` (80 ca kiểm thử) + `templates/lien-tuc-khoa/README.md` mục "Khuôn v: 2". Trả lời 3 câu ở mục 2:
  1. Khoá cũ khai `changed: true, status: retiring|retired, reason: compromised_suspected, replaced_by, retire_date`; khoá mới
     `changed: true, replaces`. Ký bằng khoá MỚI (và mọi khoá giữ nguyên). Khoá cũ **KHÔNG ký** - có `.sig` của nó thì cổng trượt.
  2. Neo tin cậy `trust_anchors` (bắt buộc khi có khoá nghi lộ): `https` đúng `https://tsumind.com/.well-known/tsumind/key-continuity/tsumind.json`
     + **`sigstore` bắt buộc**: workflow của `tsumind-org/tsumind` (nhánh `main` hoặc thẻ) ký keyless, bó `tsumind.json.sigstore.json`,
     CI website chạy `kiem-lien-tuc-khoa.py --sigstore` (cần `cosign`). `pinned-in-app` (app đã ghim `tsu-versions-2026b`, HD-0029) chỉ là
     lời khai bổ sung. Khoá cũ `compromised_suspected` được `retiring` (máy chủ còn ký bản kê tới `retire_date`).
  3. `kiem-lien-tuc-khoa.py` nhận khuôn mới; `v: 1` giữ nguyên. Câu `statement` còn "mọi khoá ... giữ nguyên" khi có khoá đổi ⇒ trượt.
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: sau khi đồng bộ `.standards` lên `13.42.0`, sửa `docs/key-continuity/tsumind.json` sang `v: 2`: hai khoá cũ
  (`tsu-versions-2026`, `tsu-2026-08-efdb94`) thành `retiring` + `compromised_suspected` (`retire_date` = ngày máy chủ thôi ký), thêm
  `tsu-versions-2026b` và khoá phát hành mới với `replaces`, viết lại `statement`, thêm `trust_anchors`. Chạy `--nhap` (thoát 3) rồi chốt
  SHA-256 và ký trong CI bằng khoá mới. Khoá phát hành mới chưa đặt lên Render ⇒ có thể công bố trước với `tsu-versions-2026b` nếu tách
  hai tệp không được (một tệp một sản phẩm) - khi đó để khoá phát hành `v: 1`/`changed: false` là SAI; chờ khoá mới rồi ký một lần.
