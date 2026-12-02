# PHIẾU XOAY KHOÁ - token Cloudflare `tsumind-pages-deploy-20261201` thừa quyền "Account API Tokens Write"

> Mẫu theo `SECURITY_BASELINE.md` mục 12.3. **KHÔNG ghi giá trị bí mật, kể cả một phần, vào phiếu này.**

- **Mã phiếu**: 20261202-XK2
- **Trạng thái**: ĐÓNG (02/12/2026)
- **Người phát hiện**: phiên điều phối (projects-40) - **Thời điểm**: 02:15 02/12/2026
- **Mức độ**: Cao (không lộ giá trị; phạm vi quyền quá rộng)

## 1. Bí mật

| Tên biến / loại | Dịch vụ + phạm vi quyền | Nơi lưu hiện tại | Nơi đang dùng (phải cập nhật khi xoay) |
| --- | --- | --- | --- |
| `CLOUDFLARE_API_TOKEN` - Account API token "tsumind-pages-deploy-20261201" | Cloudflare account `9541f44e…`: **Pages Write + Account API Tokens Write** | `~/.config/tsumind/cloudflare-tsumind-pages.env` (600) | tsutramon nhánh `chore/tk1-token-tang-1` `scripts/deploy-website.sh`; đích tầng 1 của 13 phiếu con TK1-ADR3 |

## 2. Lộ ở đâu, khi nào

- Không lộ giá trị. Ảnh dashboard chủ dự án gửi 02/12/2026 cho thấy token có thêm quyền **Account API Tokens Write**: token đó tạo
  được token account MỚI với quyền bất kỳ ⇒ thực chất ngang quyền toàn account, trái ADR-0003 tầng 1 ("Pages Edit", tối thiểu quyền) và
  STATE ghi "chỉ Pages Edit".

## 3. Việc của chủ dự án

- [x] Dashboard › Manage Account › Account API Tokens › `tsumind-pages-deploy-20261201` › Edit: BỎ quyền "Account API Tokens Write"
      (giữ Pages Write; đọc hạn bằng `accounts/<id>/tokens/verify` không cần quyền này). Sửa quyền không đổi giá trị token.
- [x] Lúc Edit: đặt TTL tới tối đa 30 ngày (gia hạn theo TK1 mục 69) nếu đã tới ngày nhắc 17/12.
- [x] Báo phiên điều phối để kiểm chứng deploy Pages vẫn chạy + ghi kết quả mục 4.

## 4. Kết quả
- 02/12/2026 - chủ dự án báo đã bỏ quyền "Account API Tokens Write" (giữ Pages Write) và gia hạn tới 02/03/2027; `tokens/verify`
  vẫn active; tsutramon deploy production thật bằng token này ĐẠT (~02:15). Quyền đo theo báo cáo chủ dự án (verify không trả quyền).
