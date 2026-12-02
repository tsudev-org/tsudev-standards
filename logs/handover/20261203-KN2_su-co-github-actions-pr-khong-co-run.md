# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Sự cố GitHub Actions/Webhooks: PR không có run, ruleset chặn gộp

- **Mã phiếu**: 20261203-KN2
- **Từ**: `tsumind-org/tsufiles` (phiên `agent-tsufiles`) - **Đến**: `tsumind-org/tsumind-standards`
- **Thời điểm**: 01:20 03/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: vừa
- **AKB**: ISS-20261203-0120-a206

## 1. Bối cảnh

03/12/2026 GitHub có sự cố "Incident with Webhooks and Actions" (Actions = major_outage). tsufiles #194, #195 không có
run Actions nào; ruleset bắt buộc check xanh nên không gộp được dù đã approve. Chủ dự án yêu cầu khắc phục triệt để và
đưa cách xử lý vào quy tắc để cả hệ sinh thái không lúng túng lần sau.

## 2. Việc / đề xuất cụ thể

- [ ] Thêm vào `AGENT_PROTOCOL.md` (gần mục 7.1 "Chờ CI") một mục "Sự cố CI": nhận dạng (PR 0 run, run `queued` lâu, run
      `cancelled` do `concurrency`, runner chập chờn, lỗi thật) + quy trình 3 bước + danh sách KHÔNG làm. Bản mẫu:
      tsufiles `docs/vi/SU-CO-CI.md`.
- [ ] Đưa script dùng chung vào `scripts/kich-lai-ci.sh` của bộ quy ước (từ tsufiles `tools/kich-lai-ci.sh`, tham số hoá
      `REPO`, `GH_USER`): kiểm `githubstatus.com` trước (còn sự cố ⇒ chỉ báo, thoát 2), liệt kê PR của agent 0 run Actions
      quá 10 phút (lọc qua REST, KHÔNG qua `--author @me` - chỉ mục tìm kiếm cũng chậm khi sự cố), `--lam` đóng/mở lại +
      kiểm chứng có run trong 3 phút.
- [ ] Ghi rõ trong `GIT_WORKFLOW.md`/`SECURITY_BASELINE.md` 12.4: sự cố CI KHÔNG phải lý do `--admin`, thêm `bypass_actors`,
      tắt check bắt buộc, hay nhờ phiên khác duyệt/gộp hộ.
- [ ] (Tuỳ chọn) Khuyến nghị mỗi repo có "đường nhanh" cho PR chỉ sửa tài liệu/`.standards` vẫn thoả check bắt buộc, để
      hàng đợi sau sự cố tan nhanh (tsufiles Phase CI1).

- [ ] Gộp với phiếu KN3 (tsulink): `gh workflow run <wf> --ref <nhánh>` tạo run NGAY cả khi Actions major_outage. Đã
      kiểm chứng ở tsufiles 03/12 01:30-01:45: script `--lam` chạy tay `ci.yml` + `security.yml`, run gắn SHA đầu nhánh. Đề
      xuất quy tắc: mọi workflow tạo check bắt buộc MUST có `workflow_dispatch:`.
- [ ] Kiểm PR kẹt theo TÊN check bắt buộc (`commits/<sha>/check-runs?check_name=`), không theo `actions/runs?head_sha=` -
      bộ lọc đó trễ đúng lúc sự cố (báo 0 run dù run chạy tay đã tồn tại).

## 3. Bằng chứng

- tsufiles PR #196 (script + quy trình), #194, #195 (PR bị kẹt).
- `gh api repos/tsumind-org/tsufiles/actions/runs?head_sha=<sha>` ⇒ `total_count` 0; `githubstatus.com/api/v2/summary.json`:

```text
Webhooks=degraded_performance; Pull Requests=degraded_performance; Actions=major_outage; sự cố: Incident with Webhooks and Actions
```

## 4. Bài học rút ra

- 0 run sau vài phút ⇒ kiểm githubstatus NGAY, đừng chờ hay đẩy commit liên tục (mỗi lần đẩy chạy lại cả CI và huỷ run
  trước do `concurrency`).
- Đóng/mở lại PR khi GitHub còn sự cố là vô ích; chỉ kích lại sau khi khôi phục.
- Đếm run Actions, không đếm check: ứng dụng ngoài (GitGuardian) vẫn tạo check khi Actions sập.
- Runner tự host không cứu được: vẫn nhận việc qua dịch vụ Actions.

## 5. Phương án và lý do (bắt buộc với phiếu XD)

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| Chờ + kích lại có kiểm chứng (đề xuất) | Không hạ bảo mật, tự động phần lớn | Phải chờ GitHub | tsufiles |
| Bypass ruleset / `--admin` khi sự cố | Gộp ngay | Gộp mã chưa kiểm, hạ tư thế bảo mật | (loại) |
| CI thứ hai / runner tự host | Độc lập phần nào | Tốn công, không thoả check bắt buộc; runner vẫn phụ thuộc Actions | (loại) |

## 6. Tiêu chí xong

- Quy tắc + script chung có trong bộ quy ước; repo khác sync là dùng được.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: ĐÓNG. Quy trình "sự cố CI" ⇒ `GIT_WORKFLOW.md` 4.6 (nhận dạng, `workflow_dispatch` bắt buộc, "đường nhanh" khuyến nghị) + mục 6 + `SECURITY_BASELINE.md` 12.4 (cấm `--admin`/`bypass_actors`/nới ruleset/nhờ duyệt hộ). Script gộp thành `scripts/ci-cho.sh` (`--tat-ca` thay `kich-lai-ci.sh`; đếm check-run app `github-actions` theo SHA; dispatch thay đóng/mở PR - đóng/mở KHÔNG đưa vào vì cũng qua hàng đợi sự kiện). Giới hạn: một workflow đã chạy, workflow kia chưa ⇒ chưa tự kích (đặt `CI_CHO_WORKFLOWS`). Bộ quy ước v12.3.0.
- **Ngày**: 03/12/2026 (PR v12.3.0, nhánh `ci1-su-co-actions-egress-library`)
- **Ghi chú cho phiên gửi**:
