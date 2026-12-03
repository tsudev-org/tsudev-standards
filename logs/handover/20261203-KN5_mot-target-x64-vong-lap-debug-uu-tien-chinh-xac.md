# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Một target Windows x64, ARM64 chỉ khi ngoại lệ, vòng lập trình Debug x64, ưu tiên độ chính xác chuyển đổi

- **Mã phiếu**: 20261203-KN5 (`KN` kinh nghiệm ⇒ chuẩn hoá bộ quy ước)
- **Từ**: `tsumind-org/tsufiles` (phiên NB1R/TG2) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối)
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (bộ quy ước `v13.10.0`, 03/12/2026)
- **Ưu tiên / hạn**: cao - chủ dự án yêu cầu đưa thành quy tắc BẮT BUỘC cho mọi lập trình viên/agent, mọi dự án
- **AKB**: không (sẽ ghi DEC khi bộ quy ước chốt)

## 1. Bối cảnh

Ngày 03/12/2026, chủ dự án chốt cho tsufiles (repo ADR-0010) những điểm dưới đây và yêu cầu chuẩn hoá chúng cho toàn hệ sinh thái
TsuMIND. Mục tiêu là ưu tiên tuyệt đối thời gian xây dựng/phát triển, đồng thời không hạ độ chính xác của sản phẩm.

- Job `build (win-arm64)` tốn 33,9 phút trên mỗi lần gộp `main` nhưng chưa từng ra gói phát hành. Máy Windows 11 ARM vốn đã chạy
  bản x64 qua lớp giả lập Prism.
- Bản ARM64 riêng kéo theo thư viện bên thứ ba không có bản ARM64, phải tự dựng và ghim (rhwp, 7-Zip, DLL menu Explorer). Nó cũng
  nhân đôi công sức kiểm thử.
- Workflow của nền tảng đã dừng (`magick-native-macos.yml`) vẫn phải bảo trì: Dependabot nâng action, va cổng 5g.

## 2. Đề xuất đưa vào bộ quy ước (MUST, áp mọi dự án)

- [x] **Một target phát hành cho máy tính Windows: `x64`** (đề xuất ghi vào `PRODUCT_POLICY.md` mục nền tảng hoặc ADR-0009 phần
      Windows; `LANGUAGE_SELECTION.md` cho từng stack). Bản ARM64 phát hành **chỉ** khi rơi vào ngoại lệ, kèm ADR repo và chủ dự án
      duyệt:
  - (a) có driver chế độ nhân (kernel-mode driver) hoặc driver máy in. Lớp giả lập không chạy driver x64 trên máy ARM
    (Microsoft Learn, *Windows on Arm FAQ*);
  - (b) có thành phần nạp vào tiến trình ARM64 gốc của hệ thống: shell extension Explorer, IME, plugin của ứng dụng ARM64. DLL x64
    không nạp được vào tiến trình ARM64; lối khác là ARM64EC;
  - (c) tải nặng liên tục (xử lý nền dài, video thời gian thực), có số đo hiệu năng và pin của x64 giả lập so với ARM64 gốc cho
    người dùng laptop ARM.

  tsufiles bổ sung (b) sau khi thực tế gặp: bản x64 mất menu chuột phải Explorer trên máy ARM. Đây là đánh đổi phải ghi vào ADR
  khi chọn x64.
- [x] **Kiến trúc/nền tảng phụ trong CI chỉ chạy tay**, qua `workflow_dispatch` có ô chọn, mặc định tắt. Không chạy trên PR hay lần
      gộp `main` khi không ra sản phẩm phát hành. Đề xuất thêm cổng `check-standards.sh`: job `runs-on: *-arm` hoặc `windows-11-arm`
      có trigger `push`/`pull_request` mà không khai ngoại lệ ⇒ TRƯỢT. Mở rộng tinh thần cổng 5g: "không job dài chạy mỗi lần gộp mà
      không ra sản phẩm".
- [x] **Workflow của nền tảng đã dừng: xoá**, không giữ dạng "chỉ chạy tay". Tệp đã dựng nằm trên Release bất biến, ghim SHA-256.
      Ghi lệnh khôi phục `git show <commit>:<đường dẫn>` vào ADR của repo. Mã nền tảng (thư mục `Platform.*`, nhánh script) giữ theo
      ADR-0009.
- [x] **Vòng lập trình hằng ngày: cấu hình Debug, tiến trình x64**, kể cả trên máy Windows ARM. Ghi vào `TESTING_QUALITY.md` hoặc
      mục hướng dẫn phát triển, kèm cách làm theo từng stack:
  - .NET: build Debug không RID (IL trung lập), chạy bằng host x64 `C:\Program Files\dotnet\x64\dotnet.exe <app>.dll`.
    **Không** `-r`/`-a x64` tại chỗ, vì làm lệch `packages.lock.json` với CI `--locked-mode`;
  - Rust/Tauri: phiên điều phối bổ sung (vd. `--target x86_64-pc-windows-msvc` khi cần khớp gói);
  - Flutter: phiên điều phối bổ sung.

  Mỗi repo có `docs/vi/PHAT-TRIEN.md`: vòng lặp nhanh, cách chạy tay kiến trúc phụ, ngoại lệ.
