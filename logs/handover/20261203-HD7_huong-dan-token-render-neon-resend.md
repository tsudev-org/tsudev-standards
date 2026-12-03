# PHIẾU - HD7: hướng dẫn chủ dự án tạo lại Render API key, xoay mật khẩu role Neon, thu hồi Resend key thừa

- **Mã phiếu**: 20261203-HD7 (hướng dẫn từng bước cho chủ dự án; nguồn: phiếu `20261203-HT1T` + sổ hạn `so-han.py kiem`)
- **Từ / Đến**: phiên điều phối → phiên điều phối kế + chủ dự án
- **Thời điểm**: 03/12/2026 - **Trạng thái**: ĐÓNG (03/12/2026) - **Ưu tiên**: vừa (2 token KHÔNG HẠN, 1 khoá thừa)
- **Chuẩn**: `SECURITY_BASELINE.md` 12.1 (không xem giá trị), 12.2 (tệp 600/thư mục 700), 12.6 + ADR-0003 (agent không tự tạo/xoay token;
  gộp: chuyển chỗ dùng + kiểm chứng TRƯỚC, thu hồi SAU)

> Phiên kế: đọc phiếu này, trình bày lại cho chủ dự án TỪNG BƯỚC (một bước một lần, chờ chủ dự án báo xong), làm phần của agent
> (mục "Agent làm"), rồi điền mục 7. Agent KHÔNG mở/đọc giá trị token; chỉ kiểm bằng `noleak-inspect.py` + lệnh `--kiem` chỉ đọc.

## 0. Hiện trạng (03/12/2026, chỉ siêu dữ liệu)

| Tệp | Biến | Chỗ dùng đã biết | Vấn đề |
| --- | --- | --- | --- |
| `~/.config/tsudev/render.env` | `RENDER_API_KEY` | không thấy mã nào đọc theo tên (TK1 inventory); script mới `tsumind-infra/scripts/nhap-render-token.sh` ghi vào `~/.config/tsumind/render.env` | key không hạn, nằm ở thư mục tên cũ |
| `~/.config/tsudev/neon.env` | `NEON_DATABASE_URL` | không thấy mã nào đọc theo tên | mật khẩu role không hạn; chưa rõ dự án |
| `~/.config/tsudev/resend.env` | `RESEND_API_KEY` | `app-la-ban/docs/store/antivirus.md` (gửi email nộp antivirus) | trùng vai trò `~/.config/tsumind/resend.env` |

Render và Neon KHÔNG cho đặt ngày hết hạn ⇒ "có hạn" thực hiện bằng **lịch xoay 90 ngày** ghi trong sổ hạn (hook nhắc trước 14 ngày).

## 1. Render API key (thay key không hạn)

1. Chủ dự án mở https://dashboard.render.com → ảnh đại diện góc trên phải → **Account Settings** → mục **API Keys**.
2. Bấm **Create API Key**, đặt tên `tsumind-may-agent-20261203` (tên có ngày để biết khi nào xoay) → **Create** → bấm biểu tượng sao chép.
   KHÔNG dán key vào chat Claude, không lưu ra tệp khác.
3. Mở terminal WSL RIÊNG (không dùng `!` trong Claude Code - output đi vào hội thoại) và chạy:
   `bash ~/projects/tsumind-infra/scripts/nhap-render-token.sh` → dán key khi được hỏi (nhập ẩn). Script kiểm key với API Render rồi mới
   ghi `~/.config/tsumind/render.env` (600, thư mục 700).
4. Báo agent "đã nhập Render". **Agent làm**: `python3 ~/.claude/hooks/noleak-inspect.py ~/.config/tsumind/render.env` (thấy
   `RENDER_API_KEY`, quyền 600) → ghi sổ hạn: `python3 ~/.claude/hooks/so-han.py them "~/.config/tsumind/render.env" RENDER_API_KEY render
   "chung (tang 1 render)" "API key tai khoan" <ngày-tạo> <ngày-tạo + 90 ngày> "Render khong dat han - xoay 90 ngay" tsumind-may-agent-YYYYMMDD
   "Render > Account Settings > API Keys"` → `so-han.py ics` cập nhật lịch → tìm và sửa nơi còn trỏ `~/.config/tsudev/render.env` (nếu có).
5. Chủ dự án quay lại **API Keys** → xoá key CŨ (key không có ngày trong tên / tạo trước 03/12) → `rm ~/.config/tsudev/render.env`.
   **Agent làm**: xoá dòng sổ hạn cũ, ghi STATE.

## 2. Neon - xoay mật khẩu role (lịch 90 ngày)

1. **Agent làm trước**: hỏi chủ dự án chuỗi `NEON_DATABASE_URL` thuộc project Neon nào / dự án TsuMIND nào còn dùng (theo ADR-0008 sản phẩm
   không có máy chủ dữ liệu người dùng - có thể là DB cũ). Không ai dùng ⇒ sang bước 5 (xoá), không xoay.
2. Chủ dự án mở https://console.neon.tech → chọn project → **Branches** → nhánh `production` (Default; project `tsudev` KHÔNG có nhánh `main`) → tab **Roles & Databases**.
3. Ở dòng role trong chuỗi kết nối (phần trước dấu `:` sau `postgresql://`) bấm **⋯ → Reset password** → **Reset**. Neon hiện mật khẩu
   mới MỘT lần; bấm **Connection details** (Dashboard) để lấy chuỗi kết nối mới, chọn **Pooled connection** nếu dự án dùng pool.
