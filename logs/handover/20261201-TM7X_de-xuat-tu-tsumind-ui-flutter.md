# PHIẾU ĐỀ XUẤT - TM7X: ba việc cho bộ quy ước, phát hiện khi làm TM7 ở `tsumind-ui-flutter`

- **Mã phiếu**: 20261201-TM7X - **Từ**: phiên repo `tsumind-ui-flutter` (01/12/2026) - **Đến**: phiên điều phối `tsumind-standards`
- **Trạng thái**: ĐÃ XỬ LÝ (chờ merge v10.10.0)
- **Liên quan**: phiếu `20261130-TM7` của repo `tsumind-ui-flutter`, nhánh `chore/tm7-doi-ten-tsumind` (v0.10.0)

## 1. LỖI cổng `scripts/check-naming.sh`: mẫu allowlist sai cú pháp ⇒ báo OK giả (fail-open)

Vòng lọc `hits=$(printf '%s\n' "$hits" | grep -v -- "^$a" || true)` nuốt lỗi của `grep`: một mẫu sai (vd. viết ERE
`(a|b)` trong khi `grep -v` chạy BRE ⇒ "Unmatched ( or \(") làm `grep` thoát 2, `|| true` biến `hits` thành rỗng và cổng
in `OK` dù còn vi phạm. Tái hiện: thêm dòng `^(lib|test)/` vào `allowlist-legacy.txt` của repo có vi phạm ⇒ `OK`.

Đề xuất sửa (giữ tương thích mẫu BRE hiện có):

```bash
for a in "${allow[@]:-}"; do
  [[ -z "$a" ]] && continue
  a=${a#^}
  rc=0; printf 'x\n' | grep -q -- "^$a" || rc=$?
  (( rc > 1 )) && { echo "check-naming: mẫu allowlist lỗi cú pháp: $a" >&2; exit 2; }
  hits=$(printf '%s\n' "$hits" | grep -v -- "^$a" || true)
done
```

và ghi rõ trong đầu tệp + `NAMING_CONVENTION.md` mục 13: mẫu là **GNU grep BRE** (`\(..\|..\)`, `\+`). Tạm thời repo
`tsumind-ui-flutter` có bước CI riêng kiểm cú pháp mẫu.

## 2. Chữ HỢP ĐỒNG còn "TsuDEV" trong bộ quy ước v10.7.0

Repo thư viện so nguyên văn với `.standards`, nên chưa đổi được các chữ sau (đang ở `allowlist-legacy.txt`):

- `PRODUCT_POLICY.md` 3.7.3/7.5/7.6: "TsuDEV Pro", "Ứng dụng TsuDEV miễn phí...", 4.2 nhãn "Đã ủng hộ TsuDEV".
- `CROSS_DEVICE_LOGIN.md` mục 7: "tsudev không bao giờ hỏi mã này...", "Mã QR này không phải của tsudev."; mục 3 T9
  tiền tố QR `https://tsudev.com/x/` (cần quyết định giai đoạn chuyển: nhận một hay hai tên miền - repo không tự nới).
- `AUTH_AND_ACCOUNT.md` 14.4.3 thân nhắc đăng nhập "tài khoản TsuDEV".
- Tên gói trong tài liệu: `tsudev_ui` → `tsumind_ui` (APPLE_CICD, AUTH 726/748, CROSS_DEVICE 62, APP_INTEGRITY 190,
  LOCAL_SYNC 94/117, DESIGN_SYSTEM 204, PRODUCT_POLICY 136/376); `tokens/pro-themes.json` `"name": "tsudev-pro-themes"`.

Đề xuất: một bản MINOR đổi các chữ trên (giữ ý nghĩa), báo các repo thư viện đồng bộ + sửa test trong cùng PR.

## 3. Tên check CI bắt buộc trong ruleset

Ruleset `main` của các repo đòi check theo **tên job** (vd. `Quy ước tsudev`, `Gói Flutter (tsudev_ui)`). Đổi tên job
trước ruleset ⇒ PR treo chờ check không tồn tại. Đề xuất phiên điều phối (có quyền admin org) đổi tên check trong ruleset
toàn hệ một lượt sau TM7, rồi các repo đổi tên job; hoặc ghi vào `TSUMIND_MIGRATION.md` thứ tự này.

## 4. Kết quả xử lý (phiên điều phối điền)

Phiên điều phối 01/12/2026, bộ quy ước **v10.10.0** (nhánh `docs/tm7x-check-naming-va-chu-hop-dong`, xếp trên PR v10.9.0).

1. **Mục 1 - đã sửa, có chỉnh lại chẩn đoán.** `^(lib|test)/` thực ra là BRE **hợp lệ** (khớp chữ "(lib|test)/" nguyên văn) nên chỉ
   làm miễn trừ vô tác dụng, không gây OK giả. Fail-open THẬT xảy ra khi mẫu sai cú pháp BRE (vd. `^lib/\(`) và khi `git grep` lỗi -
   cả hai đã bị `|| true` nuốt. Nay: thoát 2 cho cả hai; mẫu kiểu ERE in cảnh báo; quét cả tệp chưa commit (bài học tsuswico
   LES-20261201-0005). Test `scripts/test-check-naming.sh` 6 ca chạy trong CI (bản cũ trượt 3). Bước CI kiểm cú pháp riêng ở
   `tsumind-ui-flutter` có thể gỡ sau khi đồng bộ v10.10.0.
2. **Mục 2 + mục 5 - đã đổi** như CHANGELOG 10.10.0. Tiền tố QR: quyết định (D-14) nhận **hai** tiền tố viết cứng, IdP chỉ chuyển
   sang phát `https://tsumind.com/x/` khi đích trả đúng trang và mọi app hạng A, B đã phát hành bộ quét mới (`CROSS_DEVICE_LOGIN` 4.0).
   Tên miền trong chuỗi (vd. "tải bản chính thức tại tsudev.com") giữ tới khi `tsumind.com` trả `200` (đo 01/12: chưa phục vụ).
3. **Mục 3 - quy trình theo từng repo** (`TSUMIND_MIGRATION.md` 0.6.3), không đổi một lượt (đổi ruleset trước làm treo mọi PR đang
   mở). Script `scripts/b11/ruleset-check-rename.sh`. Repo nào sẵn sàng thì ghi phiếu sang phiên điều phối kèm PR + cặp tên.

Trạng thái: **ĐÓNG** khi PR v10.10.0 merge; phiếu `20261201-TM7XR` đã ghi vào 6 repo có check tên cũ + repo so nguyên văn.

## 5. Bổ sung từ phiên `tsumind` (tsudev-6d, 01/12/2026)

- Cùng vấn đề mục 2: `PRODUCT_POLICY.md` 3.7/7.5/7.6 ("TsuDEV Pro") và `APP_INTEGRITY.md` 2.2-2.3 ("hệ thống TsuDEV") là chữ nguyên văn
  trong v10.7.0; repo `tsumind` có test đối chiếu nguyên văn ⇒ chờ bản MINOR của trung tâm.
- PR tsumind #432 (B11 phần còn), #433 (B2/B3/B5 hiển thị TsuMIND + logo) chờ chủ dự án duyệt cổng bản quyền.
