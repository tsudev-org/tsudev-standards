# PHIẾU BÀN GIAO - ADR đề xuất: phạm vi token nền tảng theo (tài khoản × nhóm quyền), deploy production qua CI

- **Mã phiếu**: 20261201-TK1
- **Từ**: phiên `tsugamelabs/tsudev-game-kit` (phiên 82) - **Đến**: phiên `tsudev-standards` (+ phiên điều phối cho CLAUDE.md toàn máy)
- **Thời điểm**: 01/12/2026
- **Trạng thái**: ĐÓNG phần bộ quy ước - ADR-0003 ĐÃ CHẤP NHẬN 02/12/2026 (PR #134), v10.11.0; CLAUDE.md đã áp; phiếu con đã phát.
  Còn theo dõi ở STATE: repo con chuyển token + chủ dự án thu hồi token cũ
- **Nhánh git**: chưa tạo (phiên standards tạo `docs/adr-0003-pham-vi-token`)

Chủ dự án đã chốt HƯỚNG ngày 01/12/2026 (hội thoại phiên game-kit): "đi theo đề xuất; dùng phương án chuyên nghiệp, hiện đại,
tối ưu và đảm bảo tuyệt đối an toàn bảo mật, bảo vệ dữ liệu mọi dự án". Phiên standards viết ADR chính thức từ bản nháp mục 4,
rồi xin chủ dự án đổi trạng thái ĐỀ XUẤT → ĐÃ CHẤP NHẬN (thay đổi chạm mục 12.2 "Phạm vi" ⇒ cần ADR theo mục 12.4).

## 1. Việc đã làm xong

- Phân tích nguyên nhân sự cố qulythuchi 30/11/2026: do **phiên OAuth chung** (`wrangler login`) đứng ở tài khoản khác,
  KHÔNG do dùng chung token. Ba biện pháp chặn đúng lỗi đó: không dựa login chung, ghim `account_id`/`project_ref`
  trong repo, script deploy `--kiem` chỉ đọc trước khi ghi. Giữ nguyên cả ba.
- Phát hiện: tách token theo DỰ ÁN không cô lập được gì trên các nền tảng chỉ cấp quyền theo tài khoản (Cloudflare Pages/
  Workers/D1, Vercel, Render...), nhưng nhân số token phải xoay (dự án × nền tảng). Gánh xoay lớn ⇒ xu hướng đặt hạn dài/bỏ
  xoay ⇒ yếu đi thật.
- game-kit: ghi chú 👤 trong `logs/STATE.md` đã sửa theo hướng này (chưa tạo token riêng game-kit).

## 2. Việc dang dở + bước tiếp theo CỤ THỂ

- [ ] Viết `docs/adr/0003-pham-vi-token-theo-tai-khoan-nhom-quyen.md` từ mục 4 (mẫu `docs/templates/ADR.md`), trạng thái ĐỀ XUẤT.
- [ ] **Đo lại trên nền tảng** các ô đánh dấu "(đo lại)" ở bảng mục 4.2 trước khi chấp nhận (tài liệu chính thức/API, không đoán).
- [ ] Sửa `docs/SECURITY_BASELINE.md` mục 12.2 hàng "Phạm vi" + thêm mục 12.6 "Phân tầng thông tin xác thực" (nội dung mục 4.3);
      sửa hàng "Vị trí" `~/.config/tsudev/` → `~/.config/tsumind/` (TM-L).
- [ ] Phiên điều phối: thay khối "🔑 Token triển khai theo DỰ ÁN" trong `~/.claude/CLAUDE.md` bằng bản tóm tắt ADR-0003 (mục 4.5).
- [ ] Kiểm kê token hiện có (chỉ tên tệp + `noleak-inspect`, không đọc giá trị): `~/.config/tsumind/{cloudflare,qulythuchi-cloudflare,
      tsu2015-cloudflare,tsutramon-cloudflare,resend,ubnd-render,...}.env` và `~/.config/tsudev/*.env` ⇒ bảng: tài khoản, nhóm quyền,
      hạn, dự án dùng ⇒ lộ trình gộp (mục 4.4). KHÔNG thu hồi token nào trước khi chỗ dùng đã chuyển + kiểm chứng.
- [ ] Bump phiên bản bộ quy ước (minor), CHANGELOG, phát phiếu ngắn cho repo có script deploy (qulythuchi `scripts/deploy.sh` là mẫu).

## 3. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| `docs/SECURITY_BASELINE.md` mục 12.2, 12.6 (mới) | Nội dung quyết định | Không (phiên standards khoá khi sửa) |
| `docs/adr/0003-*.md` (mới) | ADR | Không |
| `~/.claude/CLAUDE.md` khối "🔑 Token triển khai theo DỰ ÁN" | Quy tắc toàn máy | Phiên điều phối sửa |

## 4. Bản nháp ADR-0003

### 4.1. Bối cảnh

- Quy tắc 30/11/2026 (CLAUDE.md toàn máy): mỗi dự án một tệp `~/.config/tsumind/<repo>-<nền tảng>.env`. Đã có 4 tệp
  Cloudflare riêng + 1 chung; hệ có ~40 repo, 6+ nền tảng ⇒ tiềm năng hàng trăm token hạn 30-90 ngày.
- Mục tiêu chủ dự án: an toàn tối đa + bảo vệ dữ liệu + vận hành tối ưu, giải pháp chuyên nghiệp hiện đại.
- Ràng buộc 0 đồng (`FREE_TIER_STACK.md`); dữ liệu production có dữ liệu cá nhân (qulythuchi, ubnd, wedding...) - mức cao nhất mục 2.
- Máy phát triển có nhiều phiên agent chạy song song (đọc được `~/.config/tsumind/`): đây là bề mặt tấn công chính.

### 4.2. Phạm vi cô lập thực tế theo nền tảng (đo lại trước khi chấp nhận)

| Nền tảng | Nhỏ nhất có thể giới hạn | Tách theo dự án có ích? |
| --- | --- | --- |
| Cloudflare Pages / Workers / D1 | Cả account (nhóm quyền "Account") | **Không** |
| Cloudflare DNS / WAF / cache | Từng zone | Có, nếu dự án sở hữu riêng zone |
| Cloudflare R2 (S3 token) | Từng bucket | **Có** |
| Cloudflare chung | Lọc IP nguồn + TTL token; token sở hữu bởi account (không gắn người) | Áp mọi token |
| GitHub | Fine-grained PAT theo repo; GitHub App token 1 giờ; Actions OIDC | **Có** |
| Resend | Khoá "sending access" giới hạn một domain | **Có** theo domain |
| Vercel, Render | Team/account (đo lại) | Không |
| Supabase | Access token theo tài khoản; khoá dự án `service_role` riêng từng dự án (đo lại) | Khoá dự án: có |
| Neon | Khoá org/cá nhân; khoá theo project (đo lại) | Có nếu nền tảng hỗ trợ |

### 4.3. Phương án

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| A. Mỗi dự án một token (hiện hành) | Cô lập ở nền tảng có hỗ trợ | Cô lập giả ở nền tảng không hỗ trợ; số token bùng nổ ⇒ xoay không nổi |
| B. Một token cho cả hệ | Đơn giản | Lộ một token = mất mọi thứ; trái tối thiểu quyền - **loại** |
| **C. Phân tầng (chọn)** | Cô lập thật ở chỗ làm được, ít token, production không cần token dài hạn trên máy agent | Cần dựng deploy qua CI cho từng repo (làm dần) |

**Quyết định - phương án C, 4 tầng:**

1. **Tầng 0 - Production deploy qua CI (đích chuẩn).** Deploy production chạy trong GitHub Actions khi merge `main`,
   `environment: production` (protection rules + nhánh được phép), secret ở Environment secret của repo (hoặc org secret
   giới hạn repo chọn lọc), action ghim SHA, dùng OIDC/thông tin xác thực ngắn hạn ở nền tảng nào hỗ trợ. Token production
   KHÔNG nằm trên máy agent về lâu dài.
2. **Tầng 1 - Token máy agent theo (tài khoản × nhóm quyền).** Một tệp cho mỗi cặp: `~/.config/tsumind/<nen-tang>-<tai-khoan>-<nhom-quyen>.env`
   (vd. `cloudflare-tsumind-pages.env`, `cloudflare-tsumind-dns.env`). Nhóm quyền ghi/xoá hạ tầng nhạy (DNS, WAF, Access,
   ruleset) chỉ phiên điều phối dùng. Bắt buộc: hạn <= 90 ngày (nhóm ghi production <= 30 ngày), lọc IP khi nền tảng cho
   phép và IP ổn định, token sở hữu bởi account thay vì người dùng khi có.
3. **Tầng 2 - Token theo dự án CHỈ khi cô lập được thật**: nền tảng giới hạn theo tài nguyên (R2 bucket, zone, repo GitHub,
   domain Resend, khoá dự án Supabase/Neon), HOẶC dự án ở tài khoản khác/của khách (ubnd, wedding...), HOẶC chứa dữ liệu
   cá nhân production.
4. **Tầng 3 - Chỉ đọc/kiểm tra**: token chỉ đọc riêng cho `--kiem`, giám sát; được dùng rộng, hạn dài hơn (<= 90 ngày).

**Giữ nguyên bắt buộc** (biện pháp đã chặn sự cố 30/11): không `wrangler login`/`vercel login` dùng chung; ghim
`account_id`/`project_ref` trong repo; script deploy `--kiem` chỉ đọc trước khi ghi; `GH_TOKEN=$(gh auth token --user <tk>)` theo lệnh.
Mọi quy định Zero Secret Exposure (12.1-12.3) không đổi.

### 4.4. Hệ quả + lộ trình

- Tích cực: số token giảm từ (dự án × nền tảng) về (tài khoản × nhóm quyền) + số ít token tầng 2; xoay đúng hạn khả thi;
  token production rời máy agent (giảm bề mặt tấn công lớn nhất).
- Tiêu cực: token tầng 1 phạm vi account - lộ ảnh hưởng mọi dự án trên account đó ⇒ bù bằng hạn ngắn, lọc IP, tách nhóm
  quyền, tầng 0 dần thay thế. Cần công sức dựng workflow deploy CI.
- Lộ trình: (1) kiểm kê; (2) tạo token tầng 1 mới, chuyển chỗ dùng, kiểm chứng; (3) token dự án cũ trùng phạm vi để hết hạn
  tự nhiên hoặc thu hồi sau kiểm chứng (không gián đoạn); (4) repo có dữ liệu cá nhân production lên tầng 0 trước.
- Công cụ: script deploy đọc theo thứ tự `<repo>-<nền tảng>.env` (tầng 2 nếu có) → `<nen-tang>-<tai-khoan>-<nhom-quyen>.env`;
  báo lỗi nếu `account_id` của token khác giá trị ghim trong repo.

### 4.5. Tóm tắt thay khối CLAUDE.md toàn máy (phiên điều phối)

> 🔑 Token theo (tài khoản × nhóm quyền) - ADR-0003 bộ quy ước. Production deploy qua CI (Environment secret, OIDC khi có).
> Máy agent: `~/.config/tsumind/<nen-tang>-<tai-khoan>-<nhom-quyen>.env`, hạn <= 90 ngày (ghi production <= 30), lọc IP khi được.
> Token riêng dự án chỉ khi nền tảng cô lập được theo tài nguyên, dự án ở tài khoản khác/khách, hoặc dữ liệu cá nhân production.
> Giữ: không login chung, ghim `account_id`, script `--kiem` trước khi ghi.

### 4.6. Đường lùi

Dấu hiệu sai: token tầng 1 bị dùng nhầm sang dự án ngoài ý định (log kiểm toán Cloudflare/GitHub), hoặc sự cố lộ ảnh hưởng
nhiều dự án. Quay lại phương án A cho đúng nền tảng/nhóm đó trong 1 ngày (tạo token dự án, đổi thứ tự đọc trong script).

## 5. Cảnh báo và quyết định quan trọng

- Không agent nào tự tạo/xoay token nền tảng: chủ dự án tạo theo ADR (quyền cấp token là quyền cao nhất).
- Không đọc giá trị token khi kiểm kê - chỉ `python3 ~/.claude/hooks/noleak-inspect.py <tệp>`.
- Không gộp vào token tầng 1 các token của dự án khách/tài khoản khác.

## 6. Trạng thái cổng kiểm

Chỉ tài liệu; chưa sửa tệp nào ngoài phiếu này.

## 8. ĐỀ XUẤT CHỐT các điểm mở (phiên game-kit, 01/12/2026) - trạng thái ĐỀ XUẤT

Chủ dự án giao phiên game-kit chọn phương án chuyên nghiệp, an toàn nhất. Các điểm dưới là lựa chọn ĐỀ XUẤT để đưa vào ADR-0003;
ADR chỉ thành ĐÃ CHẤP NHẬN khi **chủ dự án tự duyệt/merge PR ADR-0003 trên GitHub** (mục 12.5: tác giả và người duyệt tách nhau).
Khối "🔑 Token" trong `~/.claude/CLAUDE.md` chỉ đổi sau bước đó.

1. Token sở hữu bởi account (Cloudflare Account API tokens) bắt buộc nơi nền tảng hỗ trợ; token người dùng chỉ khi không có.
2. Hạn: nhóm ghi production <= 30 ngày; chỉ đọc <= 90 ngày; token tạm thu hồi ngay khi xong; không token vô hạn.
3. Token CI TÁCH khỏi token máy agent (cùng nhóm quyền, khác token): Environment secret `production` của TỪNG repo (chỉ nhánh
   `main`; repo có dữ liệu cá nhân production thêm required reviewer là chủ dự án); action ghim SHA; không org secret dùng chung cho token ghi.
4. Tầng 0 triển khai trước ở repo có dữ liệu cá nhân production (qulythuchi, repo sync/Pro), rồi web tĩnh/Pages.
5. Tầng 2 giữ cho dự án khách/tài khoản khác (`ubnd*`, `wedding-sumy`...) và tài nguyên cô lập được (R2 bucket, zone, repo GitHub,
   domain Resend, khoá dự án Supabase/Neon).
6. Khoá ký phát hành (updater, keystore, code signing, GPG kho gói) ngoài ADR này: không gộp, không xoay.
7. Giữ nguyên: Zero Secret Exposure 12.1-12.3, ghim `account_id`, `--kiem` chỉ đọc trước khi ghi, không login chung.
8. Ô "(đo lại)" ở bảng 4.2 là sự thật phải đo: chưa đo ⇒ coi như không cô lập được theo dự án (tầng 1) nhưng vẫn tách nhóm quyền.

## 9. Kết quả phiên `tsudev-standards` (01/12/2026)

Theo chỉ dẫn đã sửa của phiên điều phối (12.5: ADR chỉ chấp nhận khi chủ dự án tự merge):

- [x] `docs/adr/0003-pham-vi-token-theo-tai-khoan-nhom-quyen.md` - mục 4 + 8 điểm chốt (mục 8 phiếu điều phối), trạng thái **ĐỀ XUẤT**.
- [x] `SECURITY_BASELINE.md` 12.2 (Vị trí `~/.config/tsumind/`, Phạm vi), 12.6 mới, checklist 10.1; `templates/AGENTS.downstream.md`
      dòng token nền tảng. **PR #134 - để mở cho chủ dự án duyệt/merge** (agent không merge, không tag, không phát hành).
- [ ] 👤 Chủ dự án duyệt/merge PR #134 ⇒ phiên standards: đổi Trạng thái ADR + tiêu đề 12.6 thành ĐÃ CHẤP NHẬN, bump minor
      (10.x.0) + CHANGELOG + tag theo quy trình phát hành.
- [x] Kiểm kê token: `logs/TK1_TOKEN_INVENTORY.md` (chỉ `noleak-inspect` + tên tệp).
- [x] Đoạn thay khối CLAUDE.md: `logs/handover/20261201-TK1-CLAUDEMD_doan-thay-the.md` (áp SAU khi ADR chấp nhận).
- [x] Bản nháp phiếu con 14 repo: `logs/handover/20261201-TK1-PHIEU-CON_ban-nhap.md` (phát SAU khi ADR chấp nhận).
- [ ] Ô "(đo lại)" ADR mục 2 (Vercel, Render, Supabase, Neon) chưa đo - tới khi đo coi như tầng 1.
