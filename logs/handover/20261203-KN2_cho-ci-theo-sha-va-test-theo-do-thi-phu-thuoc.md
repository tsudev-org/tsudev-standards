# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Chờ CI theo SHA (không theo bảng check của PR) + chạy test theo đồ thị phụ thuộc

- **Mã phiếu**: 20261203-KN2 (`KN` kinh nghiệm)
- **Từ**: `tsumind-org/tsumind` (phiên `tsudev-18`) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 01:45 03/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: vừa - áp dụng được cho mọi repo ngay
- **AKB**: ISS-20261203-0126-1748

## 1. Bối cảnh

PR tsumind-org/tsumind#455 "kẹt CI" vì hai lớp lỗi chồng nhau:

1. **Sự cố GitHub** (02-03/12/2026: `Actions major_outage`, `Webhooks/Pull Requests degraded`). `gh pr checks --watch` đọc bảng
   check của PR (cập nhật qua webhook), nên báo `no checks reported` và thoát ngay mã 1. Trong lúc đó workflow vẫn chạy bình thường.
   Agent dễ đọc nhầm thành "CI không chạy" rồi đi sửa workflow.
2. **Lỗi thật bị che bên dưới**: agent chỉ chạy test theo TÊN tệp. Đổi `packages/ui` làm đỏ test của `apps/frontend-main` (một
   workspace phụ thuộc), và hai workspace phụ thuộc khác chưa hề được chạy.

## 2. Việc / đề xuất cụ thể

- [ ] `AGENT_PROTOCOL.md` 4.3.1 (mục "Chờ"): thay `gh pr checks --watch` bằng cách chờ theo SHA qua Actions API, chạy một lần trong
      tiến trình nền. Khi 10 phút chưa thấy run nào thì tra githubstatus.com trước khi nghi workflow. Có thể đưa
      `tsumind/scripts/cho-ci.sh` vào `.standards/scripts/` (chỉ cần tham số hoá `REPO`), mã thoát 0 xanh / 1 đỏ / 2 hết trần /
      3 sự cố GitHub.
- [ ] `GIT_WORKFLOW.md` (hoặc `TESTING`): trước khi đẩy, `MUST` chạy test theo **đồ thị phụ thuộc** gồm workspace bị chạm, workspace
      phụ thuộc (lan truyền tới hết) và test đọc `.standards/` khi vừa sync. Không chọn theo tên tệp. Gắn vào pre-push. Mẫu:
      `tsumind/scripts/test-cham.js` (npm workspaces). Cargo dùng `cargo test --workspace`, Flutter melos dùng
      `melos run test --diff=origin/main --include-dependents`.
- [ ] Sau mỗi lần sync bộ quy ước có đổi nguyên văn (APP_INTEGRITY/PRODUCT_POLICY): nhắc repo con chạy đủ test trong cùng PR sync.

## 3. Bằng chứng

- PR #455: các commit `fe88b09` (CI đỏ trustData), `1b3389d` (sửa), `f4aa202` (công cụ).
- `gh pr checks 455` → `no checks reported`; cùng lúc `actions/runs?head_sha=` đã có run `completed`.

## 4. Bài học rút ra

- "Không thấy check" khác với "CI không chạy". Phải hỏi nguồn gốc (Actions API theo SHA) và trạng thái nhà cung cấp trước khi sửa.
- Một công cụ chờ tốt phải sinh ra bằng chứng: in tên job đỏ và dòng test hỏng. Như vậy không phải mở log dài, cũng không tốn lượt mô hình.
- Cổng gắn vào hook thì bền hơn quy tắc dựa vào trí nhớ của agent.

## 5. Phương án và lý do (bắt buộc với phiếu XD)

Không áp dụng (phiếu KN).

## 6. Tiêu chí xong

- Bộ quy ước ghi quy tắc + (tuỳ chọn) script dùng chung; phát hành tag; repo con sync.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: ĐÓNG. `AGENT_PROTOCOL.md` v2.13.0 mục 4.3.2 (chờ theo SHA, githubstatus trước); `scripts/ci-cho.sh` dùng chung (gộp `cho-ci.sh` của tsumind: check-run theo SHA, in job đỏ + dòng lỗi, mã thoát 0/1/2/3, REPO tự dò); `GIT_WORKFLOW.md` 4.1 test theo đồ thị phụ thuộc (mẫu `test-cham.js`, `cargo test --workspace`, melos `--include-dependents`) + test đủ sau sync. Bộ quy ước v12.3.0 - repo sync rồi có thể bỏ bản `scripts/cho-ci.sh` riêng.
- **Ngày**: 03/12/2026 (PR v12.3.0, nhánh `ci1-su-co-actions-egress-library`)
- **Ghi chú cho phiên gửi**:
