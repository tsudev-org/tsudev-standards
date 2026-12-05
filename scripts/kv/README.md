# Kho bí mật có CLI cho máy agent (ADR-0007)

Bitwarden Secrets Manager (gói Free, máy chủ US) giữ token nền tảng; agent chỉ dùng kho qua `tsu-kv`. Quyết định và lý do:
[`docs/adr/0007-kho-bi-mat-cli-may-agent.md`](../../docs/adr/0007-kho-bi-mat-cli-may-agent.md). Quy tắc: `SECURITY_BASELINE.md` 12.7.

| Tệp | Vai trò |
| --- | --- |
| `tsu-kv.py` | Cổng duy nhất của agent vào kho: `kiem`, `liet-ke`, `chay`, `nap`, `so-sanh` (không bao giờ in giá trị); `dat-khoa` cho chủ dự án; `tao-tep-nhap`/`xoa-tep-nhap` đưa tệp `.env` máy vào kho bằng Import data |
| `bws.sha256` | Ghim phiên bản + SHA-256 của `bws` (đối chiếu 3 nguồn khi đổi) |
| `cai-kv.sh` | Cài `bws` (tải bằng `gh release download`, kiểm mã băm ghim + checksum bản phát hành), `tsu-kv`, `tsu-nhan-bi-mat`, cấu hình `bws` (US, không cache phiên) |
| `tsu-nhan-bi-mat`, `tsu-clip.ps1` | Đường dự phòng qua clipboard Windows (nhận access token lần đầu); trước đây nằm ngoài git và từng mất sau cài lại máy. Từ `13.39.1`: đọc cả lịch sử Win+V (chụp màn hình sau khi Copy không làm mất token), `--tu-phut N` nhận mục đã Copy trước khi bật, báo lý do bỏ qua bằng siêu dữ liệu (độ dài, tiền tố), PowerShell chờ 45 giây + thử lại 3 lần (`TSU_PS_GIAY`) |
| `test-tsu-kv.py` | Kiểm thử bằng `bws` giả + dữ liệu giả |

## 1. Chủ dự án làm một lần (khoảng 15 phút)

**1.1 Tài khoản Bitwarden** (trình duyệt trên Windows)

1. Mở `https://vault.bitwarden.com/#/register` (máy chủ US - chỉ dùng địa chỉ này). Email: email làm việc của chủ dự án.
2. Mật khẩu chính: cụm >= 5 từ ngẫu nhiên, không dùng ở nơi khác. Lưu ngay vào **KeePassXC** (đã có trên máy) - không lưu ở đâu khác.
3. Settings → Security → Two-step login: bật **Passkey/FIDO2** (khoá bảo mật hoặc Windows Hello) hoặc ứng dụng TOTP. Lưu **mã khôi phục
   2FA** vào KeePassXC + một bản giấy cất riêng.
4. Settings → Preferences: Vault timeout 15 phút, hành động **Lock**.

**1.2 Tổ chức + Secrets Manager**

1. Thanh bên trái: **New organization** → tên `TsuMIND`, gói **Free**. Bật **Secrets Manager** cho tổ chức (Free: 2 người, 3 project,
   3 machine account - xác nhận lại con số trên màn hình; khác ⇒ báo agent cập nhật ADR-0007).
2. Chuyển sang sản phẩm **Secrets Manager** (biểu tượng ô lưới góc trên phải) → **Projects** → tạo 3 project:
   `tsumind-doc`, `tsumind-ghi`, `tsumind-dieu-phoi`.
