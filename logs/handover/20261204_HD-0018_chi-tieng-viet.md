# PHIẾU HD-0018 - Sản phẩm chỉ tiếng Việt, tốc độ xây dựng là tiêu chí ưu tiên (ADR-0021)

- **Mã phiếu**: HD-0018
- **Từ**: chủ dự án (phiên điều phối 04/12/2026) - **Đến**: tsumind-standards + mọi repo đang có vi/en (phiếu con)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: MỞ (phần bộ quy ước XONG ở `13.37.0`; chờ phiếu con)
- **Ưu tiên / hạn**: cao ở bộ quy ước; repo con làm ở lần phát hành kế
- **AKB**: decision (ghi khi đóng phiên)

## 1. Bối cảnh

Chủ dự án yêu cầu: mọi lập trình viên/agent ưu tiên hoàn thiện một ngôn ngữ duy nhất là tiếng Việt; khi sản phẩm phát hành thương mại và có
người dùng ổn định thì agent gợi ý kế hoạch thêm ngôn ngữ; bộ quy ước đặt tốc độ xây dựng/phát triển/build/chạy lệnh làm tiêu chí ưu tiên.
Chủ dự án chốt 3 lựa chọn theo đề xuất: (1) bản đã phát hành gỡ EN dần ở lần phát hành kế; (2) giữ một tệp chuỗi `vi`; (3) tốc độ chỉ cắt
lãng phí, không vượt cổng bảo mật/test/nghiệm thu.

## 2. Việc

- [x] ADR-0021; `PRODUCT_POLICY.md` v6.0.0 (mục 1, 4.1, 5.1, 8); `AGENT_PROTOCOL.md` v2.27.0 mục 6.5 điểm 1 + 5; ADR-0009 mục 2.2;
      `APPLE_CICD.md`; `NAMING_CONVENTION.md` v1.7.0; `AGENTS.md`; `00-INDEX.md`. Phát hành `13.37.0`.
- [x] Phiếu con (quét 04/12/2026 thấy tệp dịch/mã đa ngôn ngữ): `tsudev` (website chính), `app-la-ban`, `lotus-share` (fork), `qulythuchi`,
      `sound-db`, `tsucontact`, `tsucwico`, `tsudisk`, `tsufiles` (fork), `tsuguard`, `tsuscan`, `tsuswico`, `tsutmylink`, `tsutramon` (fork),
      `tsudev-ui-flutter` (thư viện).
- [ ] 👤 Chủ dự án thêm vào `~/.claude/CLAUDE.md` (agent không tự sửa tệp đó) - đoạn đề xuất ở mục 3.
- Không gửi: `ubnd*`, `wedding-sumy`, `tsu2015` (dự án của khách/tài khoản khác - theo yêu cầu riêng của khách, ADR-0003 tầng 2).

## 3. Đoạn đề xuất cho `~/.claude/CLAUDE.md`

```
## 🇻🇳 Sản phẩm chỉ tiếng Việt + tốc độ xây dựng (từ 04/12/2026, ADR-0021, bộ quy ước v13.37.0)

- Mọi sản phẩm chỉ làm **tiếng Việt** (một tệp chuỗi `vi`, không dò ngôn ngữ hệ thống, không `hreflang`); bản đã phát hành có vi/en gỡ EN
  ở lần phát hành kế (fork giữ bản dịch upstream). Đủ ngưỡng người dùng (ADR-0021 mục 3.3) ⇒ agent gợi ý Phase `⏰ Thêm ngôn ngữ`.
- Tiêu chí chọn phương án: bảo mật > đúng đắn > **tốc độ xây dựng** > bền vững > hiệu năng > chi phí 0 > đơn giản. Tốc độ chỉ cắt lãng phí
  (cache, build tăng dần, song song, bỏ việc thừa) - KHÔNG bỏ cổng bảo mật, test, ký, tiêu chí nghiệm thu.
```

## 4. Bài học rút ra

- Không telemetry (ADR-0008) thì "người dùng ổn định" phải đo bằng số liệu cửa hàng/Releases - ngưỡng ghi bằng số để agent tự kiểm được.

## 5. Kết quả

- Bộ quy ước: nhánh `feat/adr-0021-chi-tieng-viet`, `13.37.0`. Phiếu con: chờ từng repo điền.
