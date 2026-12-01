# PHIẾU BÀN GIAO 20261201-TMD1 - Hoàn thiện tên miền `tsumind.com` + gắn `*.tsumind.com` cho mọi dự án

- **Từ:** phiên `tsuswico` (01/12/2026, theo yêu cầu trực tiếp của chủ dự án)
- **Tới:** phiên `tsudev-standards` (phiên điều phối, làm cả repo `tsumind-infra`)
- **Trạng thái:** MỞ
- **Liên quan:** `docs/PLAN.md` Phase TM4 (mục còn mở), TM6, TM10; `docs/TSUMIND_MIGRATION.md` mục 3.1, 4 (A3-A9), 5 (P1, P5, P9);
  phiếu `20261129-TM4`, `20261125-MTA1`; repo `tsudev` phiếu `20261130-TM56`; mọi repo phiếu `20261130-TM7` mục B9.

## 0. Vì sao có phiếu này

Chủ dự án yêu cầu (01/12/2026): **làm xong tên miền `tsumind.com`**, và **mỗi dự án gắn xong `<nhãn>.tsumind.com`** của mình.
Hiện tại mục B9 của mọi phiếu TM7 đang kẹt ở điều kiện "bật khi `curl -sI https://<host>.tsumind.com` = 200", nhưng **chưa
phiếu nào giao cho ai việc gắn tên miền mới vào Worker/Pages của từng sản phẩm**. TM56 chỉ phủ các Worker của repo
`tsudev`. Phiếu này lấp chỗ trống đó: giao cho phiên điều phối phần zone + điều phối, và đặt phiếu `20261201-TMD1_gan-subdomain-tsumind-com.md`
vào **từng repo** (danh sách ở mục 4) cho agent repo đó tự gắn tên miền của mình.

## 1. Hiện trạng đo được lúc 01/12/2026 (chỉ đọc, không in bí mật)

| Hạng mục | Kết quả |
| --- | --- |
| NS `tsumind.com` (DoH 1.1.1.1) | `ned.ns.cloudflare.com`, `ziggy.ns.cloudflare.com` - zone active |
| MX `tsumind.com` | `route1/2/3.mx.cloudflare.net` - Email Routing đã chạy |
| A/AAAA `tsumind.com`, `swico.tsumind.com`, `id.tsumind.com` | **không có** - chưa có bản ghi web nào, mọi `curl https://*.tsumind.com` lỗi phân giải |
| DS `tsumind.com` ở vùng `.com` | **chưa có** - DNSSEC đã ký phía Cloudflare nhưng chuỗi tin cậy chưa nối (mục TM4 còn mở) |
| Tài khoản Cloudflare | Mọi Worker sản phẩm (kể cả `qulythuchi`, ghim `account_id` riêng trong wrangler) ở **cùng tài khoản** với zone `tsumind.com` (đã so khớp không in giá trị) ⇒ gắn custom domain trực tiếp được |
| Token `~/.config/tsumind/cloudflare.env` | Đọc được `workers/domains`; **không đọc được Pages** (`/pages/projects` trả `10000 Authentication error`) ⇒ thiếu quyền Pages |
| `tsumind-infra/dns/tsudev.com.zone` | tệp chứa phản hồi lỗi `10000 Authentication error`, KHÔNG phải bản xuất DNS - cần xuất lại |

Workers custom domain đang chạy trên `tsudev.com` (API `workers/domains`, 17 host):