3. **Secrets** → New secret, cho từng biến của mỗi tệp token (tên theo ADR-0007 mục 3.3):
   - Name: `<BO>__<BIEN>`, vd. `CLOUDFLARE_TSUMIND_CHI_DOC__CLOUDFLARE_API_TOKEN`
   - Value: dán token TRỰC TIẾP từ trang nền tảng (không qua chat/terminal)
   - Notes: quyền tóm tắt + `han=YYYY-MM-DD` (không chứa giá trị)
   - Project: đúng tầng (tầng 3 chỉ đọc ⇒ `tsumind-doc`; tầng 1/2 ⇒ `tsumind-ghi`; DNS/WAF/Access/ruleset ⇒ `tsumind-dieu-phoi`)

   **Cách nhanh khi token đã nằm trong tệp `.env` máy** (KV1, đã dùng lần đầu 02/12/2026 cho 6 bí mật): agent tạo tệp nhập, chủ dự án nhập
   bằng giao diện web, agent xoá ngay - giá trị không qua chat/terminal/clipboard:

   ```bash
   tsu-kv tao-tep-nhap --ra ~/.config/tsumind/bws/nhap-kho-$(date +%Y%m%d).json \
       cloudflare-tsumind-chi-doc=tsumind-doc cloudflare-tsumind-pages=tsumind-ghi   # <bo>=<project>; bó = ~/.config/tsumind/<bo>.env
   # chủ dự án: Secrets Manager › Settings › Import data › chọn tệp trên (\\wsl$\... từ Windows) › Import
   tsu-kv xoa-tep-nhap ~/.config/tsumind/bws/nhap-kho-YYYYMMDD.json             # NGAY sau khi chủ dự án báo đã nhập
   tsu-kv so-sanh cloudflare-tsumind-chi-doc ~/.config/tsumind/cloudflare-tsumind-chi-doc.env   # kiểm lại: mọi biến "khớp"
   ```

   - Tệp nhập theo khuôn xuất/nhập của Secrets Manager (`projects[{id,name}]`, `secrets[{id,key,value,note,projectIds}]`), quyền 600, chỉ
     trên ổ Linux; công cụ chỉ in tên bí mật + độ dài. Agent KHÔNG mở tệp này bằng bất kỳ công cụ nào (12.1); ghi chú mỗi bí mật có
     `han=<điền>` - chủ dự án sửa trên web sau khi nhập.
   - Import luôn TẠO project theo tệp: kho đã có project cùng tên ⇒ sau khi nhập, chuyển bí mật mới sang project cũ (chọn bí mật › Edit ›
     Project) rồi xoá project thừa vừa tạo; machine account chỉ đọc project đã cấp nên bí mật nằm ở project thừa sẽ không đọc được.
   - Import thất bại vì Bitwarden đổi khuôn ⇒ xoá tệp ngay (`xoa-tep-nhap`), báo agent sửa công cụ; không sửa tệp bằng tay.
4. **Machine accounts** → tạo 3 tài khoản và cấp quyền **Can read** (KHÔNG chọn "Can read, write"):
   - `may-agent-doc` → `tsumind-doc`
   - `may-agent-ghi` → `tsumind-doc`, `tsumind-ghi`
   - `may-dieu-phoi` → cả ba project
5. Mỗi machine account → tab **Access tokens** → New access token, tên `<tai-khoan>-YYYYMMDD`, **Expires: 90 ngày**. Token chỉ hiện MỘT lần.

**1.3 Đưa access token vào máy** - mở cửa sổ WSL RIÊNG (không phải phiên agent), cho từng tài khoản:

```bash
tsu-kv dat-khoa may-agent-doc     # dán access token khi được hỏi (không hiện trên màn hình), tự kiểm đăng nhập
tsu-kv dat-khoa may-agent-ghi
tsu-kv dat-khoa may-dieu-phoi
```

Sau đó xoá token khỏi clipboard (Win+V → Clear all) và ghi sổ hạn (agent ghi được: `so-han.py them`, tên token, hạn 90 ngày).
Không có terminal riêng: báo agent chạy `tsu-nhan-bi-mat` (clipboard, tự dọn Win+V) - đường dự phòng.

**1.4 Kho của khách** (ADR-0007 mục 3 điểm 9, phiếu XD-0012) - bí mật khách KHÔNG vào tổ chức TsuMIND. Ví dụ UBND (`xanuicam.vn`):

