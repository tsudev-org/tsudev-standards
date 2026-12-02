# PHIẾU XOAY KHOÁ - VirusTotal API key (`VT_API_KEY`) - PHIẾU GỐC

> Theo `SECURITY_BASELINE.md` mục 12.3 (tsudev-standards v8.3.0). Còn `MỞ` thì hook `SessionStart` nhắc mọi phiên của repo
> này; agent `MUST` nhắc chủ dự án ở đầu phiên, trước khi làm task. **KHÔNG ghi giá trị bí mật vào phiếu.**

- **Mã phiếu**: 20261126-XK1
- **Trạng thái**: ĐÓNG - chấp nhận rủi ro (26/11/2026, tài khoản VirusTotal miễn phí không tạo lại khoá được)
- **Người phát hiện**: phiên cấu hình máy (projects-dc), rà soát Zero Secret Exposure - **Thời điểm**: 19:16 26/11/2026
- **Mức độ**: Cao

## 1. Bí mật

| Tên biến / loại | Dịch vụ + phạm vi quyền | Nơi lưu hiện tại | Nơi đang dùng (phải cập nhật khi xoay) |
| --- | --- | --- | --- |
| `VT_API_KEY` | VirusTotal API (tài khoản của chủ dự án) - tra cứu + tải tệp lên quét | `~/.config/tsudev/virustotal.env` (đã chuyển `KEY=VALUE`, 600) | GitHub Actions secret **cấp org `tsudev-org`** `VT_API_KEY` (job `virustotal` ở release của 23 repo); script `app-la-ban/tools/build/kiem-virustotal.sh` đọc tệp cục bộ |

## 2. Lộ ở đâu, khi nào

- Giá trị khoá **đang dùng** xuất hiện nguyên văn trong lịch sử phiên agent (`~/.claude/projects/**.jsonl`, đã gửi tới API
  mô hình) của 11 nơi: `~/projects` (điều phối), app-la-ban, lotus-share, qulythuchi, tsucontact, tsucwico, tsudev,
  tsutramon (tsudev-trafficmonitor), tsudisk, tsufiles, tsuswico - mỗi nơi 1-2 phiên, trước 26/11/2026.
- Nguyên nhân: tệp từng là khoá thô một dòng -> agent đọc bằng `cat`/`sed`/`cut` khi dùng. Đã chặn bằng hook
  `noleak-guard` (v8.2.0) và đổi tệp sang `VT_API_KEY=...` (v8.3.0).
- Phát hiện: đối chiếu mã băm giá trị bí mật đang dùng với lịch sử phiên (không in giá trị).

## 3. Việc của chủ dự án

- [ ] VirusTotal -> API key -> tạo lại khoá (khoá cũ tự mất hiệu lực)
- [ ] Nạp khoá mới vào `~/.config/tsudev/virustotal.env` dạng `VT_API_KEY=...` qua `tsu-nhan-bi-mat --luu`, không dán vào chat
- [ ] Cập nhật secret cấp org: `( set -a; . ~/.config/tsudev/virustotal.env; set +a; printf %s "$VT_API_KEY" | gh secret set VT_API_KEY --org tsudev-org --visibility all )`
- [ ] Kiểm chứng: `./tools/build/kiem-virustotal.sh <tệp bất kỳ>` ở app-la-ban chạy được; một release có job `virustotal` xanh
- [ ] Ghi mục 4, đổi Trạng thái -> ĐÓNG ở phiếu này **và** các phiếu con (mục 5)

## 4. Kết quả

-

## 5. Phiếu con (cùng mã, nhắc trong từng repo)

`~/projects/logs/handover`, app-la-ban, lotus-share, qulythuchi, tsucontact, tsucwico, tsudev, tsutramon, tsudisk, tsufiles,
tsuswico - tệp `logs/handover/20261126-XK1_xoay-virustotal-api-key.md`. Agent đóng phiếu con khi phiếu gốc đã ĐÓNG.

## Quyết định chủ dự án 26/11/2026 - CHẤP NHẬN RỦI RO (đóng phiếu)

- Khoá VirusTotal **không tạo lại được**: tài khoản VirusTotal đang là gói miễn phí. Không xoay.
- Rủi ro còn lại thấp: khoá chỉ có quyền tra cứu/tải tệp lên quét của tài khoản miễn phí, không gắn thanh toán; tệp quét
  vốn là bản phát hành công khai. Hậu quả xấu nhất: người khác dùng hết hạn mức ngày -> job `virustotal` tạm lỗi.
- Giảm thiểu đã làm: tệp `~/.config/tsudev/virustotal.env` đổi `VT_API_KEY=...` (600); hook `noleak-guard` chặn đọc/in.
- Mở lại phiếu MỚI (không sửa phiếu này) khi: đổi/nâng cấp tài khoản VirusTotal (-> xoay ngay), hoặc thấy dấu hiệu lạm
  dụng (job `virustotal` báo vượt hạn mức bất thường).
- Agent KHÔNG cần nhắc chủ dự án về phiếu này nữa.