| Host cũ | Worker | Repo |
| --- | --- | --- |
| `tsudev.com`, `www.tsudev.com` | `tsudev` | `tsudev` |
| `id.tsudev.com` | `tsudev-id` | `tsudev` |
| `console.tsudev.com` | `tsudev-console` | `tsudev` |
| `mta-sts.tsudev.com` | `tsudev-mta-sts` | bộ quy ước (`templates/email/mta-sts-worker`) - phiên điều phối |
| `cwico.tsudev.com` | `tsucwico-website` | `tsucwico` |
| `swico.tsudev.com` | `tsuswico` | `tsuswico` |
| `contact.tsudev.com` | `tsucontact` | `tsucontact` |
| `disk.tsudev.com` | `tsudisk` | `tsudisk` |
| `files.tsudev.com` | `tsufiles` | `tsufiles` |
| `lotus.tsudev.com` | `lotus-share` | `lotus-share` |
| `sound.tsudev.com`, `sounddb.tsudev.com` | `sound-db` | `sound-db` |
| `qulythuchi.tsudev.com` | `qulythuchi` | `qulythuchi` |
| `compass-api.tsudev.com`, `compass-api-stg.tsudev.com` | `la-ban-api`, `la-ban-api-staging` | `app-la-ban` |
| `phong-nuicam3d.tsudev.com` | `ban-do-3d-phong` | `tsugamelabs/tsudev-nuicam3d` |

Host khác đang sống trên `tsudev.com` (DoH có bản ghi + HTTP đo được), phần lớn là **Pages** hoặc route Worker - phải kiểm kê lại khi có quyền Pages:

| Host cũ | HTTP | Nghi là | Repo |
| --- | --- | --- | --- |
| `tramon.tsudev.com` | 200 | Pages (`website/`) | `tsutramon` |
| `compass.tsudev.com` | 200 | Pages | `app-la-ban` |
| `compass-admin.tsudev.com` | 302 | Pages sau Access | `app-la-ban` |
| `compass-status.tsudev.com` | 200 | ? | `app-la-ban` |
| `compass-cdn.tsudev.com` | 404 ở `/` | R2 custom domain | `app-la-ban` |
| `pkg.tsudev.com` | 200 | Worker `pkg-tsudev` gắn **route** `pkg.tsudev.com/*` (không phải custom domain) | `linux-packages` |
| `nuicam3d.tsudev.com` | 200 | Pages `tsudev-nuicam3d` | `tsugamelabs/tsudev-nuicam3d` |
| `studio-nuicam3d.tsudev.com` | 302 | Pages sau Access | `tsugamelabs/tsudev-nuicam3d` |
| `xin-chao-nui-cam.tsudev.com` | 200 | Pages | `tsugamelabs/tsudev-xin-chao-nui-cam` |
| `luyen-go-phim.tsudev.com` | 200 | Pages `tsudev-luyen-go-phim` | `tsugamelabs/tsudev-luyen-go-phim` |
| `chu-chim-vo-canh.tsudev.com` | 200 | Pages | `tsugamelabs/tsudev-chu-chim-vo-canh` |
| `lat-manh-ghep.tsudev.com` | 200 | Pages | `tsugamelabs/tsudev-lat-manh-ghep` |
| `noi-hinh-giong-nhau.tsudev.com` | 200 | Pages | `tsugamelabs/tsudev-noi-hinh-giong-nhau` |

## 2. Việc của phiên điều phối (repo `tsudev-standards` + `tsumind-infra`)

### 2a. Hoàn tất zone `tsumind.com` (TM4 còn mở - Phần A)

- [ ] **DS lên vùng cha**: chạy `tsumind-infra/scripts/verify-public.sh`. Nếu sau 48 giờ vẫn chưa có DS: kiểm *Registrar → tsumind.com →
      DNSSEC* qua API/dashboard; không tự tắt/bật lại DNSSEC khi chưa rõ nguyên nhân (tắt sai lúc DS đã lên = zone không phân giải). P1-T11.
- [ ] **Xuất lại DNS** cả hai zone vào `tsumind-infra/dns/` (tệp `tsudev.com.zone` hiện là phản hồi lỗi xác thực) - thiếu quyền thì 👤.
- [ ] **Quyền token còn thiếu** (👤 chủ dự án thêm vào token `~/.config/tsumind/cloudflare.env`, KHÔNG tạo token toàn quyền):
      `Account: Cloudflare Pages: Read` (kiểm kê) + `Edit` nếu phiên điều phối gắn hộ domain Pages; `Zone: DNS: Read` cho `tsudev.com`
      (xuất zone). Ghi đúng quyền cần vào `logs/STATE.md` mục 👤.
