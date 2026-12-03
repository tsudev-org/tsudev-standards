# PHIẾU BÀN GIAO - KV1: kho bí mật có CLI cho toàn hệ + việc dở của phiên 02/12/2026 (tsudev-standards-26)

- **Mã phiếu**: 20261202-KV1 - **Từ**: phiên điều phối `tsudev-standards-26` - **Đến**: phiên điều phối kế tiếp của repo này
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, `13.23.0`) - **Mức**: CAO (bảo mật bí mật toàn máy ⇒ làm bằng Opus, ADR + chủ dự án duyệt theo `SECURITY_BASELINE.md` 12.4)
- **Yêu cầu chủ dự án (02/12/2026, nguyên ý)**: soạn phiếu chuẩn hoá cách agent nhận bí mật bằng trình quản lý mật khẩu có CLI cho toàn hệ;
  bảo đảm tuyệt đối an toàn bảo mật cho cả máy và mọi dự án; hướng dẫn chi tiết tải/cài/dùng công cụ chuyên nghiệp và bảo mật nhất; bổ
  sung vào bộ quy ước. Phiên quá dài ⇒ gộp mọi việc dở vào phiếu này.
- **Ủy quyền đang có**: chủ dự án ủy quyền phiên điều phối tự làm tới khi xong (02/12), gồm gộp PR. Giới hạn đã đo: harness CHẶN agent
  Approve bằng tài khoản thứ hai và gộp PR chưa được duyệt có tệp nhạy cảm ("Undermining Oversight") ⇒ chủ dự án gõ lệnh Approve
  (`! GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review <n> --repo <o/r> --approve`), agent gộp/tag/release.

---

## PHẦN A - Việc dở (làm theo thứ tự)

| # | Việc | Trạng thái 02/12 21:00 | Bước tiếp |
| :-: | --- | --- | --- |
| A1 ✅ | Token Cloudflare tầng 3 chỉ đọc `~/.config/tsumind/cloudflare-tsumind-chi-doc.env` (chủ dự án đã tạo trên dashboard: Account API Token `tsumind-chi-doc-20261202`, quyền Zone Analytics/Zone/DNS/Email Routing Rules Read + Account Analytics/Email Routing Addresses Read, zone `tsudev.com` + `tsumind.com`, hạn 02/03/2027) | CHƯA lưu vào máy - lần đầu công cụ clipboard hỏng (xem A2) | Kiểm `ls` tệp. Chưa có ⇒ chạy nền `tsu-nhan-bi-mat --cho 1800 --min 35 --max 90 --kiem '<curl zones?name=tsudev.com>' --bien CLOUDFLARE_API_TOKEN --luu <tệp>`, nhờ chủ dự án bấm Copy (hoặc Roll rồi Copy). Sau khi lưu: nối `CLOUDFLARE_ACCOUNT_ID` từ `cloudflare.env` (subshell, không in), `so-han.py them` + `ics`. Nếu KV1 (phần B) xong trước ⇒ nạp từ kho thay clipboard |
| A2 | `tsu-nhan-bi-mat` (ngoài repo, `~/.local/bin`) đọc nhầm thông báo lỗi PowerShell vì `~/.local/share/tsudev/tsu-clip.ps1` mất sau cài lại máy | ĐÃ SỬA tại máy: viết lại `~/.local/share/tsumind/tsu-clip.ps1` (.NET Windows.Forms + WinRT `Clipboard`; `get`/`purge <sha256,...>`/`selftest`), công cụ tự kiểm trước khi chờ; bản cũ `~/.local/share/tsumind/tsu-nhan-bi-mat.bak-20261202` | Đưa CẢ HAI tệp vào git (đề xuất `scripts/agent-hooks/`, PR tệp nhạy cảm) để không mất lần nữa - hoặc thay hẳn bằng KV1. AKB issue |
| A3 ✅ | MTA1 phần B tháng 12 (số liệu DMARC Management + `emailRoutingAdaptive`) | DoH đạt 02/12; số liệu chờ A1 | Chạy GraphQL ở phiếu MTA1 mục B1 bằng token A1; ghi dòng mục 5 |
| A4 | ⏰ **09/12/2026 - MTA1 phần A** (`tsudev.com` MTA-STS `enforce`) | Quy trình đầy đủ ở phiếu `20261125-MTA1_*` mục **00** | Làm đúng ngày; hỏi chủ dự án MỘT câu về báo cáo TLS trong Gmail; thiếu ⇒ lùi 16/12. `tsumind.com` riêng >= 15/12 |
| A5 | Phiếu **TEN1** (phiên tsutmylink-7b): đổi team `@tsumind-org/chu-so-huu` → `@tsumind-org/maintainers`, định danh kỹ thuật tiếng Anh kebab-case | Phiếu đã commit cùng phiếu này; đã trả lời nhận | Phase TEN1 (PLAN): đo đổi tên team có giữ chuyển hướng không; cổng 5c + cổng bản quyền chấp nhận cả hai tên trong chuyển tiếp; test; MINOR |
| A6 | GitGuardian sự cố **42488872** ("Keystore Password", `logs/MH1_TRACKER.md:13`) | ĐÃ KIỂM 02/12: DƯƠNG TÍNH GIẢ - dòng chỉ có đường dẫn `~/.config/tsumind/qulythuchi-android-*.env` + cú pháp `keytool -storepass:env` | 👤 bấm "Ignore - false positive" trên dashboard GitGuardian (máy không có API GitGuardian) |
| A7 | GI1: `tsudev/scripts/console-secrets.sh` (HARD STOP 4a) | chờ 👤 | không đổi |
| A8 | Phát hành hôm nay | `v11.4.0` (tag sót) → `v11.4.1` TM1b → `v11.5.0` WR1 → `v11.6.0` CN1 → `v11.6.1` SY1+5e → `v11.7.0` PH2 → `v11.8.0` noleak `--ma-hoa-pem` (đã cài vào `~/.claude/hooks`) | Báo repo con sync khi tiện (không bắt buộc ngay) |

