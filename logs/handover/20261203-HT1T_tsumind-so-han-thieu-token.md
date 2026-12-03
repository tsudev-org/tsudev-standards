# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - HT1T: kết quả TK1-ADR3 ở repo `tsumind` + sổ hạn thiếu 3 tệp

- **Mã phiếu**: 20261203-HT1T (`KN` + báo phiên điều phối theo phiếu `20261202-TK1-ADR3` mục 2-3)
- **Từ**: `tsumind-org/tsumind` (`~/projects/tsudev`, Phase TK2, PR #470) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (03/12/2026; token Render/Neon/Resend xoay xong qua phiếu HD7)
- **Ưu tiên / hạn**: thấp

## 1. Bối cảnh

Repo `tsumind` đã xếp tầng token theo ADR-0003 (bảng `AGENTS.md` B.1). Deploy 3 Worker đọc tầng 1
`~/.config/tsumind/cloudflare-tsumind-workers.env` (chủ dự án thêm R2 + D1 ngày 03/12); `--kiem` chỉ đọc đạt cả 3; deploy thật
`tsudev-console` bằng tầng 1 thành công (version `c9e59f61`).

## 2. Việc / đề xuất cụ thể (cho phiên điều phối)

- [ ] Ghi sổ hạn (`~/.local/share/tsumind/so-han.tsv`) cho 3 tệp CHƯA có dòng (tên, không giá trị):
  - `~/.config/tsudev/render.env` (`RENDER_API_KEY`) - tầng 1 nhóm `render` (đọc log); Render không đặt hạn ⇒ cần quy ước xoay định kỳ.
  - `~/.config/tsudev/neon.env` (`NEON_DATABASE_URL`) - tầng 2 (project Neon), mật khẩu role; không hạn.
  - `~/.config/tsudev/resend.env` (`RESEND_API_KEY`) - trùng vai trò `~/.config/tsumind/resend.env` (đã có sổ) ⇒ đề xuất gộp + chủ dự án thu hồi bản thừa.
- [ ] Token cũ hết chỗ dùng trong repo `tsumind`: `~/.config/tsudev/cloudflare.env`, `~/.config/tsudev/cloudflare-access.env` (đều đã
      không còn trên máy). `~/.config/tsumind/cloudflare.env` (hạ tầng) KHÔNG còn được repo này dùng để deploy.
- [ ] Ghi chú sổ hạn dòng `cloudflare-tsumind-workers.env`: quyền nay gồm `Workers R2 Storage: Edit` + `D1: Edit` (03/12).

## 4. Bài học rút ra

- Token nhóm `workers` thiếu R2/D1 thì Worker OpenNext có cache R2 hỏng GIỮA lúc deploy (sau khi dựng). Dò quyền chỉ đọc theo binding
  trong `wrangler.jsonc` trước khi ghi - mẫu `scripts/cloudflare-token.js` repo `tsumind`; AKB LES-20261203-1610-c39f.

## 7. Kết quả (phiên nhận điền)

- **Đã làm** (phiên điều phối): `noleak-inspect` xác nhận 3 tệp `KEY=VALUE`, quyền 600. Sổ hạn thêm 3 dòng bằng `so-han.py them`:
  `render.env` (khong-han, ghi chú xoay 90 ngày), `neon.env` (khong-han, xoay bằng reset mật khẩu role), `resend.env` đánh dấu THỪA (đề xuất
  chuyển chỗ dùng sang `~/.config/tsumind/resend.env` rồi chủ dự án thu hồi bản thừa - chuyển trước, thu hồi sau). Dòng
  `cloudflare-tsumind-workers.env`: quyền thêm "Workers R2 Storage Edit + D1 Edit (03/12)". `so-han.py kiem` nay nhắc 2 token không hạn.
  Mục token cũ `~/.config/tsudev/cloudflare*.env`: đã không còn trên máy - không cần làm gì; ghi nhận `~/.config/tsumind/cloudflare.env`
  chỉ còn cho hạ tầng (phiên điều phối).
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: 👤 chủ dự án: tạo lại Render API key / đặt lịch xoay Neon (Render, Neon không đặt hạn được), gộp + thu hồi
  Resend thừa. Agent không tự tạo/xoay token (ADR-0003).
