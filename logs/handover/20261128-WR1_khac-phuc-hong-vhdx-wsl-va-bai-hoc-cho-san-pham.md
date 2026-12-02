# PHIẾU BÀN GIAO - Khắc phục hỏng ext4.vhdx của WSL, sự cố mã độc, và bài học giao cho từng sản phẩm

- **Mã phiếu**: 20261128-WR1
- **Từ**: phiên khắc phục sự cố (Claude Code chạy trong distro Debian trợ giúp, máy cũ) - **Đến**: agent điều phối TsuMIND ở `tsudev-standards`, để phân phối phiếu con cho các repo sản phẩm
- **Thời điểm**: 28/11/2026
- **Trạng thái**: ĐÓNG phần điều phối (02/12/2026, v11.5.0) - phiếu con MỞ ở 4 repo
- **Nhánh git**: không có (phiếu sinh ngoài repo; khi đưa vào repo, agent điều phối tạo nhánh `docs/wr1-bai-hoc-su-co-vhdx` theo `GIT_WORKFLOW.md`)

> Phiếu không chứa thông tin cá nhân: tên tài khoản Windows/Linux, email, đường dẫn profile đều thay bằng `<user-win>`, `<user-linux>`.
> Nhật ký gốc đầy đủ nằm trong bản sao lưu `linux/debian-wsl-recovery-20261128.tar.zst` (thư mục `wsl-recovery/`: `LOG.md`, `REPORT.md`, `DAMAGED-FILES.md`, `SETUP-NEW-MACHINE.md`, `logs/`).

## 1. Việc đã làm xong

### 1.1 Diễn biến và nguyên nhân
- **Triệu chứng:** trong distro Ubuntu, `find` báo `Bad message` (EBADMSG); kernel chuyển ext4 sang read-only; `apt` báo "Read-only file system".
- **Nguyên nhân khả dĩ nhất** (có bằng chứng, chưa chứng minh tuyệt đối):
  1. **Thao tác thu nhỏ VHDX bị ngắt.** Ngày 27/11 lúc 21:27 có chạy script bảo trì: `fstrim -av` → `wsl --shutdown` chờ cố định 8 giây → `diskpart: attach vdisk readonly; compact vdisk`. Log chỉ có phần TRƯỚC, không có phần SAU, tức script không chạy hết.
  2. **Ổ C: gần đầy:** còn trống 23,1/325 GB (7%) trong khi VHDX động nặng 200 GB.
  3. **Kiểu hỏng:** 346 file **giữ nguyên kích thước nhưng toàn byte 0**, kể cả object git có ngày sửa từ tháng 7. Mất dữ liệu vừa ghi khi tắt đột ngột không giải thích được việc file cũ hàng tháng bị rỗng; ánh xạ khối hoặc trim của VHDX bị hỏng thì giải thích được.
  4. **Bối cảnh:** máy nhiễm mã độc từ tháng 08/2026 (KMSPico giả, proxyware Infatica, `Worm:Win32/Fadok.A`, sâu USB kiểu `RECYCLER.BIN\explorer.exe` + `adobeupdate.dat`, `Skypee\AutoIt3.exe`, `autorun.inf`, shortcut `.lnk` giả tài liệu). Module `Microsoft.PowerShell.Utility` không nạp được (`Write-Host`, `Sort-Object`, `Format-Table`, `New-Object` đều lỗi).
- **Kết quả:** filesystem sạch (`e2fsck -fn` rc=0), Ubuntu mount rw, 0 lỗi ext4; mã nguồn không mất file nào; 38/41 repo git sạch, 3 repo private chỉ thiếu object trong lịch sử đã push; bản sao lưu sạch đã được Defender quét và chuyển ra USB exFAT để cài lại Windows.

### 1.2 Danh mục nền tảng, công cụ, kỹ thuật đã dùng