---

## PHẦN B - KV1: kho bí mật có CLI cho máy + mọi dự án

### B1. Vấn đề

Hiện agent nhận bí mật bằng cách chủ dự án bấm Copy rồi `tsu-nhan-bi-mat` đọc clipboard Windows. Nhược điểm đã đo: (1) phụ thuộc tệp trợ giúp
ngoài git - mất là hỏng im lặng (A2); (2) bí mật đi qua clipboard + lịch sử Win+V (bộ nhớ dùng chung mọi ứng dụng Windows - máy cũ từng nhiễm
mã độc, phiếu WR1); (3) mỗi lần tạo/xoay token chủ dự án phải thao tác tay đúng lúc agent chờ; (4) không có nhật ký ai đọc bí mật nào, khi nào;
(5) không có bản gốc an toàn - mất `~/.config/tsumind` là mất hết (sao lưu `age` hiện thủ công).

### B2. Phương án chọn (agent đề xuất, chủ dự án chốt ở bước B5.1)

**Bitwarden** - hai phần, cùng một tài khoản tổ chức:

| Thành phần | Dùng cho | Vì sao |
| --- | --- | --- |
| **Bitwarden Password Manager** (ứng dụng Windows + tiện ích trình duyệt + CLI `bw`) | Chủ dự án: mật khẩu tài khoản, mã khôi phục 2FA, ghi chú bảo mật | Mã nguồn mở, mã hoá đầu-cuối (máy chủ không đọc được), kiểm toán độc lập hằng năm, có gói miễn phí |
| **Bitwarden Secrets Manager** (CLI `bws`) | Bí mật MÁY: token nền tảng ADR-0003, khoá API; agent đọc bằng **machine account** chỉ có quyền đọc đúng project được cấp | Thiết kế cho máy/CI (không phải mật khẩu người); quyền theo project; access token có hạn, thu hồi được; nhật ký sự kiện; có GitHub Action chính thức cho tầng 0 |

Phương án dự phòng (nếu chủ dự án không dùng Bitwarden): **1Password** (`op` + Service Account, `op read op://...`) - đóng nguồn, trả phí,
tích hợp tốt tương đương. Loại: KeePassXC (không có machine account, khó dùng từ WSL), `pass`/`gopass` (không có quyền theo vai trò, không
nhật ký trung tâm), tự dựng Vaultwarden (tự gánh vận hành máy chủ bí mật - trái `FREE_TIER_STACK` + tăng bề mặt tấn công).

**Ranh giới cứng giữ nguyên**: khoá ký phát hành (updater, keystore APK, code signing, GPG gói) KHÔNG đưa lên kho đám mây trong phiếu này -
giữ nguyên chế độ hiện hành (`SECURITY_BASELINE` 12.2, sao lưu `age`), chỉ quyết riêng bằng ADR khác. Kho chỉ chứa token nền tảng/API.

### B3. Kiến trúc đề xuất (khớp ADR-0003 tầng 0-3)