- [ ] **Trang gốc `tsumind.com` + `www`**: thuộc Worker `tsudev` (repo `tsudev`, TM6/TM56). Nhắn phiên `tsudev` trước; chỉ dựng **trang
      giữ chỗ** (mục cuối TM4) nếu TM6 chưa sẵn sàng, và gỡ trang giữ chỗ trước khi `tsudev` gắn custom domain (một hostname chỉ
      gắn được một Worker). Ghi quyết định vào `CHANGELOG-INFRA.md`.
- [ ] **MTA-STS + TLS-RPT cho `tsumind.com`**: `mta-sts.tsumind.com` từ `templates/email/mta-sts-worker` (song song `tsudev-mta-sts`),
      bản ghi `_mta-sts`, `_smtp._tls`; nối với phiếu `20261125-MTA1`.
- [ ] **`v=spf1 -all`** cho mọi subdomain web không gửi thư (P1-T14), thêm DẦN theo từng host đã gắn (mục 3) - qua IaC `iac/zone-tsumind`.
- [ ] `security.txt` (P1-T27), rate limit `id.tsumind.com` (P1-T23), Web Analytics (P1-T36) - khi `tsudev` gắn xong trang + `id.`.
- [ ] **Cloudflare Access** (P1-T25): thêm hostname `*.tsumind.com` tương ứng vào ĐÚNG ứng dụng Access đang bảo vệ host cũ
      **trước** khi repo gắn tên miền: `console.`, `compass-admin.`, `compass-api-stg.`, `studio-nuicam3d.`, mọi `*-staging`/`*-dev`.
      Đây là điều kiện chặn của các repo đó (mục 3, cột "Chờ").
- [ ] **IaC chịu được bản ghi do Worker/Pages tự tạo**: custom domain Worker sinh bản ghi `read_only` trong zone; đảm bảo
      `apply-zone.sh` không coi là lệch/không xoá (ADR-0001 "không xoá" - kiểm lại thực tế, thêm test API giả nếu cần).
- [ ] Workflow lệch định kỳ + sao lưu DNS tuần (mục TM4 còn mở) - cần secret token chỉ-đọc ở repo `tsumind-infra`.
- [ ] HSTS theo lộ trình P1-T18: **chỉ bắt đầu** sau khi mọi host ở mục 3 chạy HTTPS ổn định ≥ 14 ngày; `preload` là G4 (chủ dự án duyệt).

### 2b. Điều phối gắn `*.tsumind.com` cho từng dự án (A8, P5)

- [ ] Phiếu `20261201-TMD1_gan-subdomain-tsumind-com.md` **đã đặt sẵn** ở `logs/handover/` của 27 repo (mục 4, chưa commit -
      phiên repo đó commit). Đã nhắn các phiên đang mở lúc phát phiếu. Phiên điều phối: thêm cột `TMD1` vào `logs/TM7_TRACKER.md`
      (hoặc bảng riêng), đo định kỳ bằng `curl -sI https://<host>.tsumind.com` (P1-T40: mã, chứng chỉ khớp, 4 header bảo mật).
- [ ] Repo nào không có phiên/không tự làm được (thiếu token dự án): phiên điều phối **không sửa mã hộ** (D-12); chỉ được gắn hộ
      domain Pages/Worker bằng token điều phối khi chủ dự án đồng ý, ghi vào `CHANGELOG-INFRA.md` và mục Kết quả của phiếu repo đó.
- [ ] Khi repo báo xong (host mới 200 + B9 bật + danh sách đường KHÔNG được chuyển hướng): đưa host vào
      `tsumind-infra/iac/zone-tsudev/zone.json` `redirect_ready_hosts`, bổ sung `exempt_path_prefixes` theo danh sách repo gửi
      (updater, API đồng bộ, kho gói mà bản đã cài còn gọi), chạy kế hoạch → áp. Đây là TM10 - 301 `tsudev.com` giữ path + query.
      **Không bao giờ** gỡ custom domain `*.tsudev.com` khỏi Worker/Pages trước TM11.

