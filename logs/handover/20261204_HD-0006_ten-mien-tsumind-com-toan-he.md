# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - mọi dự án dùng tên miền tsumind.com và tên TsuMIND

- **Mã phiếu**: HD-0006
- **Từ**: tsulink (phiên `tsulink-02`) - **Đến**: tsumind-standards (phiên điều phối)
- **Thời điểm**: 11:11 04/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: cao
- **AKB**: không

## 1. Bối cảnh

Chủ dự án yêu cầu (04/12/2026): mọi lập trình viên/agent khi xây dựng, phát triển dự án/phần mềm/công cụ/app phải dùng tên miền
`https://tsumind.com` và tên hệ sinh thái TsuMIND; mọi liên kết tới `tsudev.com` chuyển sang `tsumind.com`.

`NAMING_CONVENTION.md` và D-15 đã theo hướng này, nhưng `ECOSYSTEM_IDENTITY.md` vẫn `MUST` dùng `tsudev.com`. Agent làm đúng tài liệu đó
sẽ ghi tên miền cũ. `check-naming.sh` chỉ quét tệp trong git nên không thấy trang chủ/mô tả repo trên GitHub.

## 2. Việc / đề xuất cụ thể

- [ ] 1. Thêm quy tắc `MUST` vào `AGENTS.md` + `NAMING_CONVENTION.md`: nội dung, liên kết, siêu dữ liệu mới dùng `tsumind.com` và TsuMIND;
      `tsudev.com` chỉ còn là nguồn chuyển hướng. Nêu rõ ngoại lệ (mục 5).
- [ ] 2. Sửa `ECOSYSTEM_IDENTITY.md` (30 dòng): các dòng 64-69, 128, 140, 159, 290, 542, 547 là quy tắc agent làm theo. Dòng 290 còn bảo giữ
      liên kết cũ tới khi TM10 bật chuyển hướng: cần chốt lại theo yêu cầu mới.
- [ ] 3. Rà các tài liệu/mẫu còn lại, ưu tiên thứ repo con chép theo: `templates/AGENTS.downstream.md`, `templates/legal/FOOTER_OWNER.md`,
      `PRODUCT_POLICY.md` (25 dòng), `PACKAGING.md` (17), `EMAIL.md` (49), `AUTH_AND_ACCOUNT.md` (20).
- [ ] 4. Đổi siêu dữ liệu GitHub của org và các repo ở mục 3 (phiên điều phối hoặc phát phiếu con).
- [ ] 5. Thêm bước kiểm siêu dữ liệu GitHub (`homepage`, `description`) vào công cụ rà quét, ví dụ `gh-ra-quet`.

## 3. Bằng chứng

Đo bằng `gh repo list <org> --json description,homepageUrl` ngày 04/12/2026, không tính tsulink. Còn tên cũ trong trang chủ hoặc mô tả:

- `tsumind-org` (17): tsuscan, agent-kb, tsumind, tsumind-standards, tsudisk, lotus-share, tsumind-ui-flutter, homebrew-tap, tsucwico,
  tsutramon, sound-db, qulythuchi, tsucontact, linux-packages, scoop-bucket, .github, tsusync. Hồ sơ org: `blog` = `https://tsudev.com`.
- `TsuGameLabs` (8): tsumind-nuicam3d, tsumind-luyen-go-phim, tsumind-game-kit, tsumind-noi-hinh-giong-nhau, tsumind-lat-manh-ghep,
  tsumind-chu-chim-vo-canh, tsumind-xin-chao-nui-cam, tsumind-luyen-go-phim-releases.

Địa chỉ mới, đo bằng `curl` từ máy này:

| Trả 200 | Chưa kết nối được |
| --- | --- |
| `tsumind.com`, `disk.`, `lotus.`, `cwico.`, `tramon.`, `qulythuchi.`, `luyen-go-phim.` | `scan.`, `sound.`, `contact.`, `pkg.` |

tsulink: mã và tài liệu sạch từ Phase TM7; trang chủ và mô tả repo trên GitHub đã đổi 04/12/2026.

## 4. Bài học rút ra

- Đổi tên thương hiệu phải gồm cả siêu dữ liệu ngoài git: trang chủ, mô tả repo, hồ sơ org.
- Không thay hàng loạt bằng tìm-thay thế: kiểm địa chỉ mới trả 200 trước, nếu không sẽ tạo link hỏng.

## 5. Phương án và lý do

Đổi ngay các địa chỉ đã chạy; địa chỉ chưa chạy thì đổi sau khi dựng xong. Đề xuất giữ nguyên các nhóm sau:

- issuer OIDC, endpoint updater, kho gói và email đang dùng: đổi theo kế hoạch TM riêng, không đổi theo phiếu này;
- tên repo cũ dùng cho chuyển hướng GitHub, khoá ký phát hành;
- vector mật mã đã phát hành, thông báo bản quyền, CHANGELOG và nhật ký cũ.

## 6. Tiêu chí xong

- Không tài liệu hay mẫu nào của bộ quy ước còn yêu cầu dùng `tsudev.com` cho nội dung mới.
- Lệnh ở mục 3 không còn trả về repo nào, trừ ngoại lệ có ghi lý do.
- Phát hành bản bộ quy ước mới để repo con đồng bộ.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `NAMING_CONVENTION.md` mục 21, sửa tài liệu/mẫu/tokens, phát hành `13.27.0`; phiếu `HD-0007` cho 27 repo.
- **Ngày**: 04/12/2026
- **Ghi chú cho phiên gửi**: chủ dự án cho đổi thẳng vì chưa có người dùng thật, nên issuer và updater cũng đổi. Khoá ký giữ nguyên.
