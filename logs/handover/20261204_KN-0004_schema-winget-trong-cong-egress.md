# PHIẾU KN-0004 - Cổng egress (5f) chặn dòng khai `$schema` của manifest winget

- **Mã phiếu**: KN-0004
- **Từ**: phiên tsutmylink (`agent-tsutmylink`, P8 M8), 04/12/2026 - **Đến**: tsumind-standards (phiên điều phối)
- **Trạng thái**: ĐÃ XỬ LÝ (04/12/2026, bộ quy ước `13.23.1`)
- **Ưu tiên / hạn**: thấp - không chặn phát hành; mọi repo tự sinh manifest winget gặp lại
- **AKB**: `LES-20261204-0208-c3bf` (tsutmylink)

## 1. Bối cảnh

`winget validate` (winget 1.30) cảnh báo `Schema header not found` khi tệp manifest thiếu dòng đầu
`# yaml-language-server: $schema=https://aka.ms/winget-manifest.<ManifestType>.<ManifestVersion>.schema.json` (dòng winget-pkgs và
komac/wingetcreate đều ghi). Bộ sinh của tsutmylink (`packaging/tools/sinh_manifest.py`) ghi dòng này trong chuỗi Python ⇒
`check-network-egress.sh` TRƯỢT: `máy chủ 'aka.ms' ngoài network-egress.json (E1-E5)`. URL chỉ là chú thích lược đồ trong YAML, app không
gọi mạng tới đó. Danh sách máy chủ schema được miễn (dòng ~119: `www.w3.org`, `json-schema.org`, `schemas.microsoft.com`...) chưa có
schema winget. Agent bị bộ phân loại chặn khi tự thêm tệp vào `scan_exclude` (đúng: nới cổng là việc của chủ dự án/bộ quy ước).

## 2. Việc cần làm

- [x] Xem xét miễn đúng mẫu schema winget trong `check-network-egress.sh` - đề xuất khớp theo ĐƯỜNG DẪN, không miễn cả `aka.ms` (bộ chuyển
      hướng chung): `https://aka.ms/winget-manifest.*.schema.json`. Hoặc hướng dẫn khác nếu bộ quy ước có cách tốt hơn.
- [x] Phát hành bộ quy ước + báo phiên tsutmylink; tsutmylink sync rồi bật lại dòng `$schema` (chỗ đã ghi chú trong `sinh_manifest.py`).

## 3. Bằng chứng

- tsutmylink PR #19, run CI job "Quy ước" 04/12/2026: 2 vi phạm `sinh_manifest.py:75`, `test_sinh_manifest.py:76` (`aka.ms`).
- Cách tạm ở tsutmylink: không ghi dòng `$schema` (validate vẫn ĐẠT, còn 4 cảnh báo); khi nộp winget-pkgs thêm dòng này vào bản nộp.

## 4. Bài học rút ra

- Manifest winget tự sinh cần dòng `$schema` đầu tệp và `Moniker` chỉ ở `defaultLocale`; test YAML tự viết không bắt được - phải chạy
  `winget validate` thật (từ WSL qua `powershell.exe`).
- Danh sách miễn schema của cổng egress nên khớp theo URL đầy đủ khi máy chủ là bộ chuyển hướng chung (`aka.ms`, `bit.ly`...).

## 5. Kết quả

- Làm đúng đề xuất: `NEUTRAL_URL` trong `check-network-egress.sh` khớp URL đầy đủ `https://aka.ms/winget-manifest.<Loai>.<x.y.z>.schema.json`
  (chặn đuôi giả bằng lookahead); máy chủ `aka.ms` KHÔNG vào danh sách miễn. Test 60/60 (thêm 3 ca: đạt, `aka.ms` khác trượt, đuôi giả trượt).
- Phát hành `13.23.1`. tsutmylink: sync `13.23.1` rồi bật lại dòng `$schema` trong `sinh_manifest.py` + test.