## 3. Bảng đích (cùng nhãn subdomain, D-15) - phiếu từng repo lấy từ đây

| Host mới | Loại | Repo | Chờ trước khi gắn |
| --- | --- | --- | --- |
| `tsumind.com`, `www.tsumind.com` | Worker `tsudev` | `tsudev` | - (TM56) |
| `id.tsumind.com` | Worker `tsudev-id` | `tsudev` | rate limit + Turnstile hostname (TM5) |
| `console.tsumind.com` | Worker `tsudev-console` | `tsudev` | Access (2a) |
| `mta-sts.tsumind.com` | Worker mta-sts | điều phối | - |
| `cwico.tsumind.com` | Worker `tsucwico-website` | `tsucwico` | - |
| `swico.tsumind.com` | Worker `tsuswico` | `tsuswico` | - |
| `contact.tsumind.com` | Worker `tsucontact` | `tsucontact` | - |
| `disk.tsumind.com` | Worker `tsudisk` | `tsudisk` | - |
| `files.tsumind.com` | Worker `tsufiles` | `tsufiles` | - |
| `lotus.tsumind.com` | Worker `lotus-share` | `lotus-share` | - |
| `sound.tsumind.com`, `sounddb.tsumind.com` | Worker `sound-db` | `sound-db` | - |
| `qulythuchi.tsumind.com` | Worker `qulythuchi` | `qulythuchi` | - |
| `tramon.tsumind.com` | Pages | `tsutramon` | - |
| `compass`, `compass-api`, `compass-status`, `compass-cdn` `.tsumind.com` | Pages / Worker `la-ban-api` / ? / R2 | `app-la-ban` | - |
| `compass-admin`, `compass-api-stg` `.tsumind.com` | Pages / Worker `la-ban-api-staging` | `app-la-ban` | Access (2a) |
| `pkg.tsumind.com` | Worker `pkg-tsudev` | `linux-packages` | - |
| `nuicam3d`, `phong-nuicam3d` `.tsumind.com` | Pages / Worker `ban-do-3d-phong` | `tsugamelabs/tsudev-nuicam3d` | - |
| `studio-nuicam3d.tsumind.com` | Pages | `tsugamelabs/tsudev-nuicam3d` | Access (2a) |
| `2015.tsumind.com` (+ `2015-staging` sau Access) | đo lại (repo đã dùng tên mới, chưa có bản ghi) | `tsu2015` | `2015-staging`: Access (2a) |
| `xin-chao-nui-cam`, `luyen-go-phim`, `chu-chim-vo-canh`, `lat-manh-ghep`, `noi-hinh-giong-nhau` `.tsumind.com` | Pages | 5 repo game tương ứng | - |

Repo **không có** subdomain riêng (phiếu chỉ giao việc đổi liên kết khi host đích bật): `tsulink`, `tsudev-ui-flutter`, `tsuscan`,
`tsuguard`, `scoop-bucket`, `homebrew-tap`, `tsudev-org-dotgithub`, `tsugamelabs/tsudev-game-kit`.

## 4. Phiếu đã đặt (`logs/handover/20261201-TMD1_gan-subdomain-tsumind-com.md`)

`tsudev`, `tsucwico`, `tsuswico`, `tsucontact`, `tsutramon`, `tsudisk`, `tsufiles`, `tsuscan`, `tsuguard`, `lotus-share`, `sound-db`,
`qulythuchi`, `app-la-ban`, `linux-packages`, `scoop-bucket`, `homebrew-tap`, `tsulink`, `tsudev-ui-flutter`, `tsudev-org-dotgithub`,
`tsugamelabs/tsudev-game-kit`, `tsugamelabs/tsudev-nuicam3d`, `tsugamelabs/tsudev-xin-chao-nui-cam`, `tsugamelabs/tsudev-luyen-go-phim`,
`tsugamelabs/tsudev-chu-chim-vo-canh`, `tsugamelabs/tsudev-lat-manh-ghep`, `tsugamelabs/tsudev-noi-hinh-giong-nhau`, `tsu2015` (bổ sung 01/12), `tsumind-infra` (trỏ về phiếu này).