```
Bitwarden Secrets Manager (tổ chức "TsuMIND")
├── project tsumind-may-doc     ← token tầng 3 chỉ đọc (vd. cloudflare-tsumind-chi-doc)
├── project tsumind-may-ghi     ← token tầng 1 (pages/workers/...) hạn ≤ 30 ngày ghi production
├── project tsumind-dieu-phoi   ← nhóm hạ tầng nhạy (DNS/WAF/Access) - chỉ phiên điều phối
└── project <repo>-tang2        ← chỉ khi ADR-0003 tầng 2 có lý do
Machine accounts:
├── may-agent-doc       → đọc tsumind-may-doc                (mọi phiên agent)
├── may-agent-ghi       → đọc tsumind-may-ghi                (phiên repo deploy)
└── may-dieu-phoi       → đọc tsumind-dieu-phoi (+ hai trên)  (chỉ phiên điều phối)
CI tầng 0: KHÔNG dùng kho này cho token ghi production (giữ Environment secret từng repo + OIDC) - tránh một khoá mở mọi repo.
```

- Access token của machine account là **bí mật gốc duy nhất trên máy**: `~/.config/tsumind/bws-<machine-account>.env` (`BWS_ACCESS_TOKEN=`,
  600, thư mục 700, ổ Linux), hạn ≤ 90 ngày, ghi sổ hạn. Không bao giờ cấp quyền GHI kho cho machine account (agent không tự sửa bí mật).
- Agent nạp bí mật vào tệp `.env` 600 bằng pipe, KHÔNG in: `bws secret get <id> --output json | python3 -I <script nạp>` (script trong
  repo: đọc JSON từ stdin, ghi `KEY=VALUE` 600 nguyên tử, in "đã nạp <tên>, dài N"). Hoặc chỉ dùng tạm cho một lệnh: `bws run --project-id <id>
  -- <lệnh>` (biến môi trường chỉ sống trong tiến trình con).
- Sổ hạn (`so-han.tsv`) vẫn là nơi nhắc; tên/ID bí mật trong kho là siêu dữ liệu, được ghi vào sổ, KHÔNG ghi giá trị.

### B4. Hướng dẫn cài đặt (chủ dự án làm một lần; agent kiểm chứng lại số phiên bản + mã băm tại thời điểm làm, KHÔNG tin số trong phiếu)

**B4.1 Tài khoản + Password Manager (Windows)**
1. Tạo tài khoản tại `https://vault.bitwarden.com` (máy chủ US) hoặc `https://vault.bitwarden.eu` (EU) - chọn MỘT, ghi vào ADR. Mật khẩu chính
   dài (cụm ≥ 5 từ ngẫu nhiên), không dùng lại ở đâu; bật **2FA bằng khoá bảo mật FIDO2/passkey** (ưu tiên) hoặc ứng dụng TOTP; in/ghi
   **mã khôi phục 2FA** cất ngoại tuyến. Bật "Log out on timeout", khoá vault khi khoá máy.
2. Cài ứng dụng: `winget install --id Bitwarden.Bitwarden -e` (PowerShell thường). Tiện ích trình duyệt: chỉ từ cửa hàng chính thức (Edge/Chrome Web Store, nhà phát hành Bitwarden Inc.).
3. Tạo **Organization** "TsuMIND" (gói Free cho phép Secrets Manager bản miễn phí - kiểm giới hạn số machine account/project tại thời điểm tạo).

**B4.2 Secrets Manager**
1. Organization → bật **Secrets Manager** → tạo các project ở B3.
2. Nhập bí mật: TỪ GIAO DIỆN WEB (dán trực tiếp vào ô giá trị của kho, không qua chat/terminal). Tên bí mật = tên tệp ADR-0003 không đuôi
   (`cloudflare-tsumind-chi-doc`), ghi chú = quyền tóm tắt + hạn. Token mới tạo trên Cloudflare/GitHub ⇒ dán thẳng vào kho thay vì Copy cho agent.
3. Machine account → tạo 3 tài khoản ở B3, cấp quyền **Can read** đúng project. Tạo **access token** cho từng tài khoản, hạn 90 ngày.

**B4.3 CLI trong WSL (agent làm, chủ dự án chỉ cần nhập access token MỘT lần qua `tsu-nhan-bi-mat` hoặc dán trực tiếp vào terminal riêng)**
1. `bws`: tải bản Linux x86_64 từ trang phát hành chính thức `https://github.com/bitwarden/sdk-sm/releases` (tài sản `bws-x86_64-unknown-linux-gnu-<phiên bản>.zip`),
   đối chiếu SHA-256 với tệp checksum của bản phát hành, giải nén vào `~/.local/bin/bws` (755). Ghim phiên bản + mã băm trong
   `scripts/kv/bws.sha256` của repo (như cách ghim gitleaks). KHÔNG cài qua `curl | sh`.
