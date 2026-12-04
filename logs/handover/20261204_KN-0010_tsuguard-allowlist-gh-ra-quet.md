# PHIẾU KN-0010 - tsuguard-allowlist-gh-ra-quet

- **Mã phiếu**: KN-0010 (`KN` - kinh nghiệm dùng lại được)
- **Từ**: `tsumind-org/tsuscan` (phiên `tsuscan-d3`) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 04/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ
- **Ưu tiên / hạn**: thấp - cải tiến công cụ RQ1
- **AKB**: `tsuscan#LES-20261204-0839-cfd6`

## 1. Bối cảnh

Khi xử lý RQ1 ở tsuscan, `gh-ra-quet.sh --sau` báo `tsuguard scan --history --all: 7 phát hiện` và xếp vào "HARD STOP 4(c)", trong khi
gitleaks báo 0. Nguyên nhân: tsuguard **không đọc** allowlist trong `.gitleaks.toml` (chỉ đọc `.gitleaksignore` + `.tsuguard.toml`).
Cả 7 đều là dương tính giả đã có ngoại lệ gitleaks được duyệt từ 19/11/2026: khoá vector conformance công khai, macro `#define` trong
`sqlite3ext.h` chép nguyên bản, mật khẩu mẫu trong ví dụ.

## 2. Đề xuất

1. `scripts/gh-ra-quet.sh`: ngoài con số, in `rule` + `path` + `line` + `commit` của từng phát hiện tsuguard (lọc JSON, KHÔNG in
   `masked`/`context`), để repo phân biệt dương tính giả mà không phải tự viết bộ lọc.
2. `SECURITY_BASELINE.md` (hoặc mục RQ1): repo có `[[allowlists]]` trong `.gitleaks.toml` thì `MUST` khai `.tsuguard.toml` tương ứng:
   `[[allow]] rule = "..." path = '''^...$''' reason = "..."`. **Không** dùng `fingerprint`, vì vân tay là HMAC theo khoá của từng máy nên
   máy khác và CI không khớp.
3. (Tuỳ chọn, gửi tsuguard) cho tsuguard đọc `[[allowlists]].paths` của `.gitleaks.toml` (repo chỉ được siết, theo ADR-0007 tsuguard).

## 3. Bằng chứng

- tsuscan PR #19 (`98deb30`): `.tsuguard.toml`; trước 7 → sau 0; `docs/THREAT_MODEL.md` mục 4.8.
- Cách xem không lộ giá trị: `tsuguard scan --history --all --json` rồi chỉ giữ các khoá `rule, path, line, commit` từ `.report.findings`.

## 4. Bài học rút ra

- Hai máy quét bí mật dùng chung một repo phải có allowlist khớp nhau. Nếu không, máy quét thứ hai báo động giả và dễ đẩy agent tới
  HARD STOP không cần thiết.

## 5. Kết quả (phiên nhận điền)

- 04/12/2026 (bộ quy ước `13.25.1`): đề xuất 1 ⇒ `scripts/gh-ra-quet.sh --sau` in `luật  tệp:dòng  commit[12]` của từng phát hiện tsuguard
  (tối đa 50 dòng, không in `masked`/`context`) + GỢI Ý khi `.gitleaks.toml` có allowlist mà thiếu `.tsuguard.toml`; test 22 ⇒ 25 ca.
  Đề xuất 2 ⇒ `SECURITY_BASELINE.md` v3.14.3 mục 4.5 điểm 5 (`MUST` khai `.tsuguard.toml` cùng PR, cấm dùng `fingerprint`).
  Đề xuất 3 (tsuguard đọc `[[allowlists]].paths`) thuộc repo tsuguard - không phát phiếu riêng (tuỳ chọn; tsuguard tự cân theo ADR-0007 của họ).