Không phát: dự án riêng/khách hàng (`ubnd*`, `quansu-xanuicam`, `mieubathuong`, `b4djl1h-cmdb`, `wedding-sumy` - chủ dự án 30/11/2026: không đổi), `tsusync` (đã ngừng), worktree (`*-g3a`, `*-pro3`, `app-la-ban-a9`... - dùng phiếu của repo gốc).

## 5. Ranh giới (không được vượt)

- Không tạo/đổi tên repo, org; mọi tên `tsudev*` cũ vẫn bất khả xâm phạm (`~/.claude/CLAUDE.md`).
- Không gỡ custom domain/route `*.tsudev.com`, không 301 host nào khi repo đó chưa báo xong + chưa có danh sách đường miễn trừ.
- Không in/ghi giá trị token; chỉ `set -a; . ~/.config/tsumind/cloudflare.env; set +a`. Không `wrangler login`/`logout`.
- Không tạo token Cloudflare mới hay nới quyền token: thiếu quyền ⇒ 👤 kèm đúng quyền cần.
- Không bật HSTS `includeSubDomains`/`preload` sớm (G4).

## 6. Tiêu chí nghiệm thu

- [ ] Danh mục cuối Phần A (`TSUMIND_MIGRATION.md` mục 4) đạt, trừ HSTS preload; DS có ở `.com`, DNSViz không lỗi.
- [ ] Mọi host ở mục 3: `curl -sI https://<host>.tsumind.com` trả mã giống host cũ, chứng chỉ khớp, header bảo mật có mặt; bảng đo ghi vào tracker.
- [ ] `tsumind-infra`: `apply-zone.sh` kế hoạch 0 thay đổi sau khi các repo gắn xong; bản xuất DNS hai zone là dữ liệu thật.
- [ ] Mọi phiếu TMD1 ở 27 repo có mục Kết quả đã điền hoặc lý do chờ rõ ràng.
- [ ] Chi phí 0 đồng.

## 6b. Chế độ tự động hoàn chỉnh (chủ dự án yêu cầu 01/12/2026)

Khi token có đủ quyền ở Phụ lục A, phiên điều phối **được** tự gắn custom domain `*.tsumind.com` cho Worker/Pages/R2 của mọi repo ở
mục 3 bằng API (`PUT /accounts/<id>/workers/domains`, `POST /accounts/<id>/pages/projects/<p>/domains`, R2 custom domain), song song
tên cũ, rồi kiểm P1-T40 và ghi vào `CHANGELOG-INFRA.md` + mục Kết quả của phiếu repo đó. Ràng buộc:

- **Không sửa mã repo con hộ** (D-12). Ngay sau khi gắn: nhắn phiên repo đó (hoặc để ghi chú trong phiếu repo) thêm dòng
  `{ "pattern": "<host>.tsumind.com", "custom_domain": true }` vào wrangler **trước lần deploy kế** - tránh trường hợp deploy từ cấu hình
  cũ làm lệch/gỡ domain vừa gắn (kiểm lại hành vi `wrangler deploy` với custom domain không có trong cấu hình trước khi làm loạt).
- Host sau Access: thêm hostname vào ứng dụng Access TRƯỚC, kiểm `curl` khi chưa đăng nhập bị chặn, rồi mới gắn.
- Gắn từng host một, kiểm xong mới sang host kế; lỗi ⇒ dừng host đó, không gỡ gì của tên cũ.
- B9 (đổi URL trong mã/website) vẫn là việc của phiên repo.

## Phụ lục A - Token Cloudflare cho phiên điều phối (đo 01/12/2026)

Token `~/.config/tsumind/cloudflare.env` (tên `tsumind-infra`): `active`, hết hạn **30/12/2026**. Dò chỉ-đọc:

