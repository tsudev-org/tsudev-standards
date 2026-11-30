# Tiến độ B11 toàn hệ (phiên điều phối, cập nhật 30/11/2026 22:20) - MỞ

Công cụ: `scripts/b11/` (đã commit, xem `docs/TSUMIND_MIGRATION.md` mục 0.6.1).

## Phát hiện
1. `sync-standards.sh` cũ ở repo con GÃY sau đổi tên repo (tìm `tsudev-standards-*`): mồi bằng
   `git -C <standards> show v10.7.0:scripts/sync-standards.sh > scripts/sync-standards.sh` rồi chạy hai lượt.
2. Kiểm thực tế (tsudisk SBOM v26.11.2702): bản ký trước đổi tên org CHỈ xác minh được với `--repo tsudev-org/<repo>`;
   `--repo tsumind-org/...` lỗi `expected SourceRepositoryOwnerURI`. Sau bước 5 (org trống `tsudev-org`) dùng:
   `gh attestation download <tệp> -R tsumind-org/<repo>` rồi `gh attestation verify <tệp> --bundle sha256:<d>.jsonl -R tsudev-org/<repo>` (đã thử: đạt).
   Workflow: chỉ tên mới. Tài liệu: tên mới + đoạn riêng cho bản cũ neo đúng thẻ (khớp LES qulythuchi 380e). KHÔNG regexp gộp 2 org.
3. `tsumind-org/.github` có SHA `8a393eb` (virustotal.yml) - chỉ đổi org, giữ SHA.

## Trạng thái

| Repo | PR | Trạng thái |
|---|---|---|
| tsucwico, tsudisk, tsutramon, .github, 7 repo TsuGameLabs | #132, #105, #112, #9, game-kit #10 / game #7 / luyen-go-phim #25 / nuicam3d #146 | ĐÃ MERGE |
| sound-db, tsuscan, tsulink, tsumind-ui-flutter | #74, #13, #10, #14 | ĐÃ MERGE (sound-db/tsuscan/lotus-share ghim lại ref cũ - nâng major là B0) |
| tsuswico, tsucontact | #90, #49 | ĐÃ MERGE (phiên repo tự làm) |
| lotus-share | #117 | chờ chạy lại iOS (runner macOS thiếu máy); OSV đỏ sẵn trên main |
| scoop-bucket, homebrew-tap, linux-packages | #38, #16, #35 | đã hoàn `scripts/bao-ve-ban-quyen.mjs`/NOTICE; linux-packages Fedora + Đối chiếu kênh đỏ sẵn trên main |
| tsumind (website/IdP) | #430 | chờ CI |
| app-la-ban (tài khoản `tsumind-tsudev`) | #127 | chờ CI; 17 vi phạm check-standards có sẵn trên main |
| tsuguard | - | commit ở nhánh máy (chưa có remote) |
| tsufiles, qulythuchi | - | phiên repo tự làm (đã nhắn tsufiles-64) |

Việc [OWNER] còn lại: PR riêng đổi URL trong NOTICE / `scripts/bao-ve-ban-quyen.mjs` (cần duyệt); quyết định ISS-20261130-2201-5fe0
(tài khoản `tsudev-tsudev` đã đổi tên thành `tsumind-tsudev`, tên cũ TRỐNG - đề nghị đổi về); bước 5 chỉ sau danh mục mục 0.6.1.
