# Tiến độ B11 toàn hệ (phiên điều phối, cập nhật 01/12/2026) - B11 phần điều phối XONG, còn tsuguard/tsufiles/qulythuchi (phiên repo)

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
| lotus-share | #117 (gộp #118 vá OSV) | ĐÃ MERGE 30/11 16:12 UTC |
| scoop-bucket, homebrew-tap, linux-packages | #38, #16, #35 | ĐÃ MERGE 30/11 |
| tsumind (website/IdP) | #430 | ĐÃ MERGE 30/11 16:28 UTC |
| app-la-ban (tài khoản `tsumind-tsudev`) | #127 | ĐÃ MERGE 30/11 16:09 UTC (17 vi phạm check-standards có sẵn trên main - B0 phiên repo) |
| tsuguard | - | commit ở nhánh máy (chưa có remote) |
| tsufiles, qulythuchi | - | phiên repo tự làm (đã nhắn tsufiles-64) |

Việc [OWNER] còn lại: PR riêng đổi URL trong NOTICE / `scripts/bao-ve-ban-quyen.mjs` (cần duyệt); quyết định ISS-20261130-2201-5fe0
(tài khoản `tsudev-tsudev` đã đổi tên thành `tsumind-tsudev`; 22:55 chủ dự án giữ tên bằng tài khoản thứ hai - xử lý tiếp ở D-19/ACC1);
duyệt 3 PR CODEOWNERS (tsumind#431, lotus-share#119, tsumind-standards#112); bước 5 chỉ sau danh mục mục 0.6.1.

## Dọn worktree (01/12/2026)

- Đã gỡ `~/projects/.wt-b11/{tsudev,homebrew-tap,co-tsutramon}` (nhánh đã đẩy hết, PR đã merge; tsutramon#113 CODEOWNERS đã merge).
- Còn giữ tới khi PR CODEOWNERS merge (cần [OWNER] duyệt): `co-lotus-share` (lotus-share#119), `co-tsumind-standards`
  (tsumind-standards#112), `tsumind-codeowners` (tsumind#431). Gỡ: `git -C ~/projects/<repo> worktree remove ~/projects/.wt-b11/<thư mục>`.