| Hạng mục | Kết quả | Cần cho |
| --- | --- | --- |
| Workers scripts, Workers custom domains, Workers routes (2 zone) | đạt | gắn domain Worker |
| Access apps, Turnstile, Web Analytics | đọc đạt (quyền ghi chưa kiểm) | 2a Access, P1-T24, P1-T36 |
| DNS + DNSSEC `tsumind.com`, Single Redirect `tsudev.com` | đạt | 2a, TM10 |
| **Cloudflare Pages** | **trượt 10000** | kiểm kê + gắn domain 9 host Pages |
| **R2** | **trượt 10000** | `compass-cdn.tsumind.com` |
| **DNS + DNSSEC `tsudev.com`** | **trượt 10000** | xuất zone, bản ghi Proxied cho 301 (A9) |

Cách cấp (chủ dự án, ~5 phút) - **SỬA token đang có, không tạo token mới** (sửa quyền giữ nguyên giá trị token ⇒ không phải nhập lại tệp):
Cloudflare → My Profile → API Tokens → token `tsumind-infra` → **⋯ → Edit** → thêm các dòng dưới → Continue to summary → Update Token.
KHÔNG bấm **Roll** (Roll đổi giá trị, tệp cũ hỏng).

| Nhóm | Quyền thêm | Mức |
| --- | --- | --- |
| Account | Cloudflare Pages | Edit |
| Account | Workers R2 Storage | Edit |
| Account | Access: Apps and Policies | Edit |
| Account | Turnstile Sites (tên có thể là "Turnstile") | Edit |
| Account | Account Analytics | Read |
| Zone | DNS | Edit - kiểm **Zone Resources** có CẢ `tsumind.com` và `tsudev.com` |
| Zone | Cache Rules | Edit |
| Zone | Zone WAF (đã có) - rate limit dùng chung | Edit |

Giữ nguyên các quyền đã có (mục 0.7). Không chọn "All zones", không dùng Global API Key. Gia hạn: trước 30/12/2026 sửa TTL thêm 30 ngày
(Edit → TTL), không Roll.

Token thứ hai **chỉ-đọc** cho CI lệch định kỳ của `tsumind-infra` (tuỳ chọn, mục 2a): Create Token → Custom → tên `tsumind-infra-ci-readonly`,
Zone (2 zone): Zone, DNS, Zone Settings, SSL and Certificates, Firewall Services, Zone WAF, Transform Rules, Single Redirect, Config Rules,
Cache Rules = **Read**; Account: Account Settings, Workers Scripts, Cloudflare Pages, Notifications = **Read**; TTL 90 ngày. Nhập thẳng vào
GitHub Secrets ở cửa sổ WSL riêng: `GH_TOKEN=$(gh auth token --user tsudev-tsudev) gh secret set CLOUDFLARE_API_TOKEN -R tsumind-org/tsumind-infra`
(gh hỏi giá trị ẩn) - không lưu ra tệp, không dán vào chat.

Token riêng từng dự án (`~/.config/tsumind/<repo>-cloudflare.env`) chỉ cần cho repo **tự deploy** (đã có: `qulythuchi`, `tsu2015`); Cloudflare
không giới hạn token theo từng Worker, nên ở chế độ 6b không bắt buộc tạo thêm.

Sau khi sửa: phiên điều phối chạy lại phép dò chỉ-đọc ở trên (đạt hết ⇒ làm 2a + 6b), ghi kết quả vào `logs/STATE.md`.


### A.1. Đo lại SAU khi chủ dự án sửa token (01/12/2026)

Token `active`, hết hạn **01/03/2027**. Đạt hết: Pages, R2, Access, Turnstile, Web Analytics, DNS + export + DNSSEC + rulesets CẢ HAI zone.
⇒ Phụ lục A đã xong phía chủ dự án; mục 2a và 6b làm được ngay.

Bản đồ thật từ DNS zone `tsudev.com` (thay cột "Nghi là" ở mục 1):

