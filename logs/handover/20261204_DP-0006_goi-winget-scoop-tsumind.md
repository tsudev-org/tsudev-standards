# PHIẾU ĐIỀU PHỐI - Gói winget/Scoop tên `tsumind` (Phase TM9b)

- **Mã phiếu**: DP-0006
- **Từ**: tsumind-standards (phiên điều phối, hàng đợi Q10) - **Đến**: 8 repo (phiếu con `DP-0006.<repo>`)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên / hạn**: vừa - soạn trước 18/12/2026
- **AKB**: không

## 1. Bối cảnh

Đo 04/12/2026 (`microsoft/winget-pkgs` và `scoop-bucket` `origin/main`). `tsumind.TmyLINK` (#496348) đã nộp đúng tên mới, không cần phiếu.

| Repo | Hiện trạng | Phiếu |
| --- | --- | --- |
| tsuswico | `tsudev.SWICO` ĐÃ duyệt (bản 26.11.2201, `Publisher: tsudev`) | MỞ |
| tsucwico | `tsudev.cwico` ĐÃ duyệt (bản 26.11.1002, `Publisher: tsudev`) | MỞ |
| tsufiles | `tsudev.Files` chờ duyệt; Scoop chỉ có `tsudev-files` | MỞ |
| tsutramon | `tsudev.TrafficMonitor` chờ duyệt, nhãn `Validation-No-Executables`; Scoop chỉ có `tsudev-trafficmonitor` | MỞ |
| lotus-share | `tsudev.LotusShare` chờ duyệt | MỞ |
| tsucontact | `tsudev.TsuContact` chờ duyệt | MỞ |
| tsudisk | `tsudev.TsuDisk` chờ duyệt với 8 PR cho 8 phiên bản | MỞ |
| scoop-bucket | đo `origin/main` 04/12/2026: thiếu manifest tên mới cho tsufiles và tsutramon; `tsudev-trafficmonitor` còn 8 chỗ và `tsudev-sound-db` còn 1 chỗ tên org cũ | MỞ |

## 2. Việc cần làm (phiên điều phối)

- [x] `PACKAGING.md` v1.5.0 mục 2.3 theo FAQ của winget-pkgs; cấp mã + phát 8 phiếu con
- [ ] Theo dõi ở Q4
- [ ] 👤 G8: chủ dự án duyệt việc sửa/đóng/nộp PR ở `microsoft/winget-pkgs`

## 3. Bằng chứng

- FAQ winget-pkgs "published by a new publisher"; thảo luận winget-pkgs #236595, #316247.

## 4. Bài học rút ra

- `PACKAGING.md` từng ghi winget "không có cơ chế đổi tên"; FAQ chính thức có cách cầu nối. Quy định dựa vào bên thứ ba phải dẫn nguồn và ngày đọc.

## 5. Kết quả

-