| Nhóm | Công cụ / kỹ thuật | Dùng để | Ghi chú, bẫy đã gặp |
|---|---|---|---|
| Cô lập ổ hỏng | `wsl --mount --vhd <ext4.vhdx> --bare` (cần Admin), `wsl --unmount` | Gắn VHDX của distro hỏng vào một distro khỏe (Debian) để xử lý từ ngoài | Tên thiết bị (`/dev/sdX`) đổi mỗi lần gắn: xác định bằng `lsblk`/`blkid` (ext4 khoảng 1T, không mount, khác ổ gốc), đối chiếu UUID |
| Đọc an toàn | `mount -o ro,noload` | Đọc ext4 hỏng mà không replay journal, không ghi | Bắt buộc trước khi chạy e2fsck |
| Chẩn đoán FS | `dumpe2fs -h` (state, Last checked, mount count), `e2fsck -fn` (chỉ đọc), `e2fsck -fy` (sửa, chỉ khi đã có bản sao lưu), `mke2fs -n` (chỉ để xem vị trí superblock dự phòng) | Biết FS đã được kiểm lúc nào, còn lỗi không | Mã thoát: 0 sạch, 1-2 đã sửa, từ 4 trở lên còn lỗi. **Cấm** `debugfs -w`, `tune2fs -O ^…`, `dd of=` |
| Cứu file | `lost+found` + `git hash-object` | File mất tên vẫn so được với blob trong git → khôi phục đúng từng byte | 8/8 file mã nguồn quan trọng được nhận diện chỉ bằng hash |
| Phát hiện hỏng âm thầm | Quét file **kích thước > 0 nhưng toàn byte 0** (perl/awk đọc từng khối 1 MiB) | Tìm file bị "rỗng ruột" mà FS không báo lỗi | Loại trừ trường hợp hợp lệ: fuzz corpus đặt tên theo SHA-1 nội dung (`1489f923…` = 2 byte `\0`) |
| Sửa git | `git fsck --full --no-dangling`; nhận diện object rời bằng zlib-inflate + SHA-1 (perl `Compress::Zlib`); chèn object từ lost+found; `git clone --mirror` ẩn danh rồi chép pack; `git hash-object -w` từ working tree / bản zip cũ; dựng lại tree bằng index tạm không cache-tree (`git ls-files -s \| GIT_INDEX_FILE=tmp git update-index --index-info; git write-tree --missing-ok`); `git bundle create … --branches --not --remotes` cho commit chưa push | Sửa object hỏng hoặc mất mà không cần quyền ghi lên remote | **Bẫy:** dọn object thừa bằng `fsck --unreachable --no-reflogs` sẽ xóa luôn object chỉ reflog cần; phải bỏ `--no-reflogs`. Fetch/clone phải tắt credential helper (`-c credential.helper=` `GIT_TERMINAL_PROMPT=0`) trên máy nghi nhiễm mã độc |
| Sao lưu | `tar` + `zstd -T0` (+ tùy chọn `gpg --symmetric AES256`), phân loại `build/dist/out/target/bin/obj/lib/vendor` theo `git check-ignore`; `7z a -t7z -mx=1..5` loại `*.exe *.dll *.lnk *.vbs *.scr autorun.inf RECYCLER* Skypee`; `7z t`; `sha256sum` | Bản sao lưu đầy đủ, kiểm chứng được, không mang mã độc | Chạy phân loại git **trong** distro gốc (đường dẫn worktree tuyệt đối mới đúng). Thiếu `.sha256` = bản sao lưu chưa hoàn tất. File đang mở (Zalo DB) → 7z cảnh báo "being used by another process" |
| Mã độc | Defender: CIM `root/Microsoft/Windows/Defender` (`MSFT_MpThreatDetection`, `MSFT_MpThreat`, `MSFT_MpComputerStatus`), `MpCmdRun.exe -Scan -ScanType 3 -File <path> -DisableRemediation` | Đọc lịch sử phát hiện; quét chỉ báo cáo, không tự xóa | File bị Defender chặn đọc thì hiện lỗi "Invalid argument / no read permission" từ WSL |
| Sức khỏe phần cứng | CIM `root/Microsoft/Windows/Storage` `MSFT_PhysicalDisk` (HealthStatus 0/1/2), `chkdsk C: /scan`, `[IO.DriveInfo]` | SSD khỏe hay không; NTFS có lỗi không; dung lượng trống | `Get-PhysicalDisk \| Format-Table` hỏng do module Utility; `wmic` đã bị gỡ khỏi Windows mới → dùng CIM hoặc .NET |
| Interop | `wsl.exe` từ distro trợ giúp: output UTF-16 phải `tr -d '\0'`; truyền script qua **file** trong `%TEMP%` (stdin qua heredoc có lúc không tới); `timeout` không gọi được hàm shell | Điều khiển distro khác và Windows từ một distro | Agent **cấm** `wsl --shutdown` / `wsl --terminate <distro đang chạy agent>` (tự giết phiên) |