| Host cũ | Tài nguyên thật | Host mới / xử lý |
| --- | --- | --- |
| `tramon.` | Pages `tsudev-trafficmonitor` | `tramon.tsumind.com` |
| `trafficmonitor.` | Pages `tsudev-trafficmonitor` (tên cũ của tramon) | KHÔNG tạo tên mới; chỉ 301 về `tramon.tsumind.com` ở TM10 |
| `compass.` / `compass-admin.` / `compass-status.` | Pages `la-ban-landing` / `la-ban-admin` / `la-ban-status` | cùng nhãn |
| `compass-cdn.` | R2 custom domain (nghi bucket `la-ban-cdn`) | `compass-cdn.tsumind.com` |
| `pkg.` | R2 custom domain + Worker route `pkg.tsudev.com/*` → `pkg-tsudev` | `pkg.tsumind.com`: R2 domain + route/custom domain Worker |
| `nuicam3d.` / `studio-nuicam3d.` | Pages `tsudev-nuicam3d` / `tsudev-nuicam3d-studio` | cùng nhãn |
| `ban-do-3d.` / `studio-ban-do-3d.` | Pages `tsudev-ban-do-3d` / `tsudev-ban-do-3d-studio` (tên cũ) | KHÔNG tạo tên mới; xác minh còn dùng không, 301 ở TM10 |
| `xin-chao-nui-cam.`, `luyen-go-phim.`, `chu-chim-vo-canh.`, `lat-manh-ghep.`, `noi-hinh-giong-nhau.` | Pages `tsudev-<nhãn>` | cùng nhãn |
| `auth.` | CNAME Render `tsudev-sso` | thuộc repo `tsudev` (TM5) - quyết giữ/đổi khi làm `id.` |
| `media.` | R2 custom domain (bucket chưa xác định - nghi `sumy-media`) | xác minh chủ; nếu là `wedding-sumy` ⇒ dự án khách, KHÔNG đổi |
| `b4djl1h.`, `sumy.` | Vercel - dự án riêng/khách | KHÔNG đổi (chủ dự án 30/11/2026); không đưa vào 301 hàng loạt |

Pages có 14 dự án (API phân trang 10/trang - nhớ lấy trang 2).

### A.2. Miễn trừ 301 đã nhận từ repo con

- `tsufiles`: `files.tsudev.com/phien-ban.json` - BẮT BUỘC (updater 2.4.1 `AllowAutoRedirect=false`). PR tsumind-org/tsufiles#156 thêm
  `files.tsumind.com`; nếu gắn hộ theo 6b thì #156 phải gộp trước lần deploy kế. Token dự án `tsufiles-cloudflare.env` chưa có (👤).

## 7. Kết quả xử lý (phiên điều phối điền)