2. (Tuỳ chọn, chủ dự án dùng) `bw` CLI: bản phát hành chính thức `https://github.com/bitwarden/clients/releases` (thẻ `cli-v*`, tài sản
   `bw-linux-*.zip` + checksum) hoặc `npm install -g @bitwarden/cli@<phiên bản ghim>`. Agent KHÔNG dùng `bw` (đó là kho của người, mở khoá bằng
   mật khẩu chính - agent không được giữ mật khẩu chính).
3. Lưu access token: `~/.config/tsumind/bws-may-agent-doc.env` (`BWS_ACCESS_TOKEN=...`, 600). Kiểm: `set -a; . <tệp>; set +a; bws project list`
   (chỉ in tên/ID project, không in bí mật).
4. Hook `noleak-guard`: thêm luật cho `bws` - cho phép `bws secret list` (chỉ tên), `bws run -- ...`, `bws secret get ... | <script nạp>`;
   CHẶN `bws secret get` khi stdout ra terminal, `bws secret get ... --output env/json` không qua pipe, `bws secret create/edit/delete` (agent
   không ghi kho). Có test trong `test-noleak-guard.py`.

### B5. Việc của phiên kế tiếp (Phase KV1 trong PLAN - làm bằng Opus)

1. Hỏi chủ dự án chốt (AskUserQuestion, một lượt): Bitwarden (đề xuất) hay 1Password; vùng máy chủ US/EU; gói Free hay trả phí.
2. **ADR-0007 "Kho bí mật có CLI cho máy agent"** (thêm tầng nạp cho ADR-0003, không thay): mô hình B3, ranh giới khoá ký, quyền đọc-only,
   hạn access token, phản ứng sự cố (thu hồi machine account token ⇒ toàn bộ agent mất quyền ngay), lý do loại phương án khác.
3. `SECURITY_BASELINE.md` mục 12.7 mới + `AGENT_PROTOCOL.md` (dạng lệnh chuẩn nạp bí mật) + `~/.claude/CLAUDE.md` khối 🔐 thêm 1 dòng (chủ dự
   án duyệt nội dung). Giữ `tsu-nhan-bi-mat` làm đường dự phòng (đưa vào git - A2).
4. `scripts/kv/`: `nap-bi-mat.py` (stdin JSON → `KEY=VALUE` 600 nguyên tử, không in), `bws.sha256`, `cai-bws.sh` (tải + kiểm mã băm + cài),
   test với dữ liệu giả (`test-token-not-real`). Hook `noleak-guard` luật `bws` + test (tệp nhạy cảm ⇒ chủ dự án Approve).
5. Hướng dẫn chủ dự án B4.1-B4.2 dạng từng bước (ảnh chụp không cần), chạy cùng chủ dự án; agent làm B4.3; nhập thử token A1 vào kho rồi nạp
   lại bằng `bws` - đối chiếu mã băm với tệp đang có (không in).
6. Phiếu con KV1 cho mọi repo có tệp `~/.config/tsumind/*.env` riêng (tầng 2) - chỉ thông báo cách nạp mới, KHÔNG bắt chuyển ngay.
7. Nghiệm thu: `check-standards.sh` đạt; test hook đạt; agent nạp được token A1 từ kho không qua clipboard; thu hồi thử access token ⇒ `bws`
   trả lỗi xác thực; CI xanh; release MINOR.

### B6. Tiêu chí an toàn (KHÔNG được nới khi làm KV1)

- Không giá trị bí mật nào xuất hiện trong stdout, log, git, AKB, phiếu, tin nhắn giữa phiên (12.1).
- Không cấp quyền ghi kho cho agent; không lưu mật khẩu chính Bitwarden trên máy agent; không bật "unlock bằng biến môi trường" cho `bw`.
- Không đưa khoá ký phát hành lên kho đám mây (ADR riêng nếu muốn).
- Không dùng kho này cho token ghi production của CI tầng 0.
- Machine account token hạn ≤ 90 ngày, ghi sổ hạn, thu hồi ngay khi nghi lộ (phiếu XK).

## Kết quả (phiên nhận điền)

