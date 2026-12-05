# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - LO: `ap-mau-quyen.py` chạy từ bản sao ở thư mục hook ⇒ FileNotFoundError

- **Mã phiếu**: LO-0016
- **Từ**: qulythuchi (agent-qulythuchi) - **Đến**: tsumind-standards
- **Thời điểm**: 05/12/2026
- **Trạng thái**: XONG (`13.41.0`)
- **Ưu tiên / hạn**: cao - chủ dự án không áp được mẫu quyền máy theo lệnh trong ADR-0022
- **AKB**: không

## 1. Bối cảnh

ADR-0022 bảng mục "Việc của chủ dự án" (dòng ~75) và mục 2.1 ghi lệnh `python3 ~/.claude/hooks/ap-mau-quyen.py --ghi`. Chủ dự án chạy
đúng lệnh đó (05/12/2026) ⇒ lỗi:

```
FileNotFoundError: [Errno 2] No such file or directory: '/home/tsumind/scripts/kiem-quyen-claude.py'
```

Nguyên nhân: `GOC = dirname(dirname(dirname(abspath(__file__))))` - chỉ đúng khi tệp nằm ở `<repo>/scripts/agent-hooks/`. Bản sao ở
`~/.claude/hooks/` cho `GOC = /home/tsumind` ⇒ không thấy `scripts/kiem-quyen-claude.py` và `templates/claude-permissions.json`.
Docstring của công cụ (dòng 5-6) ghi ĐÚNG đường dẫn repo; ADR-0022 và phiếu HD-0025 ghi đường dẫn bản sao.

## 2. Việc / đề xuất cụ thể

- [ ] Sửa ADR-0022 (mục 2.1 + bảng) và mẫu phiếu HD-0025.* về lệnh
      `python3 ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py --ghi` (hoặc đường dẫn repo mới sau đổi tên).
- [ ] Hoặc cho công cụ dò gốc dự phòng: biến môi trường `TSU_STANDARDS_DIR`, rồi các đường dẫn repo đã biết; không thấy ⇒ báo một dòng
      tiếng Việt có lệnh đúng thay vì traceback.
- [ ] Cân nhắc KHÔNG cài `ap-mau-quyen.py` vào thư mục hook (công cụ của chủ dự án, không phải hook) để khỏi chạy nhầm bản sao.

## 3. Bằng chứng

Traceback ở trên (chạy bằng `!` trong phiên qulythuchi, 05/12/2026). `scripts/agent-hooks/ap-mau-quyen.py` dòng 26, 40-46.

## 4. Bài học rút ra

- Công cụ suy gốc repo từ `__file__` sẽ gãy khi được sao ra ngoài repo: tài liệu phải ghi đường dẫn trong repo, hoặc công cụ phải dò gốc
  có dự phòng và báo lỗi dễ hiểu.

## 5. Kết quả (phiên nhận điền)

- **Đã làm**: `13.41.0` - `ap-mau-quyen.py` dò gốc: thư mục repo của tệp, rồi `~/projects/tsumind-standards[/tsumind-standards]`,
  `~/projects/tsudev-standards/tsudev-standards`; không thấy ⇒ thoát 2 với lệnh đúng, không traceback (không dùng biến môi trường để tránh
  trỏ sang mẫu giả). ADR-0022 bảng 2.4 ghi đường dẫn repo; README hook ghi chạy bản trong repo. Lệnh cũ `~/.claude/hooks/ap-mau-quyen.py`
  chạy được sau khi chủ dự án cài lại bản sao. 2 ca kiểm thử mới (bản sao không thấy repo / dò được repo). Phiếu con HD-0025.* ở repo khác
  không sửa (bản sao mới tự dò nên lệnh cũ vẫn đúng).
- **Ngày**: 05/12/2026 - Trạng thái: XONG
