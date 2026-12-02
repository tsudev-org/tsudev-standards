# PHIẾU BÀN GIAO - TK1: đoạn thay khối "🔑 Token triển khai theo DỰ ÁN" trong `~/.claude/CLAUDE.md`

- **Mã phiếu**: 20261201-TK1-CLAUDEMD
- **Từ**: phiên `tsudev-standards` (TK1) - **Đến**: phiên điều phối (`projects-*`)
- **Thời điểm**: 01/12/2026
- **Trạng thái**: ĐÓNG - ĐÃ ÁP 02/12/2026 sau khi chủ dự án merge PR #134 (ngày = 02/12/2026, bộ quy ước v10.11.0; thêm một gạch
  đầu dòng sổ hạn HT1 theo 12.6 điểm 4). Bản trước khi áp: scratchpad phiên điều phối `CLAUDE.md.truoc-adr3`
- **Nhánh git**: không (tệp điều phối)

## 1. Cách áp

1. Kiểm `docs/adr/0003-*.md` trên `main` có dòng Trạng thái ĐÃ CHẤP NHẬN (hoặc PR #134 đã merge).
2. Trong `~/.claude/CLAUDE.md`, thay NGUYÊN khối từ dòng `## 🔑 Token triển khai theo DỰ ÁN - không dựa vào phiên đăng nhập chung (từ 30/11/2026)`
   tới hết gạch đầu dòng cuối của khối (trước `## 🧠 Mô hình + chu trình Phase`) bằng đoạn mục 2.
3. Sửa bản gốc ở `tsumind-standards/scripts/agent-hooks/` nếu có bản sao khối này (hiện không có - đo 01/12/2026 bằng
   `grep -rl "Token triển khai theo DỰ ÁN" scripts/`).

## 2. Đoạn thay thế (dán nguyên văn)

```markdown
## 🔑 Token nền tảng theo (tài khoản × nhóm quyền) - ADR-0003 bộ quy ước (từ <ngày chấp nhận>)

Thay quy tắc 30/11/2026 "mỗi dự án một token": trên nền tảng chỉ cấp quyền theo cả tài khoản (Cloudflare Pages/Workers/D1,
Vercel, Render) token riêng dự án không cô lập được gì mà nhân số token phải xoay. Chuẩn: tsumind-standards
`docs/adr/0003-*.md` + `SECURITY_BASELINE.md` mục 12.6. Áp MỌI dự án trong `~/projects`.

- **Tầng 0 - production deploy qua CI** (đích chuẩn): GitHub Actions khi merge `main`, `environment: production` chỉ nhánh `main`,
  Environment secret của TỪNG repo (không org secret dùng chung cho token ghi), action ghim SHA, OIDC khi có; repo có dữ liệu cá
  nhân production thêm required reviewer là chủ dự án. Token CI khác token máy agent.
- **Tầng 1 - máy agent**: `~/.config/tsumind/<nen-tang>-<tai-khoan>-<nhom-quyen>.env` (vd. `cloudflare-tsumind-pages.env`),
  token sở hữu bởi account (Cloudflare Account API token) khi có; hạn ghi production <= 30 ngày, còn lại <= 90; lọc IP khi được.
  Nhóm ghi/xoá hạ tầng nhạy (DNS, WAF, Access, ruleset) chỉ phiên điều phối dùng.
- **Tầng 2 - token riêng dự án** `<repo>-<nền tảng>.env` CHỈ khi: nền tảng cô lập được theo tài nguyên (R2 bucket, zone, repo
  GitHub, domain Resend, khoá dự án Supabase/Neon), dự án ở tài khoản khác/khách (`ubnd*`, `wedding-sumy`... - không gộp vào token
  TsuMIND), hoặc dữ liệu cá nhân production chưa lên tầng 0. Ghi lý do trong `AGENTS.md` repo.
- **Tầng 3 - chỉ đọc** cho `--kiem`/giám sát, hạn <= 90 ngày.
- Giữ nguyên: KHÔNG `wrangler login`/`vercel login`/`supabase login` dùng chung, không đổi tài khoản đăng nhập chung; ghim
  `account_id`/`project_ref` trong repo; script deploy đọc tầng 2 (nếu có lý do) → tầng 1 và chạy `--kiem` chỉ đọc trước khi ghi;
  GitHub `GH_TOKEN=$(gh auth token --user <tk>) <lệnh>`, không `gh auth switch`.
- Agent KHÔNG tự tạo/xoay token nền tảng (chủ dự án tạo theo ADR-0003). Gộp token cũ: chuyển chỗ dùng + kiểm chứng TRƯỚC, thu hồi
  SAU. Khoá ký phát hành (updater, keystore, code signing) ngoài phạm vi. Thiếu quyền ⇒ ghi việc 👤 vào STATE kèm đúng tầng +
  nhóm quyền cần, làm việc khác tiếp.
```

## 3. Cảnh báo

- Trước khi ADR-0003 chấp nhận, khối 30/11/2026 vẫn hiệu lực - không áp sớm.
- Không chép giá trị token/ID tài khoản vào CLAUDE.md.
