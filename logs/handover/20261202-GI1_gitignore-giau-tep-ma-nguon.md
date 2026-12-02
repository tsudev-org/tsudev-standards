# PHIẾU - GI1: mẫu `.gitignore` theo tên (`*secret*`, `.npmrc`...) giấu tệp mã nguồn khỏi git

- **Mã phiếu**: 20261202-GI1 - **Từ**: phiên `tsuguard` - **Đến**: phiên điều phối `tsumind-standards`
- **Trạng thái**: ĐÓNG (02/12/2026, v11.4.0 đã phát hành) - **Mức**: cao (có thể đang xảy ra ở repo khác, im lặng)
- **AKB**: `tsuguard#ISS-20261202-1539-38b3`, `tsuguard#LES-20261202-1540-0fb8`

## 1. Chuyện gì xảy ra

tsuguard build cục bộ xanh từ P1 tới P6, nhưng CI đầu tiên (bản clone sạch, 02/12/2026) đỏ: `crates/tsuguard-core/src/secret.rs`
(mã nguồn kiểu `Secret`/`Masked`, không có bí mật) và `apps/tray/.npmrc` (chỉ `ignore-scripts`, `save-exact`) chưa bao giờ vào git vì
mẫu `*secret*` và `.npmrc` của `templates/gitignore/base.gitignore`. `git add -A` không báo gì. Đã sửa bằng ngoại lệ hẹp đúng từng tệp
(tsuguard PR #1).

## 2. Đề xuất cho bộ quy ước

1. `check-standards.sh`: cảnh báo (hoặc lỗi) khi `git ls-files --others --ignored --exclude-standard` có tệp đuôi mã nguồn
   (`.rs .ts .tsx .dart .cs .go .py .kt .swift`) nằm dưới `src/`, `lib/`, `crates/`, `app/`.
2. `GITIGNORE_POLICY.md`: ghi rõ ngoại lệ phải đặt SAU mẫu chặn, hẹp theo đường dẫn; khuyên tên mô-đun tránh `secret/credential/password`.
3. Quy trình chuyển máy/push lần đầu: build thử từ bản `git clone` sạch trước khi tin build cục bộ.
4. (Phụ) Org `tsumind-org` gói Free: repo **Private** không có ruleset (403), secret scanning/push protection (422), CodeQL. Phiếu/ADR
   yêu cầu "bật ruleset + secret scanning" cho repo Private cần ghi lớp bù hoặc quyết gói. tsuguard đã ghi ở ADR-0010 mục 3.1.

## 3. Kết quả (phiên điều phối điền)

- 02/12/2026 (tsudev-standards-2d) - quét mọi repo `~/projects/*` + `*/*`: `git ls-files --others --ignored --exclude-standard`, lọc tệp mã nguồn
  có tên chứa secret/credential/password/token/key/npmrc, bỏ thư mục build/venv/node_modules. CHỈ tên tệp, không đọc nội dung.
- Trúng 1 tệp ngoài tsuguard: **`tsudev/scripts/console-secrets.sh`** - bị `.gitignore:25 *secret*`, được `docs/console-access.md` +
  phiếu CP1 nhắc tới nhưng CHƯA BAO GIỜ vào git (bản clone sạch thiếu script). `noleak-inspect` báo `MIXED_RAW`, quyền 755 ⇒ HARD STOP 4a: không
  mở thêm, 👤 chủ dự án xem tệp có chứa giá trị bí mật không. Nếu chỉ là mã: thêm ngoại lệ hẹp `!scripts/console-secrets.sh` SAU mẫu chặn
  (hoặc đổi tên), chmod 755 giữ được. Nếu có giá trị bí mật: tách ra `~/.config/tsumind/*.env` trước, rồi mới commit script.
- Các kết quả khác đều là tệp sinh (`.next/`, `ios/Flutter/ephemeral/`, `.venv/`) - đúng là phải ignore.
- Chủ dự án ủy quyền 02/12 cho agent tự chọn phương án; phiên tsuguard đề xuất cùng phương án độc lập. ĐÃ LÀM ở bộ quy ước **v11.4.0**:
  - Đề xuất 1: `check-standards.sh` mục 3c - LƯU Ý (chưa TRƯỢT), chỉ luật ở `.gitignore` GỐC (`.gitignore` con của Flutter/Gradle báo nhiễu khi thử
    trên app-la-ban nên loại). Test `scripts/test-check-ignored-source.sh` 6 ca, thêm vào CI. Thử thật: tsudev báo đúng `console-secrets.sh`;
    app-la-ban, tsucontact, tsutramon, b4djl1h-cmdb, tsufiles, tsuguard ĐẠT.
  - Đề xuất 2-3: `GITIGNORE_POLICY.md` v2.1.0 mục 8 (đổi tên trước, ngoại lệ hẹp SAU mẫu chặn, tách giá trị bí mật trước, build từ clone sạch).
  - Đề xuất 4: **ADR-0006** - giữ Free; Public mặc định; Private dùng lớp bù (gitleaks binary ghim, CodeQL bằng workflow, quy trình PR + ADR-0005).
- `tsudev/scripts/console-secrets.sh`: GIỮ ngoài git tới khi chủ dự án xem (HARD STOP 4a, phiếu GI1T của phiên tsuguard ở repo tsudev).
- Trạng thái: ĐÓNG - PR #170 gộp, tag + release `v11.4.0` đẩy 02/12/2026 (phiên tsudev-standards-26; tag bị sót ở phiên trước, repo con báo codeload 404).
