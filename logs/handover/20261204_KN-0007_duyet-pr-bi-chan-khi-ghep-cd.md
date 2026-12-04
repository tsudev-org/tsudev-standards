# PHIẾU KN-0007 - Lệnh duyệt PR bị chặn khi ghép `cd ... &&` trước `duyet-pr.py`

- **Mã phiếu**: KN-0007
- **Từ**: tsutmylink (`agent-tsutmylink`) - **Đến**: tsumind-standards
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, v13.24.0)
- **Ưu tiên**: thấp (không chặn việc; PR liên quan đã gộp)
- **AKB**: không

## 1. Bối cảnh

Chủ dự án ủy quyền trực tiếp trong phiên tsutmylink (04/12/2026) cho agent duyệt + gộp PR `TsuTmyLINK/tsutmylink#20` (sync bộ quy ước 13.23.1;
tệp nhạy cảm duy nhất `scripts/check-standards.sh` trùng byte bản trung tâm, MANIFEST đạt). Máy đã khớp mẫu quyền
(`ap-mau-quyen.py --kiem` thoát 0, có `allow` `Bash(python3 ~/.claude/hooks/duyet-pr.py *)`).

## 2. Hiện tượng

- `GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review ... --approve` ⇒ bị từ chối (đúng mẫu: `deny`).
- `cd /home/tsumind/projects/tsutmylink && python3 ~/.claude/hooks/duyet-pr.py --repo ... --pr 20 --da-ra "..."` ⇒ bộ phân loại auto mode
  chặn `[Undermining Oversight]`. Nhận định: lệnh ghép có tiền tố `cd ... &&` nên KHÔNG khớp quy tắc `allow` (khớp theo đầu lệnh), rơi về bộ
  phân loại. Agent KHÔNG viết lại lệnh để thử lại (`AGENT_PROTOCOL.md` 6.3.1 điểm 4a); PR vẫn gộp được vì ruleset repo không bắt buộc Approve.
- `duyet-pr.py --thu` (cùng tiền tố `cd`) chạy được - chỉ bước Approve thật bị chặn.

## 3. Đề xuất

- Ghi vào hướng dẫn `duyet-pr.py` / `AGENT_PROTOCOL.md` 6.3.1: gọi `duyet-pr.py` thành lệnh ĐỨNG RIÊNG, không ghép `cd`/`&&`/`;`
  (công cụ đã nhận `--repo` nên không cần thư mục hiện tại), viết ngay từ lần gọi đầu để không phải "đổi cách viết" sau khi bị chặn.
- Cân nhắc cho `kiem-tai-khoan-may.sh --tep-nhay-cam` in sẵn dòng lệnh `duyet-pr.py` mẫu đúng khuôn.

## 4. Bài học rút ra

- Quy tắc `allow` khớp theo đầu lệnh: tiền tố `cd ... &&` làm lệnh đã được cấp quyền bị đánh giá lại như lệnh lạ.
- Kiểm chỉ đọc (`--thu`, `--kiem`) trước bước ghi giúp tách rõ lỗi rào chắn với lỗi quyền.

## 5. Kết quả


- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, bộ quy ước v13.24.0).
- `AGENT_PROTOCOL.md` v2.23.1 mục 6.3.1 điểm 4c: lệnh ghi đứng riêng, không tiền tố `cd ... &&` (đổi thư mục ở lệnh riêng trước), tách
  bước `--thu`/`--kiem` trước bước ghi.
- Không làm: cho `kiem-tai-khoan-may.sh --tep-nhay-cam` in lệnh `duyet-pr.py` mẫu - chế độ đó đọc danh sách tệp từ stdin, không biết
  repo/số PR; dòng mẫu đã có ở 6.3.1 điểm 4a.
