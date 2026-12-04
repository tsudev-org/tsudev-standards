# PHIẾU LO-0002 - `ci-cho.sh` báo XANH sớm khi một workflow chưa đăng ký check-run

- **Mã phiếu**: LO-0002
- **Từ**: tsulink (phiên `tsulink-02`) - **Đến**: tsumind-standards (`scripts/ci-cho.sh`)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, v13.24.1)
- **Ưu tiên / hạn**: cao - agent tin "XANH" rồi đưa lệnh gộp, ruleset chặn (không hại dữ liệu, nhưng dễ dụ dùng `--admin`)
- **AKB**: không

## 1. Bối cảnh

tsulink PR #37, SHA `b1dc35017701`, đẩy commit merge lúc ~01:10Z 04/12/2026. `ci-cho.sh 37` (bản v13.23.1) thoát 0 với
`XANH 37 - 3 check github-actions` trong khi workflow `CI` (10 job) CHƯA tạo check-run nào: chỉ 3 job `Analyze (*)` của workflow CodeQL
(cũng app `github-actions`) đã xong. Chạy lại `ci-cho.sh 37` ⇒ thấy đủ 13 check (1 đỏ do tải NDK hỏng).

## 2. Việc / đề xuất cụ thể

- [ ] Điều kiện XANH (`tong > 0 && chua == 0`, khoảng dòng 180) chỉ nhìn check-run ĐÃ có - workflow chậm xếp hàng bị bỏ qua.
- [ ] Đề xuất: trước khi kết luận, so thêm (a) danh sách `actions/runs?head_sha=<sha>` (bỏ qua nếu sự cố - đã có ghi chú vì sao không
      dùng làm nguồn chính) xem còn run `queued`/`in_progress`; hoặc (b) workflow có `pull_request` trong `.github/workflows/*` mà chưa
      có check-run nào ⇒ chưa xong; hoặc (c) yêu cầu XANH ổn định qua 2 nhịp liên tiếp và `tong` không tăng; tốt nhất đối chiếu
      `required_status_checks` của ruleset nhánh đích.
- [ ] Thêm test tình huống "một workflow xong, workflow kia chưa có check".

## 3. Bằng chứng

- Log: `ci-cho: XANH 37 (b1dc35017701) - 3 check github-actions` + "LƯU Ý: GitHub vẫn chặn gộp #37 (mergeable_state=blocked)".
  Ngay sau đó `gh pr checks 37`: 5 pass (Analyze ×3, CodeQL, GitGuardian), 10 pending.
- Lần chạy lại: `ĐỎ 37 (b1dc35017701) - 1/13 check hỏng` (APK: `Error on ZipFile unknown archive` khi tải NDK - lỗi tạm thời).

## 4. Bài học rút ra

- "Không còn check nào đang chạy" ≠ "CI xong": phải biết TRƯỚC cần bao nhiêu check (ruleset/required checks hoặc số workflow).
- Dòng "LƯU Ý: GitHub vẫn chặn gộp" là tín hiệu đúng - nên coi đó là "chưa xong" (thoát mã khác 0) thay vì chỉ in lưu ý.

## 5. Phương án và lý do

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Đối chiếu required checks của ruleset | Chính xác theo điều kiện gộp | Cần quyền đọc ruleset | tsulink |
| XANH ổn định 2 nhịp + `tong` không tăng | Đơn giản | Vẫn sót workflow trễ > 1 nhịp | tsulink |
| `mergeable_state=blocked` ⇒ chờ tiếp (trần) | Bắt đúng ca này | Lẫn với ca thiếu Approve | tsulink |

## 6. Tiêu chí xong

- `ci-cho.sh` không thoát XANH khi còn workflow `pull_request` chưa có check-run cho SHA; có test hồi quy.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: `scripts/ci-cho.sh` gộp cả ba phương án của mục 5: (a) còn workflow run `queued`/`in_progress`/`pending`/`requested` gắn
  SHA ⇒ chưa xong (`actions/runs?head_sha=` chỉ để chặn, lỗi API ⇒ bỏ qua); (b) xanh ổn định 2 nhịp, `tong` không đổi; (c) PR thiếu check
  bắt buộc của ruleset nhánh đích ⇒ chờ thêm tới `TRE` rồi mới thoát 5. Thêm kiểm `HAN_CHO`/`TRE`/`CI_CHO_SAU_KICH` là số nguyên.
  Test hồi quy `scripts/test-ci-cho.sh` 33 ca (ca đúng tình huống tsulink #37: 2 check CodeQL xanh + run CI `queued` ⇒ không XANH).
  Giữ `mergeable_state=blocked` là LƯU Ý mã 0: lẫn với ca thiếu Approve (bước tiếp theo bình thường của luồng duyệt).
- **Ngày**: 04/12/2026 (bộ quy ước v13.24.1).
- **Ghi chú cho phiên gửi**: đồng bộ bộ quy ước ≥ 13.24.1 để `.standards/scripts/ci-cho.sh` có bản sửa. Bản cũ vẫn có thể báo XANH sớm -
  trước khi gộp, đối chiếu `gh pr checks <n>`.