## 2. Việc dang dở + bước tiếp theo CỤ THỂ
- [ ] Máy mới: chạy `CLAUDE.md` ở gốc USB `SACHBACKUP` (khôi phục theo `restore-manifest.json`, cài phần mềm theo `software-plan.json`).
- [ ] 3 repo private còn thiếu object lịch sử (`b4djl1h-cmdb`, `tsugamelabs/tsudev-nuicam3d`, `wedding-sumy`): `git clone --mirror` có xác thực bằng token mới → chép `objects/pack/*` → `git fsck` (lệnh chi tiết: `SETUP-NEW-MACHINE.md` mục 3).
- [ ] Push commit chưa push: `b4djl1h-cmdb` `e78933e` (bundle dự phòng trong bản sao lưu), `tsudev-nuicam3d` (4 commit).
- [ ] Thu hồi và tạo mới toàn bộ token/khóa: GitHub (kèm recovery codes), GCP, Cloudflare, Supabase, SSH. Lập phiếu `XK` theo `XOAY_KHOA.md` cho từng loại khóa. Khóa ký Android/Tauri updater/GPG package: giữ để phát hành tiếp, đánh giá xoay vòng.
- [ ] Agent điều phối: tạo phiếu con theo mục 4 cho từng repo, cập nhật bảng trong `logs/STATE.md`.

## 3. File liên quan / đang khóa

| Đường dẫn | Lý do | Còn khóa? |
| --- | --- | --- |
| `logs/handover/20261128-WR1_…md` (phiếu này) | Nguồn để phân phối | Không |
| Bản sao lưu: `SachBackup/linux/debian-wsl-recovery-20261128.tar.zst` | Nhật ký và log gốc | Không |

## 4. Yêu cầu gửi agent điều phối (phân phối thành phiếu con)

**Nguyên tắc chung cho mọi sản phẩm chạm vào ổ đĩa / WSL / Windows (đề xuất đưa vào chuẩn mới `docs/DISK_AND_WSL_SAFETY.md`, MINOR):**
1. Trước mọi thao tác có rủi ro mất dữ liệu: kiểm tra dung lượng trống (C: dưới 15% thì **chặn**, trừ khi người dùng xác nhận rõ ràng), sức khỏe SSD (CIM `MSFT_PhysicalDisk`), NTFS dirty bit (`fsutil dirty query`), và có điểm hoàn tác / bản sao lưu đã kiểm chứng.
2. Không bao giờ đụng VHDX của WSL khi distro còn chạy. Sau `wsl --shutdown`, **chờ tới khi** không còn `vmmem`/`vmmemWSL` và `wsl -l --running` rỗng, không chờ cố định N giây. Không thu nhỏ hay chống phân mảnh VHDX khi ổ chứa nó còn trống dưới (kích thước VHDX + 10%).
3. Không phụ thuộc module `Microsoft.PowerShell.Utility`: dùng .NET (`[Console]`, `[IO.DriveInfo]`, `[Threading.Thread]::Sleep`) và CIM. Có bước tự kiểm môi trường PowerShell trước khi chạy.
4. Nhật ký từng bước có phần TRƯỚC/SAU; bước ghi phải idempotent và có hoàn tác; script bị ngắt giữa chừng phải tự phát hiện ở lần chạy sau.

**Phiếu con đề xuất:**

| Repo | Mã gợi ý | Cần thay đổi gì | Tiêu chí hoàn thành |
|---|---|---|---|
| `tsudisk` | WR1-DISK | (a) Chặn mở rộng/thu nhỏ phân vùng khi phát hiện VHDX của WSL đang được dùng trên volume đó (liệt kê `%LOCALAPPDATA%\wsl\*\ext4.vhdx` và các distro), yêu cầu `wsl --shutdown` và xác nhận VM đã tắt; (b) tiền kiểm: dung lượng trống, `fsutil dirty query`, `MSFT_PhysicalDisk.HealthStatus`, gợi ý `chkdsk /scan`; (c) nếu có tính năng "thu nhỏ WSL": thay script kiểu `fstrim → shutdown → sleep 8 → diskpart compact` bằng quy trình có điều kiện chờ, kiểm dung lượng, bản sao lưu (`wsl --export`) trước, và ghi log SAU bắt buộc; (d) sao lưu BCD trước thao tác boot | Test tích hợp trong Windows Sandbox/VM: thao tác bị chặn khi WSL chạy hoặc ổ dưới 15%; log có đủ TRƯỚC/SAU; giả lập ngắt giữa chừng thì lần chạy sau phát hiện và hoàn tác |
| `tsucwico` | WR1-CWICO | (a) Danh sách **không bao giờ gỡ hoặc tắt**: WSL, VirtualMachinePlatform, Hyper-V, Windows Sandbox, Defender, các module lõi PowerShell (`Microsoft.PowerShell.Utility/Management`), `wmic` thay thế; (b) tự kiểm sau khi chạy: `Import-Module Microsoft.PowerShell.Utility` phải được, nếu không thì hoàn tác; (c) tính năng **phát hiện dấu vết sâu USB** chỉ báo cáo: `RECYCLER.BIN` chứa `explorer.exe`/`*.dat`, `autorun.inf`, `Skypee\AutoIt3.exe`, `.lnk` trùng tên tài liệu, `.exe` mang tên văn bản ("Công văn…exe"); (d) giữ `.wsb` trong `tsucwico-sandbox` làm môi trường test chuẩn | Test trên Sandbox: chạy debloat xong PowerShell Utility vẫn nạp được; bộ mẫu sâu USB giả (file rỗng đúng tên) đều được báo |
| `tsuguard` | WR1-GUARD | (a) Cảnh báo khi secret (`.env*`, `*.jks`, `*.keystore`, khóa SSH/GPG, `updater.key`) bị chép **không mã hóa** ra ổ rời (exFAT/FAT32/USB) hoặc vào bản nén; (b) quét worktree tìm token lộ trong tài liệu và test (sự cố đã gặp ở `ubnd-wt-*`); (c) phát hiện file toàn byte 0 trong repo trước khi commit hoặc sao lưu (dấu hiệu hỏng FS) | Ca test: chép `.env` ra USB thì có cảnh báo; commit có file toàn 0 thì bị chặn kèm giải thích |
| `tsutramon` | WR1-TRAMON | Cảnh báo khi dung lượng trống ổ hệ thống dưới 15% và khi kích thước `ext4.vhdx` tăng nhanh; hiển thị trạng thái `MSFT_PhysicalDisk.HealthStatus` | Ngưỡng cấu hình được; không cần quyền Admin để đọc |
| `tsudev-standards` | WR1-STD | Viết `docs/DISK_AND_WSL_SAFETY.md` (nguyên tắc chung ở trên + danh mục mục 1.2); bổ sung `AGENT_PROTOCOL.md`: agent không chạy `wsl --shutdown`/`--terminate` distro của chính nó; mọi fetch/clone trên máy nghi nhiễm phải tắt credential helper; quy trình sao lưu `KEEP_GIT=1 KEEP_LOCKS=1` + kiểm `.sha256` | PR qua `check-standards.sh`; đồng bộ xuống repo con theo quy trình hiện hành |

## 5. Cảnh báo và quyết định quan trọng
- Bản sao lưu trên USB **không mã hóa** (chủ dự án chọn, để Defender quét được). Coi mọi secret trong đó là đã lộ, vì máy cũ nhiễm mã độc từ tháng 08/2026.
- "Nguyên nhân khả dĩ nhất" ở mục 1.1 là suy luận từ bằng chứng (log thu nhỏ VHDX dang dở, ổ C: còn 7%, kiểu hỏng toàn byte 0 trên file cũ), chưa tái hiện được. Phiếu con nên viết test tái hiện trong VM trước khi kết luận cứng.
- 12 file trong `node_modules` và khoảng 300 file build/cache bị toàn 0 trên máy cũ: máy mới phải cài lại sạch (`npm ci`) và build lại, không chép `node_modules`/`dist` cũ.
- `DiskExtend\bcd-backup-*` (bản sao lưu BCD của máy cũ) cố ý không mang sang máy mới: không áp được cho bản cài mới.

## 6. Trạng thái cổng kiểm
- [ ] `./scripts/check-standards.sh` đạt (chạy khi đưa phiếu vào repo)
- [ ] Lint và test đạt (không áp dụng cho phiếu tài liệu)
- [ ] `git status` sạch ngoài phạm vi bàn giao

## 7. Kết quả xử lý (agent nhận điền sau khi thực hiện)
- 02/12/2026 - tsudev-standards-26 (phiếu chưa từng vào git tới 02/12 - đã commit ở PR #173): WR1-STD XONG - `docs/DISK_AND_WSL_SAFETY.md`
  v1.0.0 + `AGENT_PROTOCOL.md` v2.9.0 mục 6, bộ quy ước `v11.5.0`. Phiếu con `20261128-WR1-{DISK,CWICO,GUARD,TRAMON}_*` đặt ở logs/handover
  của tsudisk, tsucwico, tsuguard, tsutramon (repo con tự commit). Mục 2 (máy mới, 3 repo private thiếu object, push commit tồn, xoay token):
  thuộc phiên khôi phục/👤 - XK3 giai đoạn B đang theo dõi phần xoay bí mật; không làm ở bộ quy ước.