1. Thanh bên trái: **New organization** → tên `UBND`, gói **Free**, máy chủ US (cùng `vault.bitwarden.com`). Bật Secrets Manager.
2. **Projects** → tạo `ubnd-ha-tang`.
3. **Secrets** → nhập token Cloudflare của tài khoản UBND theo tên bó ở phiếu XD-0012 mục 2: `UBND_CLOUDFLARE_TEN_MIEN__CLOUDFLARE_API_TOKEN`,
   `UBND_CLOUDFLARE_BAO_VE__...`, `UBND_CLOUDFLARE_PAGES__...`, `UBND_CLOUDFLARE_CHI_DOC__...` (+ `__CLOUDFLARE_ACCOUNT_ID` nếu script cần),
   ghi chú `han=YYYY-MM-DD`.
4. **Machine accounts** → `may-ubnd`, quyền **Can read** project `ubnd-ha-tang`; access token hạn 90 ngày.
5. Terminal WSL riêng, đứng TRONG repo khách (bước tự kiểm cũng qua luật repo): `cd ~/projects/ubnd && tsu-kv dat-khoa may-ubnd`, rồi ghi sổ hạn.

Agent repo `xanuicam/ubnd` dùng: `tsu-kv --tai-khoan may-ubnd chay ubnd-cloudflare-ten-mien -- node scripts/cloudflare-chuan-hoa-ten-mien.mjs`.
`may-ubnd` gọi từ repo khác bị từ chối trước khi đọc access token.

## 2. Agent cài và dùng

```bash
bash scripts/kv/cai-kv.sh                 # hoặc --kiem: chỉ kiểm bản đã cài đúng ghim
python3 scripts/kv/test-tsu-kv.py         # phải in "N/N dat"
tsu-kv kiem                               # tài khoản mặc định may-agent-doc; đổi: tsu-kv --tai-khoan may-agent-ghi ...
tsu-kv liet-ke                            # tên bó, biến, project, độ dài, ghi chú - không giá trị
tsu-kv chay cloudflare-tsumind-pages -- npx wrangler pages deploy dist     # ưu tiên: không ghi đĩa
tsu-kv chay cloudflare-tsumind-chi-doc -- bash -c 'curl -sS -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" https://api.cloudflare.com/client/v4/user/tokens/verify -o /dev/null -w "%{http_code}\n"'
tsu-kv nap cloudflare-tsumind-chi-doc     # khi công cụ chỉ đọc được tệp: ghi ~/.config/tsumind/<bo>.env (600), giữ biến khác
tsu-kv so-sanh cloudflare-tsumind-chi-doc ~/.config/tsumind/cloudflare-tsumind-chi-doc.env
```

- Biến trong lệnh `chay` phải được shell CON mở rộng: dùng `bash -c '...$BIEN...'` với nháy đơn (nháy kép ⇒ shell ngoài mở rộng thành rỗng).
- Hook `noleak-guard` chặn: `bws secret ...`, `bws run`, `bws -t/--access-token`, ghi project; `tsu-kv chay ... -- printenv/env/echo/
  bash` không `-c`/`/proc/*/environ`/`curl -v`; `tsu-kv dat-khoa` từ agent.
- Nhật ký cục bộ: `~/.local/state/tsumind/kv-nhat-ky.tsv` (giờ, tài khoản, lệnh, bó, thư mục, kết quả).

## 3. Sự cố

- Nghi lộ access token / máy nhiễm: Secrets Manager → Machine accounts → Access tokens → **Revoke** (mất quyền ngay) ⇒ phiếu XK, tạo token
  mới, `tsu-kv dat-khoa` lại. Xoay luôn các token nền tảng trong project mà token đó đọc được.
- `tsu-kv kiem` báo lỗi xác thực: token hết hạn/bị thu hồi - tạo mới (mục 1.2 bước 5).
- Nâng `bws`: PR sửa `bws.sha256` (đối chiếu checksum bản phát hành + digest GitHub API + tự tính), chạy test, cài lại.
