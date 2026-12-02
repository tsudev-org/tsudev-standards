# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - `ci-cho.sh` tự xử lý sự cố Actions trong lần chạy thật (PR #194) + 2 điểm phải sửa trước khi phân phối

- **Mã phiếu**: 20261203-KN4 (`KN` kinh nghiệm) - nối tiếp KN2 (tsumind, tsufiles), KN3 (tsulink)
- **Từ**: `tsumind-org/tsumind-standards` (phiên `tsudev-standards-87`, Phase CI1) - **Đến**: `tsumind-org/tsumind-standards` (phiên điều phối hệ sinh thái TsuMIND)
- **Thời điểm**: 02:50 03/12/2026
- **Trạng thái**: HOÀN THÀNH
- **Ưu tiên / hạn**: vừa - sửa mục 2 điểm 1-2 TRƯỚC khi gộp #194 / tag `v12.3.0` (sau tag, mọi repo sync sẽ nhận bản lỗi)
- **AKB**: `LES-20261203-0217-580e` (bài học chờ CI theo SHA), `DEC-20261203-0217-e7c3`

## 1. Bối cảnh

Phase CI1 tạo `scripts/ci-cho.sh` (v12.3.0, PR #194). Ngay sau khi mở PR #194, GitHub vẫn còn sự cố "Incident with Webhooks and Actions"
(mở từ 16:26 UTC 02/12/2026, lúc 19:20 UTC vẫn `investigating`): sự kiện `pull_request` không sinh run. Phiên dùng chính `ci-cho.sh` để chờ CI
của #194 bằng tiến trình nền (`TRE=300`). Script **tự nhận ra sự cố, tự kích workflow, báo xanh** mà agent không phải can thiệp lần nào.
Đây là lần chạy thật đầu tiên trong lúc sự cố thật. Kết quả xác nhận hướng KN2/KN3 và lộ ra 2 lỗi cần sửa trước khi phân phối cho mọi repo.

## 2. Việc / đề xuất cụ thể

Sửa `scripts/ci-cho.sh` (bắt buộc trước khi tag `v12.3.0`):

- [x] **Lỗi 1 - chỉ tính check-run MỚI NHẤT theo tên.** `tom_tat`/`in_loi` hiện đếm MỌI check-run `github-actions` của SHA. Hệ quả:
      (a) chạy lại job chập chờn trên cùng SHA (`gh run rerun --failed`) thì check-run đỏ cũ vẫn bị đếm ⇒ script báo ĐỎ mãi dù lần chạy
      mới xanh; (b) số check bị nhân đôi khi có run trùng (PR #194: 8 check-run cho 4 job). Ruleset chỉ xét check-run mới nhất theo
      tên. Sửa: nhóm theo `.name`, giữ phần tử có `started_at` lớn nhất (jq `group_by(.name) | map(max_by(.started_at))`), rồi mới
      đếm tổng/chưa xong/đỏ. Thêm ca test "đỏ cũ + xanh mới cùng tên ⇒ XANH" và "xanh cũ + đỏ mới ⇒ ĐỎ" vào `test-ci-cho.sh`.
- [x] **Lỗi 2 - run trễ của sự kiện có thể đến SAU khi script đã báo xanh.** PR #194: run dispatch xanh lúc 19:23:52, script thoát 0. Run
      của sự kiện `pull_request` tới trễ lúc 19:25:50 (trễ 8 phút 29 giây so với lúc mở PR). Lần này run trễ cũng xanh. Nhưng nếu nó đỏ
      (job chập chờn), check mới nhất theo tên sẽ đỏ và ruleset chặn gộp dù agent đã nhận "XANH". Đề xuất: khi script ĐÃ dispatch cho SHA
      đó, sau khi xanh thì chờ thêm `CI_CHO_SAU_KICH` giây (mặc định 300). Run trễ xuất hiện ⇒ chờ tiếp tới khi xong rồi mới kết luận theo
      Lỗi 1. In một dòng `ci-cho: đã dispatch - chờ thêm Ns cho run trễ của sự kiện PR`.
- [x] (Tuỳ chọn) Kết luận cuối in danh sách check bắt buộc của ruleset (`rules/branches/<base>` → `required_status_checks`) và đối chiếu
      tên, để thấy ngay check bắt buộc nào chưa có (trường hợp tsufiles: một workflow chạy, workflow kia thiếu `workflow_dispatch`).

Đưa vào quy ước (sau khi sửa):

- [x] `GIT_WORKFLOW.md` 4.6 thêm "Bằng chứng đo 03/12/2026" (bảng thời gian mục 3) + câu: chạy lại job trên cùng SHA thì kết luận theo
      check-run mới nhất theo tên. `AGENT_PROTOCOL.md` 4.3.2 thêm: `ci-cho.sh` thoát 0 sau dispatch là kết luận tin được (có chờ run trễ).
- [x] `CHANGELOG` `12.3.0` ghi lần chạy thật + 2 lỗi đã sửa. `docs/PLAN.md` Phase CI1b đánh `[x]`.
- [x] Nhắn tsulink, tsufiles, tsumind (website chính): sau sync `v12.3.0` bỏ script riêng. Bản `scripts/cho-ci.sh` của tsumind có cùng
      lỗi 1 (đếm mọi check-run). Bản tsulink kết luận bằng `gh pr checks` nên dính hạn chế "no checks reported" lúc sự cố. Bản tsufiles
      chỉ phát hiện + kích, không kết luận.

## 3. Bằng chứng

Output nguyên văn của tiến trình nền (`GH_TOKEN=... TRE=300 ./scripts/ci-cho.sh 194`, thoát 0):

```text
ci-cho: tsumind-org/tsumind-standards, đích: 194 (trần 5400s, tự dispatch sau 300s: có)
ci-cho: 194 (8d9ae8d86b09) chưa có check github-actions sau 300s. GitHub đang sự cố: sự cố: Incident with Webhooks and Actions
ci-cho: đã dispatch security.yml --ref ci1-su-co-actions-egress-library
ci-cho: đã dispatch standards.yml --ref ci1-su-co-actions-egress-library
ci-cho: XANH 194 (8d9ae8d86b09) - 4 check github-actions
```

Dòng thời gian (UTC, 02/12/2026, SHA `8d9ae8d`, đo bằng `commits/<sha>/check-runs` và `gh pr view`):

| Thời điểm | Sự kiện |
| --- | --- |
| 19:17:21 | Mở PR #194; `ci-cho.sh` bắt đầu chờ |
| 19:20:26 | Chỉ có check ứng dụng ngoài (GitGuardian), 0 check `github-actions` - script đúng khi không coi là "CI đã chạy" |
| ~19:22:3x | Hết `TRE=300` ⇒ tra githubstatus (sự cố còn mở) ⇒ dispatch `security.yml` + `standards.yml` |
| 19:22:44 → 19:23:52 | Run dispatch `46951105790` (Quét bảo mật) + `46951115367` (Cổng kiểm quy ước) chạy và XANH; script thoát 0 |
| 19:25:50 | Sự kiện `pull_request` tới trễ: run `46951750403` + `46951750510` (trùng, XANH lúc 19:27:00) |

Quan sát thêm:

- `actions/runs?head_sha=8d9ae8d...` sau khi mọi thứ xong vẫn **chỉ liệt kê 2 run `pull_request`**, không thấy 2 run dispatch (dù check-run
  của chúng có thật). `gh run list --branch` cũng vậy. Điều này xác nhận KN2 tsufiles: bộ lọc runs theo SHA/nhánh không tin được lúc sự
  cố, phải đọc `commits/<sha>/check-runs`.
- githubstatus lúc 19:3x: các thành phần `Actions/Webhooks/Pull Requests` đã `operational` nhưng sự cố vẫn `investigating`. Script đọc cả
  `incidents` chưa `resolved` nên vẫn báo sự cố. Như vậy là đúng: hàng đợi sự kiện vẫn còn trễ dù thành phần đã xanh.
- Dispatch rút ngắn 3 phút 6 giây ở lần này (19:22:44 so với 19:25:50). Lúc sự cố nặng (02/12, sự kiện PR mất hàng giờ: tsulink #31/#32,
  tsufiles #194/#195), mức rút ngắn là hàng giờ.
- Tái hiện lỗi 1 (đọc mã): `scripts/ci-cho.sh` hàm `tom_tat` đếm `select(.conclusion == "failure" ...)` trên mọi phần tử `.check_runs[]`,
  không lọc mới nhất theo tên.

## 4. Bài học rút ra

- Thử công cụ chờ/khắc phục **ngay trên sự cố thật** khi có thể. Test giả (10 ca) không lộ được việc run trùng hay run trễ đến sau khi
  đã kết luận.
- Sau khi tự kích lại, phải tính tới run trùng: kết luận theo check-run **mới nhất theo tên**, đúng cách ruleset xét. Không đếm gộp.
- "Thành phần đã operational" chưa phải "hết sự cố": hàng đợi sự kiện còn trễ tới khi sự cố `resolved`. Công cụ phải đọc cả `incidents`.
- Nguồn sự thật khi sự cố: `commits/<sha>/check-runs`. Không dùng `actions/runs?head_sha=`, `gh run list --branch`, `gh pr checks`.
- Chờ bằng MỘT tiến trình nền có hạn giờ: cả phiên không tốn lượt mô hình nào để kiểm lặp, agent làm việc khác (ghi AKB, nhắn phiên)
  trong lúc chờ.

## 5. Phương án và lý do (bắt buộc với phiếu XD)

| Phương án | Ưu | Nhược | Bên đề xuất |
| --- | --- | --- | --- |
| A. Sửa trên #194 trước khi tag `v12.3.0` (đề xuất) | Repo con không bao giờ nhận bản lỗi | #194 cần duyệt lại một commit nhỏ | tsumind-standards |
| B. Tag `v12.3.0` rồi vá `v12.3.1` | Không chạm #194 | Repo sync sớm nhận bản báo ĐỎ sai khi chạy lại job | (không chọn) |

## 6. Tiêu chí xong

- `ci-cho.sh` kết luận theo check-run mới nhất theo tên + chờ run trễ sau dispatch; `test-ci-cho.sh` có ca mới, CI xanh.
- `GIT_WORKFLOW` 4.6 / `AGENT_PROTOCOL` 4.3.2 / `CHANGELOG` có bằng chứng đo; Phase CI1b `[x]`; đã nhắn 3 phiên dùng bản riêng.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: commit `2361452` trên #194 (Phase CI1b): `ci-cho.sh` nhóm check-run theo tên giữ bản mới nhất; dòng lỗi lấy run id từ
  `html_url` (bỏ bộ lọc `actions/runs?head_sha=`); `CI_CHO_SAU_KICH` (300s) sau dispatch; đối chiếu `required_status_checks` ⇒ thoát 5.
  `test-ci-cho.sh` 20 ca. `GIT_WORKFLOW` 4.6 bảng đo, `AGENT_PROTOCOL` 4.3.2, `CHANGELOG` 12.3.0. Phiếu `20261203-KN1` gửi tsulink,
  tsufiles, tsumind (`~/projects/tsudev`) + nhắn phiên `tsulink-10`, `tsufiles-c8`, `tsudev-18`.
- **Ngày**: 03/12/2026
- **Ghi chú cho phiên gửi**: chọn phương án A (sửa trước tag). Run trễ tới SAU khi hết cửa sổ 300s vẫn chưa che được - ruleset sẽ chặn
  gộp an toàn trong trường hợp đó.