- **01/12/2026 10:30 (phiên điều phối)** - Trạng thái: ĐANG LÀM (phần điều phối phần lớn xong; chờ DS + host Worker của repo).
  - 2a: dns/*.zone xuất lại (dữ liệu thật); DS: Cloudflare `pending`, Registrar chưa có DS - chờ đến 16:08 02/12 rồi mới điều tra (không bật/tắt lại).
    MTA-STS + TLS-RPT `tsumind.com`: Worker `tsumind-mta-sts` (repo tsumind-infra `workers/mta-sts`, testing, enforce sớm nhất 15/12), `_mta-sts`,
    `_smtp._tls`, `tls-rpt@`. `v=spf1 -all` cho host Worker (www, files, mta-sts); host CNAME không đặt TXT được. Access: thêm console/compass-admin/
    studio-nuicam3d `.tsumind.com`. `compass-api-stg`/`2015-staging` không có ứng dụng Access ở host cũ ⇒ không chặn. IaC: script không bao giờ xoá
    bản ghi thừa và chỉ quản TXT/CAA ⇒ bản ghi `read_only` của custom domain không gây lệch (kế hoạch 0 thay đổi sau khi gắn).
  - 6b: thí nghiệm `tmd1-probe` ⇒ wrangler có `routes` GỠ custom domain không khai ⇒ KHÔNG gắn hộ Worker qua API. Đã gắn hộ Pages/R2: tramon,
    compass, compass-status, compass-cdn, nuicam3d, compass-admin*, studio-nuicam3d* (*sau Access), CNAME 5 game; deploy hộ tsufiles.
    Phiên tsudev-6d gắn apex/www/console. Bảng đo: `logs/TM7_TRACKER.md` mục TMD1. Ghi chú đã thêm vào phiếu TMD1 của 18 repo.
  - Miễn 301: `exempt_host_paths` (mới) với `files.tsudev.com/phien-ban.json`.
  - CÒN: DS; host Worker cwico/swico/contact/disk/lotus/sound/qulythuchi/compass-api(-stg)/phong-nuicam3d/id; pkg (R2 + route, phối hợp linux-packages);
    2015 (tsu2015); workflow lệch định kỳ + sao lưu DNS tuần; rà updater tắt chuyển hướng (tsutramon, tsuswico, tsucwico, tsucontact); HSTS (sau 14 ngày).

## Ghi chú phiên điều phối (01/12/2026, nhận qua phiên tsuswico)

- **tsufiles (từ tsufiles-7b)**: PR `tsumind-org/tsufiles#156` thêm `files.tsumind.com` cạnh tên cũ, chưa deploy (thiếu token dự án 👤).
  **Miễn trừ 301 BẮT BUỘC**: `files.tsudev.com/phien-ban.json` - updater 2.4.1 đặt `AllowAutoRedirect=false`, 301 làm hỏng cập nhật ⇒
  đưa vào `exempt_path_prefixes` TRƯỚC khi thêm `files.tsudev.com` vào `redirect_ready_hosts`. Gắn hộ theo 6b ⇒ #156 phải merge trước
  lần deploy kế. Chi tiết: mục 5 phiếu TMD1 của repo tsufiles.
- Trước khi gắn hàng loạt (6b): kiểm `wrangler deploy` có gỡ custom domain không khai trong cấu hình không; DS `.com`: chạy lại
  `verify-public.sh` trước khi coi là việc [OWNER] (Registrar Cloudflare thường tự đẩy DS).
- Tổng quát: rà MỌI updater đã phát hành có tắt tự theo chuyển hướng (tsutramon, tsuswico, tsucwico, tsucontact) để bổ sung miễn trừ 301.
- **Resend `tsumind.com` (phiên tsuswico, 01/12/2026, chủ dự án ủy quyền rõ):** domain Resend `tsumind.com` (id `a6c4d16b-...`,
  `ap-northeast-1`) **verified**. Đã thêm 4 bản ghi DNS-only vào zone `tsumind.com` (comment "Resend tsumind.com (TMD1...)"):
  `TXT resend._domainkey`, `MX send` (10, `feedback-smtp.ap-northeast-1.amazonses.com`), `TXT send` (`v=spf1 include:amazonses.com ~all`),
  `CNAME rsend` → `send.forge.rmta.net`. Không đụng SPF apex/DMARC. ⇒ **Phiên điều phối: đưa 4 bản ghi này vào `tsumind-infra/iac/zone-tsumind`
  + xuất lại `dns/*.zone` + `CHANGELOG-INFRA.md`.**
  Khoá gửi thư mới `tsumind-sending` (`sending_access`, chỉ domain `tsumind.com`) ở `~/.config/tsumind/resend.env` (`RESEND_API_KEY`, 600):
  POST `/emails {}` = 422, GET `/domains` = 401. Khoá tạm full-access `tsumind-thiet-lap-tam` đã xoá qua API + `shred` tệp. Khoá cũ
  `Produc-Render-tsudev-2` (domain tsudev.com) và `wedding-sumy` giữ nguyên. Đổi `EMAIL_FROM`/khoá trên Render `tsudev-backend` sang `@tsumind.com`
  là việc TM10/TM56 của repo tsudev (chưa làm); xong thì thu hồi `Produc-Render-tsudev-2`.
  - **Phiên điều phối (01/12):** ĐÃ đưa vào IaC (tsumind-infra#12): 2 TXT khai trong `zone.json`; MX/CNAME ghi ở `dns_ngoai_script` (script chỉ quản TXT/CAA). Kế hoạch 0 thay đổi; `dns/*.zone` + inventory xuất lại; CHANGELOG-INFRA đã ghi.