4. Ghi chuỗi mới: terminal WSL riêng, `nano ~/.config/tsumind/neon-<du-an>.env`, một dòng `NEON_DATABASE_URL=<dán chuỗi>`, lưu, rồi
   `chmod 600 ~/.config/tsumind/neon-<du-an>.env`. Nơi chạy production (GitHub Environment secret / Worker secret) cập nhật cùng lúc:
   chủ dự án dán vào GitHub → repo → Settings → Environments → production → secret; hoặc báo agent chạy `npx wrangler secret put
   NEON_DATABASE_URL` (agent truyền qua biến từ tệp, không in). Mật khẩu cũ mất hiệu lực NGAY khi reset ⇒ làm bước 3-4 liền nhau.
   **Agent làm**: `noleak-inspect` kiểm tệp; kiểm kết nối chỉ đọc (vd. `psql "$NEON_DATABASE_URL" -c 'select 1'` sau `set -a; . <tệp>; set +a`,
   không in chuỗi); ghi sổ hạn hạn = ngày reset + 90, `so-han.py ics`; `rm ~/.config/tsudev/neon.env` khi chủ dự án đồng ý.
5. Không còn dùng: Neon → **Roles** → **Delete role** (hoặc xoá project nếu bỏ hẳn - KHÔNG đảo ngược, chủ dự án tự quyết) →
   `rm ~/.config/tsudev/neon.env`; agent xoá dòng sổ hạn.

## 3. Resend - thu hồi key thừa (chuyển trước, thu hồi sau)

1. **Agent làm trước**: sửa nơi dùng `~/.config/tsudev/resend.env` sang `~/.config/tsumind/resend.env` - hiện chỉ có
   `app-la-ban/docs/store/antivirus.md` dòng 25 (gửi phiếu `logs/handover/` cho phiên app-la-ban, không tự sửa repo khác); kiểm khoá mới
   gửi được: gửi một email thử tới hộp thư của chủ dự án bằng `~/.config/tsumind/resend.env` (chủ dự án xác nhận đã nhận).
2. Chủ dự án mở https://resend.com/api-keys → nhìn cột **Name** / **Created** / **Last used**: khoá thừa là khoá cũ hơn, thường tạo trước
   01/12/2026 (khoá mới ở `~/.config/tsumind/resend.env` tạo 01/12). Không chắc ⇒ hỏi agent so độ dài/tiền tố bằng `noleak-inspect`
   (chỉ độ dài, KHÔNG giá trị) - nếu vẫn không phân biệt được: tạo khoá mới "sending access" + domain `tsumind.com`, nhập vào
   `~/.config/tsumind/resend.env`, rồi xoá CẢ HAI khoá cũ.
3. Bấm **⋯ → Delete** ở khoá thừa → xác nhận. Đợi 1 phút, chủ dự án báo agent.
4. **Agent làm**: gửi lại email thử bằng khoá còn lại (phải thành công); `rm ~/.config/tsudev/resend.env` khi chủ dự án đồng ý; xoá dòng sổ
   hạn `THUA`; ghi STATE + phiếu XK3 (tsuswico `20261126-XK3_xac-nhan-thu-hoi-resend-cu.md` có liên quan - đối chiếu).

## 4. Tiêu chí xong

- `python3 ~/.claude/hooks/so-han.py kiem` không còn dòng "KHONG HAN" cho Render/Neon, không còn dòng `THUA`.
- `~/.config/tsudev/` không còn `render.env`, `neon.env`, `resend.env`.
- Mỗi bước có một dòng STATE (ngày, token nào, làm gì - không giá trị).

## 7. Kết quả (phiên nhận điền)

- **Đã làm**:
  - Render: chủ dự án tạo key `tsumind-may-agent-20261203` (Full-Access - Render chưa có key giới hạn), nhập bằng
    `tsumind-infra/scripts/nhap-render-token.sh` → `~/.config/tsumind/render.env` (600); xoá key cũ trên Render; agent xoá
    `~/.config/tsudev/render.env`, sổ hạn mới hạn 2027-03-03 (xoay 90 ngày). Không mã nào đọc tệp cũ.
  - Neon: chuỗi cũ = CSDL production website chính (project `tsudev`, nhánh `production`, role DUY NHẤT `neondb_owner`, backend Render
    `tsudev-backend` dùng chung). Chủ dự án chọn làm ngay: reset mật khẩu → cập nhật `DATABASE_URL` Render + deploy live 18:40 → backend kết
    nối lại 18:40:05; mật khẩu cũ bị từ chối. Tệp mới `~/.config/tsumind/neon-tsumind.env` qua script nhập ẩn `~/.local/bin/nhap-neon-url.sh`
    (lần 1 ghi không nháy ⇒ `&channel_binding=require` làm biến rỗng khi `. tệp`; sửa script ghi nháy đơn + nạp thử, nhập lại). Sổ hạn 2027-03-03.
  - Resend: team chỉ còn `tsumind-sending` + `wedding-sumy`; khoá cũ (`tsudev/resend.env`) API trả `validation_error` = đã thu hồi từ trước.
    Khoá mới gửi thư thử tới hộp thư chủ dự án (HTTP 200, id `01a23bba-2700-7b11-9aa1-929363490a94`). Xoá tệp cũ + dòng sổ. XK3 tsuswico đã ĐÓNG 01/12 - khớp.
  - Tiêu chí 4: `so-han.py kiem` mã 0 "khong co token nao can nhac"; `~/.config/tsudev/` hết `render.env`/`neon.env`/`resend.env`.
  - Phiếu đi: app-la-ban `20261203-HD7R` (ghi chú đường dẫn Resend trong `docs/store/antivirus.md`); website chính `20261203-HD7W`
    (bảng token AGENTS.md + Neon Personal API key `20261105-api-key-neon` của Worker `canh-site-cron` chưa có hạn - KHÔNG xoá, cần xoay/ghi sổ).
- **Ngày**: 03/12/2026
