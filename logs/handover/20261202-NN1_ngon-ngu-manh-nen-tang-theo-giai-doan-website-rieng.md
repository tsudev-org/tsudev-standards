# PHIẾU - NN1: ngôn ngữ mạnh + kiến trúc bảo mật + nền tảng theo giai đoạn + website sản phẩm riêng

- **Mã phiếu**: 20261202-NN1 - **Từ**: chủ dự án (yêu cầu trực tiếp, 02/12/2026) - **Đến**: phiên điều phối (bộ quy ước)
- **Trạng thái**: XONG phần điều phối (02/12/2026) - còn theo dõi repo con qua `logs/NN1_TRACKER.md`

## 1. Yêu cầu (tóm tắt)

1. Mọi dự án TsuMIND dùng **ngôn ngữ lập trình mạnh phù hợp định hướng** của phần mềm/công cụ/app; kiến trúc bảo mật
   để hệ thống vững trước tấn công mạng hiện tại và tương lai.
2. Xây theo **giai đoạn nền tảng**: Web / Windows / Android trước → Linux → macOS / iOS sau cùng; app điện thoại Android
   trước iOS; phần mềm máy tính Windows trước Linux/macOS - tránh làm đại trà.
3. Mỗi dự án có **website sản phẩm riêng**, bố cục chuyên nghiệp, **không trùng lặp** giữa các sản phẩm.
4. Mọi cái hay trong quá trình làm được **ghi nhận** để agent mọi dự án tuân thủ.

## 2. Đã làm (bộ quy ước `v11.0.0`)

| Yêu cầu | Nơi ghi |
| --- | --- |
| 1 | `LANGUAGE_SELECTION.md` v3.0.0 mục 5.2; `PRODUCT_POLICY.md` mục 6 trỏ tới |
| 2 | `LANGUAGE_SELECTION.md` mục 5.3; `PRODUCT_POLICY.md` v4.0.0 mục 2, 2.1 (iOS GĐ3 - thay yêu cầu "iOS song song Android") |
| 3 | `PRODUCT_POLICY.md` mục 5.1 |
| 4 | `KNOWLEDGE_BASE.md` v1.1.0 mục 7 ("nâng thành quy ước") |
| Áp ngay mọi phiên | `~/.claude/CLAUDE.md` khối "🏗️ Ngôn ngữ mạnh, nền tảng theo giai đoạn, website riêng" |

## 3. Việc tiếp (phiên điều phối, ngữ cảnh mới - gõ "tiếp NN1")

- Phát phiếu con `20261202-NN1_*` cho repo sản phẩm: sync `v11.0.0`, khai "Nền tảng theo giai đoạn" + "Website sản phẩm"
  trong `docs/ARCHITECTURE.md`, 2 dòng `AGENTS.md` B.1, bật cảnh báo = lỗi/`strict` nếu chưa (PR riêng).
- Lập `logs/NN1_TRACKER.md`: repo × (loại, GĐ hiện tại, website, kiểu hero/bố cục) - đối chiếu không trùng bố cục.

## 4. Kết quả

- PR #153 merge `de28a4d`, Release `v11.0.0` (02/12/2026). Phiếu con ĐÃ PHÁT 23 repo (02/12/2026) + `logs/NN1_TRACKER.md`; đã nhắn các phiên đang chạy.