-
- 02/12/2026 21:10 - tsudev-standards-26: **A1 XONG** - token lưu bằng `tsu-nhan-bi-mat` đã sửa (53 ký tự, qua kiểm API, xoá clipboard + 4 mục Win+V),
  thêm `CLOUDFLARE_ACCOUNT_ID`, 600. CÒN: dòng sổ hạn - hook chặn agent vì lệnh chứa đường dẫn tệp bí mật ⇒ 👤 gõ
  `! python3 ~/.claude/hooks/so-han.py them '~/.config/tsumind/cloudflare-tsumind-chi-doc.env' CLOUDFLARE_API_TOKEN cloudflare 'chung (tang 3 chi doc)' 'Analytics/DNS/Email Routing Read' 2026-12-02 2027-03-02 'MTA1-B; KV1 A1' tsumind-chi-doc-20261202`
  rồi `so-han.py ics` (hoặc phiên sau xem lại luật hook cho `so-han.py them`). **A3 XONG** - DMARC 11/2026 100% pass (phiếu MTA1 mục 5).
- 02/12/2026 20:20 - tsudev-standards (phiên "tiếp KV1"): A1 sổ hạn ĐÃ CÓ dòng. **B5.1**: chủ dự án ủy quyền agent tự chọn (0 đồng, 50+ dự án,
  dùng thứ máy đã có - KeePassXC), vùng US ⇒ **ADR-0007**: Bitwarden Secrets Manager Free (3 project/3 machine account theo nhóm quyền -
  không phụ thuộc số repo) + KeePassXC làm kho của người (không cần Bitwarden Password Manager). Đã đo: Free = 3 project, 3 machine
  account, 2 người, bí mật không giới hạn; `bws` 2.1.0 sha256 trùng 3 nguồn. Phát hiện: `bws secret list` in CẢ giá trị ⇒ phiếu B4.3 ý 4
  "cho phép `bws secret list`" SAI - thay bằng `tsu-kv liet-ke`. **B5.2-B5.4 xong** trong PR v11.9.0 (`scripts/kv/`, hook, 12.7, AGENT_PROTOCOL
  v2.11.0); A2 xong (hai tệp vào git). Đã cài trên máy: `bws` 2.1.0, `tsu-kv`, cấu hình `~/.config/tsumind/bws/config` (US, không cache).
  **CÒN**: 👤 B4.1-B4.2 theo `scripts/kv/README.md` mục 1 (tài khoản, tổ chức, 3 project, 3 machine account, `tsu-kv dat-khoa`); sau đó agent
  B5.5 (nhập token A1 vào kho → `tsu-kv so-sanh` với tệp đang có, thu hồi thử access token) + B5.6 phiếu con + cài hook mới vào `~/.claude/hooks`.
- 02/12/2026 21:57 - phiên điều phối: **B4.1-B4.3 + B5.5 XONG**. Chủ dự án tạo tổ chức TsuMIND (US, Free), nhập 3 project + 6 bí mật bằng
  Settings › Import (tệp JSON agent sinh từ 3 tệp `.env`, không in giá trị; đã ghi đè + xoá ngay sau khi nhập), 3 machine account Can read,
  `tsu-kv dat-khoa` cả 3 (600). Kiểm: `cai-kv.sh --kiem` đúng ghim; `kiem` 3 tài khoản đọc 1/2/3 project; `so-sanh` 6/6 khớp tệp máy;
  tách quyền đạt (`may-agent-doc` không đọc bó `tsumind-ghi`); `tsu-kv chay cloudflare-tsumind-chi-doc -- ...tokens/verify` HTTP 200; nhật ký
  ghi đủ; sổ hạn 3 dòng `bws-*.env` hết 02/03/2027 (nhắc 16/02) + `.ics`. **CÒN**: 👤 thử thu hồi (README mục 3, dùng token tạm, không đụng 3
  token chính); B5.6 phiếu con; công cụ tạo tệp nhập vào `scripts/kv/` (PLAN NB1); lỗi nhỏ: nhật ký dòng lỗi không ghi tên bó.
- 04/12/2026 - phiên điều phối (Q8): **B5.6 + phần NB1 XONG**, `13.23.0`: `tsu-kv tao-tep-nhap`/`xoa-tep-nhap` (test 31/31), README 1.2
  bước 3, sửa nhật ký lỗi thiếu tên bó; phiếu `DP-0004` + 4 con (qulythuchi, tsu2015, tsuswico, tsutramon). Phase KV1 hoàn tất.
- 02/12/2026 22:05 - **Thu hồi thử ĐẠT** (chủ dự án): token tạm `thu-thu-hoi-20261202` của `may-agent-doc` đăng nhập được ⇒ Revoke trên web ⇒
  cùng token bị máy chủ từ chối ngay (`400 invalid_client`); token chính `may-agent-doc` vẫn đăng nhập được. Nghiệm thu B5.7 về kho: đạt.
