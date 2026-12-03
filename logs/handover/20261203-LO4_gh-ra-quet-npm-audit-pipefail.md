# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - LO4: `gh-ra-quet.sh --sau` dừng ở bước npm audit khi repo CÓ lỗ hổng

- **Mã phiếu**: 20261203-LO4 (`LO`)
- **Từ**: `tsumind-org/tsumind` (`~/projects/tsudev`, phiên RQ1) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 03/12/2026
- **Trạng thái**: ĐÃ XỬ LÝ (chờ gộp `v13.2.1`)
- **Ưu tiên / hạn**: cao - mọi repo đang chạy RQ1 mục 1 với script này; repo có lỗ hổng npm là repo cần số đo nhất
- **AKB**: không

## 1. Bối cảnh

Chạy `scripts/gh-ra-quet.sh --sau tsumind-org/tsumind` (bản `main` của bộ quy ước, 03/12/2026) trong repo có `npm audit` khác 0.

## 2. Hiện tượng

```text
npm audit (.): 18
0 lỗ hổng
.../scripts/gh-ra-quet.sh: line 123: 18
0: arithmetic syntax error in expression (error token is "0")
```

Script dừng ngay ở đó (lỗi số học trong `$((...))` thoát cả script dù `set -e` không bật) ⇒ KHÔNG chạy gitleaks, tsuguard, và
không in phần tóm tắt/vi phạm. Với `--tom-tat` thì dòng TSV không được in.

## 3. Nguyên nhân

Dòng 122 (và các dòng cargo/flutter cùng khuôn):

```bash
n=$( (cd "$d" && npm audit --json 2>/dev/null) | jq '.metadata.vulnerabilities.total // 0' 2>/dev/null || echo 0)
```

Script bật `set -o pipefail`. `npm audit` thoát 1 khi CÓ lỗ hổng ⇒ cả đường ống "lỗi" dù `jq` đã in số ⇒ `|| echo 0` in thêm
`0` ⇒ `n` thành hai dòng `18\n0`. Repo sạch (thoát 0) không bao giờ gặp, nên thử trên repo sạch không lộ ra.

## 4. Đề xuất

- Bỏ `|| echo 0` khỏi đường ống, lấy giá trị sau: `n=$(... | jq ... 2>/dev/null); n=${n:-0}` và kiểm `[[ $n =~ ^[0-9]+$ ]] || n=0`.
  Áp cho cả nhánh `cargo audit` (cũng thoát khác 0 khi có lỗ hổng) và `flutter pub outdated`.
- Thêm test: chạy hàm `quet_sau` với `npm` giả in JSON có `total: 3` rồi `exit 1` ⇒ kỳ vọng `npm audit (.): 3 lỗ hổng`.

## 5. Bài học rút ra

- `pipefail` + `cmd | jq ... || echo mặc-định` là bẫy với mọi công cụ dùng mã thoát để báo "có phát hiện" (npm/cargo audit,
  gitleaks, grep): giá trị mặc định bị NỐI thêm chứ không thay thế. Lấy mặc định bằng `${n:-0}` sau khi gán.

## 6. Tiêu chí xong

- `gh-ra-quet.sh --sau` trên repo có lỗ hổng npm in đúng một số và chạy tiếp tới gitleaks/tsuguard.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: theo đề xuất mục 4 - hàm `so_nguyen` lấy mặc định SAU khi gán (rỗng/không phải số ⇒ 0) cho npm/cargo/flutter; test `npm` giả thoát 1, `cargo` thoát 1, đầu ra hỏng (mã cũ trượt 7 ca). Bộ quy ước `13.2.1` (Phase VA1, nhánh `va-13-2-1-lo4-ci1c`).
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: sau khi `v13.2.1` phát hành: sync rồi chạy lại `gh-ra-quet.sh --sau tsumind-org/tsumind` để có dòng TSV đủ cột cho mục 7 phiếu RQ1.