- [x] **Ưu tiên độ chính xác chuyển đổi** cho sản phẩm có chuyển đổi/xuất định dạng (đề xuất `TESTING_QUALITY.md` +
      `PRODUCT_POLICY.md`):
  - giữ đúng chữ, đường kẻ, hình và bố cục như tệp gốc;
  - mọi tối ưu build/gói (trimming, AOT, bỏ engine, đổi thư viện) phải chạy bộ so sánh trước/sau trên tệp mẫu thật. Kết quả đổi ⇒
    không gộp;
  - tinh gọn không được đánh đổi độ chính xác lấy thời gian build.
- [x] **Nguyên tắc tinh gọn (kinh nghiệm phiếu TG1 tsufiles)**:
  - mỗi cặp định dạng chỉ MỘT đường chuyển chính, vì hai engine cho cùng việc cho kết quả khác nhau theo máy;
  - bỏ tính năng ngoài đối tượng mục tiêu của sản phẩm;
  - đo build/CI/gói trước và sau, ghi số vào PLAN;
  - bỏ tính năng người dùng thấy thì phải di trú cài đặt, ghi CHANGELOG và cập nhật website.

## 3. Bằng chứng

- tsufiles `docs/adr/0010-chi-mot-target-windows-x64.md`, `docs/vi/PHAT-TRIEN.md`, `.github/workflows/ci.yml` (input `arm64`, điều
  kiện job `build-arm64`), xoá `.github/workflows/magick-native-macos.yml` - PR nhánh `ci/tg2-mot-target-x64`.
- Số đo 03/12/2026: `build (win-arm64)` 33,9 phút mỗi lần gộp; mọi Release tới `v2.4.1-vn.1` chỉ có `-win-Setup.exe`,
  `-win-Portable.zip`.
- Phiếu tinh gọn: tsufiles `logs/handover/20261126-TG1_ke-hoach-tinh-gon-tsufiles.md`.

## 4. Bài học rút ra

- Đo trước khi giữ một target: job chạy mỗi lần gộp mà không ra gói là thuần chi phí.
- Lớp giả lập x64 trên Windows 11 ARM che được gần hết, trừ driver và thành phần nạp vào tiến trình gốc. Liệt kê các ngoại lệ đó
  thay vì dựng ARM64 "cho chắc".
- Chạy tay một kiến trúc phụ bằng input `workflow_dispatch` của chính `ci.yml` giữ được cache dùng chung (Zig, NuGet), không phải
  nhân đôi workflow.

## 6. Tiêu chí xong

- Bộ quy ước có quy tắc MUST cho các mục ở mục 2, có bản phát hành mới và phiếu con cho mọi repo có bản Windows.
- `check-standards.sh` bắt được job ARM chạy trên PR/`main` mà không khai ngoại lệ.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: ADR-0009 mục 2.2.1 (MUST một target `x64`; ngoại lệ (a)/(b)/(c) + ADR repo + chủ dự án duyệt + dòng `Ngoại lệ ARM64:` trong
  `docs/ARCHITECTURE.md`; THÊM điểm 2: bỏ ARM64 đã phát hành ⇒ bản kê trỏ bản cài ARM64 sang gói x64 để updater không gãy; CI chạy tay
  qua `inputs.arm64` trong chính `ci.yml`; workflow nền tảng đã dừng: XOÁ + lệnh `git show`). Cổng 5j `scripts/check-kien-truc-phu.py`
  (24 ca test, CI): job Windows ARM64 tự chạy mà không khai ngoại lệ ⇒ TRƯỢT, runner ARM khác ⇒ LƯU Ý; hiểu `if:` chạy tay, `needs`,
  ma trận/`runs-on` động theo input. Cổng 5g: workflow macOS chỉ-dispatch ⇒ LƯU Ý "xoá". `TESTING_QUALITY.md` v2.1.0 mục 9 (Debug x64:
  .NET theo đúng đề xuất; Rust/Tauri `--target x86_64-pc-windows-msvc`; Flutter chưa có cờ ổn định khác kiến trúc ⇒ chạy bản gốc máy,
  thử gói x64 của CI trước phát hành), mục 10 độ chính xác, mục 11 tinh gọn; `PRODUCT_POLICY.md` v5.4.0 mục 2 + 2.2; `LANGUAGE_SELECTION.md`
  v4.2.0 5.3 điểm 7; mẫu `docs/templates/PHAT-TRIEN.md`. Phiếu con `20261203-KN5R-<repo>` cho 15 bản sao có bản Windows.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: chạy thử cổng 5j trên bản sao `main` của tsufiles: TRƯỢT ở `windows-arm64-native.yml` (còn trigger
  `pull_request` theo `paths`) - bỏ trigger đó nếu PR `ci/tg2-mot-target-x64` chưa làm. Nếu tsufiles giữ ARM64 cho thành phần (b) sau này,
  khai dòng `Ngoại lệ ARM64:` để cổng đạt.
