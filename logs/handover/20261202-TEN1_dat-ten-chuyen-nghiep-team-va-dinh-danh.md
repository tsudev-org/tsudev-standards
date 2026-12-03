# Phiếu 20261202-TEN1 - Đặt tên chuyên nghiệp cho team, định danh, tài nguyên (thay `chu-so-huu`)

- **Từ**: agent-tsutmylink (phiên tsutmylink-7b) · **Tới**: phiên điều phối bộ quy ước · **Ngày**: 02/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ phần bộ quy ước (04/12/2026, `v13.20.0`, phiếu điều phối `DP-0002`); tạo team `maintainers` chờ chủ dự án.
- **Yêu cầu của chủ dự án (nguyên ý)**: cập nhật tên cho chuyên nghiệp, hiện đại, phù hợp nhất với từng dự án; bổ sung
  nguyên tắc để **mọi agent** không dùng/đặt tên thiếu chuyên nghiệp như `chu-so-huu`, nhằm đảm bảo mọi dự án có tên phù
  hợp, chuyên nghiệp nhất với mục đích xây dựng và phát triển sản phẩm.

## 1. Hiện trạng

- Team chuẩn `@tsumind-org/chu-so-huu` nằm trong `GIT_WORKFLOW.md` mục 7, `AGENT_PROTOCOL.md` (dòng ~262),
  `TSUMIND_MIGRATION.md` D-19 + bảng bước 2, `scripts/check-standards.sh` (thông báo 5c), `scripts/test-check-codeowners.sh`,
  cổng bảo vệ bản quyền (danh sách tên trong phiếu DUY1). Mọi repo `tsumind-org` có CODEOWNERS/ruleset trỏ team này.
- Tên kiểu tiếng Việt bỏ dấu (`chu-so-huu`) khó đọc với người ngoài, không theo quy ước GitHub phổ biến, lệch với tên
  sản phẩm tiếng Anh/thương hiệu (`tsumind`, `tsutmylink`...).

## 2. Đề xuất

1. **Nguyên tắc mới** (đề xuất `NAMING_CONVENTION.md` mục mới + nhắc trong `AGENT_PROTOCOL.md`): tên kỹ thuật hiển thị ra
   ngoài (team, GitHub Environment, ruleset, nhãn, workflow job id, tài nguyên đám mây, định danh gói) `MUST` là tiếng Anh,
   `kebab-case`, theo quy ước phổ biến của nền tảng, gắn tên sản phẩm khi phạm vi là một sản phẩm:
   - team: `maintainers` (cả org), `<san-pham>-maintainers`, `security`, `release-managers`; KHÔNG `chu-so-huu`, `nguoi-duyet`.
   - ruleset: `main-protection`, `release-tags`; Environment: `production`, `staging`.
   - Văn bản/tài liệu/giao diện tiếng Việt giữ nguyên (đối tượng người đọc), chỉ áp cho **định danh**.
   - Agent `MUST NOT` tự đặt định danh mới bằng tiếng Việt bỏ dấu; gặp tên cũ thì ghi phiếu, không tự đổi tên dùng chung.
2. **Đổi team toàn hệ**: `@tsumind-org/chu-so-huu` → `@tsumind-org/maintainers`. Quy trình gợi ý (vì CODEOWNERS/ruleset/
   cổng bản quyền dùng tên): tạo team mới cùng thành viên + quyền → thêm cả hai tên vào danh sách chấp nhận của cổng 5c và
   cổng bản quyền → đổi CODEOWNERS/ruleset từng repo → gỡ team cũ khi `codeowners/errors` mọi repo sạch. (Đổi tên slug
   trực tiếp cũng được nhưng CODEOWNERS trỏ slug cũ sẽ báo lỗi im lặng tới khi sửa.)
3. Cập nhật thông báo `check-standards.sh` 5c + `test-check-codeowners.sh` theo tên mới; cân nhắc cổng cảnh báo định danh
   tiếng Việt bỏ dấu trong CODEOWNERS/ruleset/team (mức LƯU Ý).
4. Rà soát tên ruleset hiện có (`main-bao-ve` ở nhiều repo, gồm tsulink, tsutmylink) → `main-protection` cùng đợt.

## 3. Đã làm ở tsutmylink (mẫu tham khảo)

- Org `TsuTmyLINK` (repo `TsuTmyLINK/tsutmylink`, không thuộc `tsumind-org`): tạo team `@TsuTmyLINK/tsutmylink-maintainers`
  (chỉ `tsumind-tsudev`, quyền `maintain`); CODEOWNERS sẽ trỏ team này trong PR kế (cổng 5c ĐẠT).
- Ruleset repo `main-bao-ve` sẽ đổi tên thành `main-protection` sau khi phiếu này được chốt (để đồng bộ toàn hệ).

## 4. Cần phiên điều phối

- Chốt nguyên tắc mục 2.1 (phiên bản bộ quy ước mới), quyết đổi team toàn hệ (2.2) và lịch đổi; phát hành để mọi repo sync.
