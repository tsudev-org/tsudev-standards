# PHIẾU HD-0009 - Gặp tên cũ của sản phẩm (kể cả tên dự án gốc) thì đổi sang tên thuộc hệ TsuMIND

- **Mã phiếu**: HD-0009
- **Từ**: `tsumind-org/scoop-bucket` - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: cao (chủ dự án yêu cầu trực tiếp 04/12/2026)
- **AKB**: không

## 1. Bối cảnh

Chủ dự án yêu cầu bổ sung quy tắc cho toàn hệ: trong suốt quá trình xây dựng, phát triển, mọi lập trình viên/agent gặp tên gọi hoặc nội dung
giấy phép còn dùng tên cũ thì đổi sang tên phù hợp thuộc hệ sinh thái TsuMIND. Ví dụ chủ dự án nêu:

- TsuFiles: tên cũ `filee`/`Filee`. Gặp trong nội dung, thông tin, giấy phép thì phải đổi.
- Lotus Share: tên cũ `LocalSend`/`Tien Do Nam`, nay là `lotus-share`/`Lotus Share`.

`NAMING_CONVENTION.md` mục 21 mới nói tới tên `TsuDEV`/`tsudev`, chưa nói tới tên cũ của từng sản phẩm và của dự án gốc.

## 2. Việc / đề xuất cụ thể

- [x] Thêm vào `NAMING_CONVENTION.md` mục 21 quy tắc trên, kèm bảng tên cũ → tên mới theo sản phẩm (`Filee` → `TsuFiles`, `LocalSend` →
      `Lotus Share`, các sản phẩm khác do phiên điều phối rà).
- [x] Phạm vi đổi: giao diện, README, tài liệu, website, hồ sơ cửa hàng, tên tệp, không gian tên và chú thích trong mã, câu tự mô tả trong tệp
      giấy phép, dòng bản quyền của CHÍNH chủ dự án (`tsudev` → `TsuMIND`).
- [x] Ghi rõ phần KHÔNG đổi (mục 5 dưới đây) ngay cạnh quy tắc, để agent không tìm-thay thế hàng loạt cả dòng bản quyền của người khác.
- [x] Mở rộng `check-naming.sh` bắt tên cũ theo sản phẩm, bỏ qua `LICENSE`, `NOTICE`, `THIRD-PARTY-NOTICES*` và dòng có chữ `Copyright`.
- [x] Gửi phiếu con cho `tsufiles`, `lotus-share` và repo khác có dự án gốc.

## 3. Bằng chứng

- `tsufiles/LICENSE:3`: `Copyright (c) 2026 Myeonggu Kim (KnifeLemon) and Filee contributors` (MIT) - bản quyền của người khác, giữ.
- `tsufiles/LICENSE:4`: `Copyright (c) 2026 tsudev and tsudev-files contributors` - của chủ dự án, đổi được.
- `tsufiles/THIRD-PARTY-NOTICES.md:3`: `Filee is MIT-licensed...` - câu tự mô tả sản phẩm, đổi thành TsuFiles.
- `lotus-share/LICENSE:189`: `Copyright 2022-2026 Tien Do Nam` (Apache-2.0) - giữ. `lotus-share/NOTICE` hiện đã đúng mẫu: tên sản phẩm mới, vẫn ghi
  công tác giả gốc.

## 4. Bài học rút ra

- Đổi tên sản phẩm và giữ ghi công tác giả gốc là hai việc khác nhau; làm được cả hai cùng lúc (mẫu: `lotus-share/NOTICE`).

## 5. Phương án và lý do

Giấy phép MIT buộc giữ dòng bản quyền và văn bản giấy phép trong mọi bản sao; Apache-2.0 mục 4(c), 4(d) buộc giữ thông báo bản quyền và ghi công.
Xoá hoặc thay tên tác giả gốc bằng TsuMIND là vi phạm giấy phép, có thể bị yêu cầu gỡ sản phẩm.

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Đổi mọi tên cũ, GIỮ dòng bản quyền/ghi công của tác giả gốc | Đúng thương hiệu, đúng giấy phép | Tên gốc còn ở vài dòng pháp lý | scoop-bucket (đề xuất) |
| B. Đổi cả dòng bản quyền của tác giả gốc | Không còn tên cũ nào | Vi phạm MIT/Apache-2.0 | hiểu theo nghĩa đen của yêu cầu |

Chủ dự án chưa xác nhận riêng ranh giới này; phiên gửi đã báo lại trong chat.

## 6. Tiêu chí xong

- Quy tắc có trong bộ quy ước đã phát hành; phiếu con đã gửi; cổng tên bắt được tên cũ theo sản phẩm mà không báo nhầm dòng bản quyền gốc.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: chọn phương án A. `NAMING_CONVENTION.md` mục 21.3, `check-naming.sh` thêm `NAMING_OLD` (bộ quy ước v13.33.0); phiếu con ở `tsufiles`, `lotus-share`, `tsutramon`.
- **Ngày**: 04/12/2026
