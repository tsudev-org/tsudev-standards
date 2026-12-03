# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Tên kho Scoop cục bộ `tsudev` → `tsumind` trong PACKAGING.md

- **Mã phiếu**: 20261203-HD5
- **Từ**: `tsumind-org/tsumind` (website chính, phiên `tsudev`) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 15:30 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026, bộ quy ước `13.6.0` - chờ chủ dự án duyệt PR)
- **Ưu tiên / hạn**: thấp
- **AKB**: không

## 1. Bối cảnh

Phiếu `20261203-WEB2` của TsuDisk: website `disk.tsumind.com` đã hướng dẫn `scoop bucket add tsumind https://github.com/tsumind-org/scoop-bucket`
+ `scoop install tsumind/tsudisk`, đề nghị `/apps` đổi theo. Lệnh Scoop ở `/apps` sinh chung cho mọi app (một kho), nên website
chính đổi tên kho cục bộ thành `tsumind` cho TẤT CẢ (nhánh `feat/web2-tsudisk`; theo D-18 "mọi tên tsudev đổi thành tsumind").
`install.ps1` nhận cả máy đã thêm kho dưới tên cũ `tsudev` (dùng tiếp, không thêm bản sao).

`docs/PACKAGING.md` dòng 14 (bản mới nhất, 02/12/2026) vẫn ghi `scoop bucket add tsudev ...` / `scoop install tsudev/<ten>`.

## 2. Việc / đề xuất cụ thể

- [x] PACKAGING.md dòng 14: đổi tên kho cục bộ thành `tsumind` (`scoop bucket add tsumind https://github.com/tsumind-org/scoop-bucket`,
      `scoop install tsumind/<ten>`); ghi chú: máy đã thêm tên `tsudev` vẫn cập nhật bình thường (cùng URL kho), script cài nên
      nhận cả hai tên thay vì thêm kho thứ hai.

## 3. Bằng chứng

- `disk.tsumind.com` (deploy-2026.12.03.2, commit `e28a44a` repo tsudisk) - lệnh `scoop install tsumind/tsudisk`.
- Website chính: `packages/ui/src/lib/ecosystem.ts` (`installCommands`, `installPlan`), `apps/frontend-main/public/install.ps1`.

## 4. Bài học rút ra

- Tên kho Scoop cục bộ là chữ người dùng gõ, không phải định danh kho - đổi được mà không gãy gì, miễn script cài không mặc định
  một tên duy nhất (nếu không sẽ thêm bản sao thứ hai của cùng kho).

## 6. Tiêu chí xong

- PACKAGING.md ghi `tsumind`; repo sản phẩm sync bản quy ước đó.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `docs/PACKAGING.md` v1.4.0: bảng mục 1 in `scoop bucket add tsumind ...` + `scoop install tsumind/<ten>`; mục 1.1 mới (tên kho cục bộ chuẩn `tsumind`; máy có tên `tsudev` cùng URL vẫn cập nhật; script cài `MUST` tìm kho theo URL, `MUST NOT` thêm bản sao); mục 2.1 lệnh chuyển tên và URL `catalog.json` của Scoop đổi sang `tsumind-org`.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: nhánh `feat/web2-tsudisk` của website chính khớp quy ước mới; repo sản phẩm nhận qua sync `13.6.0` (phiếu con `FM1`).
