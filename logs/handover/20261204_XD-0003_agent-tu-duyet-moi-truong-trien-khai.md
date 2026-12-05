# PHIẾU XD-0003 - Agent tự duyệt Environment triển khai/ký và tự chạy bước ký (mở rộng ADR-0020)

- **Mã phiếu**: XD-0003
- **Từ**: `tsumind-org/linux-packages` (phiên linux-packages, Phase KL) - **Đến**: `tsumind-standards` (phiên điều phối)
- **Thời điểm**: 04/12/2026
- **Trạng thái**: XONG phía bộ quy ước (`13.38.0`); áp máy chờ [OWNER]
- **Ưu tiên / hạn**: **CAO NHẤT - làm trước mọi việc khác trong hàng đợi** (chủ dự án yêu cầu), để mọi phiên trên máy áp dụng ngay
- **AKB**: không

## 1. Bối cảnh

Chủ dự án yêu cầu nguyên văn (04/12/2026, phiên linux-packages): "cập nhật bộ quy ước hoặc bổ sung phiếu bàn giao cho agent của phiên
tương ứng thực hiện cập nhật/chỉnh sửa bộ quy ước nhằm đảm bảo agent trên máy tính này có toàn quyền tự động thực hiện tất cả thao tác mà
không cần tôi phải làm thủ công, đồng thời việc cập nhật bộ quy ước sẽ được ưu tiên thực hiện đầu tiên để mọi agent của tất cả phiên trên
máy tính này có thể thực hiện ngay lập tức mà không cần chờ."

ADR-0020 đã cho agent tự duyệt và gộp mọi PR của máy (làn C). Còn các điểm sau vẫn bắt chủ dự án làm tay. Ví dụ thật hôm nay:

- linux-packages PR #43 (workflow ký tuyên bố liên tục khoá) đã gộp. Lượt `ky-tuyen-bo-lien-tuc-khoa` 47356722974 đứng `waiting` chờ
  duyệt Environment `packages`. API báo `current_user_can_approve: true` cho tài khoản `agent`, nhưng bộ quy ước cấm agent duyệt.
- Cổng `Bảo vệ bản quyền` (`pull_request_target`) không tự chạy lại sau lượt Approve; phải bấm Re-run. Agent đã tự làm được, nhưng chưa
  ghi thành quy tắc nên phiên khác có thể dừng chờ.

## 2. Điểm cần sửa (đề xuất)

1. **ADR mới** (thay ADR-0020 mục 3 "khoá ký nằm sau Environment có người duyệt" và ADR-0003 tầng 0 "required reviewer là chủ dự án"):
   agent được tự duyệt `pending_deployments` của Environment (`packages`, `production`, ...) cho lượt chạy do tài khoản trên máy kích hoạt.
2. **Công cụ tất định `scripts/agent-hooks/duyet-moi-truong.py`** (bản sao chủ dự án cài như `duyet-pr.py`, quy tắc `allow` trong
   `templates/claude-permissions.json`), trượt khi thiếu một rào chắn:
   - lượt chạy trên nhánh mặc định, `head_sha` là commit đã gộp qua PR có Approve; `actor`/`triggering_actor` thuộc `tai-khoan-may.tsv`;
   - tệp workflow của lượt chạy không đổi kể từ commit đã gộp; sự kiện là `push`/`schedule`/`workflow_dispatch` (không `pull_request*`);
   - input của `workflow_dispatch` khớp giá trị đã chốt trong phiếu/STATE (vd. SHA-256 tuyên bố) khi workflow có input;
   - ghi nhật ký `~/.local/share/tsumind/duyet-moi-truong.log` + dòng STATE `Environment <tên>, run <id>, lý do`;
   - lượt do tài khoản ngoài máy kích hoạt ⇒ thoát 4, báo chủ dự án ngay (như ADR-0020 2.3.1).
3. **Sửa `templates/lien-tuc-khoa/README.md`** mục "Cấm" + bước 3, và mẫu `ky-tuyen-bo-tauri.yml`: agent được tự kích hoạt và tự duyệt
   lượt ký trong CI qua công cụ trên. Giữ nguyên: agent không chạm khoá riêng, không tạo/xoay khoá; minisign khoá ngoại tuyến vẫn là việc
   chủ dự án (máy agent không có khoá).
4. **`AGENT_PROTOCOL.md` 6.3.1**: required check `pull_request_target` (cổng bản quyền) sau khi người duyệt Approve ⇒ agent tự
   `gh run rerun` (hoặc gắn nhãn) rồi gộp, không dừng chờ.
5. **Rà mọi phiếu/mẫu/AGENTS.md còn câu "chủ dự án duyệt Environment", "PR riêng, chủ dự án duyệt", "bước ký chờ chủ dự án"** (DP-0005,
   DUY1R, ADR-0003, SECURITY_BASELINE 12.6...) và đổi sang làn C / công cụ mới; phát hành phiên bản bộ quy ước + nhắn mọi phiên sync.
6. **Liệt kê việc KHÔNG tự động hoá được** để không phiên nào dừng mơ hồ: tạo/xoay token nền tảng (`tsu-kv dat-khoa`), khoá ký ngoại
   tuyến, biểu mẫu cửa hàng cần người đăng nhập, 2FA/thanh toán, cài lại bản sao công cụ và áp mẫu quyền (ADR-0020 2.5). Mỗi việc kèm
   lệnh một dòng để chủ dự án chạy.

## 3. Rủi ro phải ghi trong ADR (SECURITY_BASELINE 12.4 - thay đổi NỚI bảo mật)

Environment có người duyệt đang là lớp người duy nhất trước khoá ký phát hành (khoá kho GPG, updater, deploy production). Bỏ lớp này thì
agent bị chèn lệnh có thể gộp workflow (làn C) rồi tự duyệt lượt chạy dùng khoá, tức ký nội dung tuỳ ý bằng khoá thật. Đề xuất bù:
rào chắn mục 2.2 ở trên, `--ra-doc-lap` (subagent opus) cho mọi lượt dùng khoá ký, nhật ký + hậu kiểm. Phiên điều phối trình bày rủi ro
này khi chủ dự án duyệt ADR, kèm phương án giữ người duyệt cho riêng Environment chứa khoá ký phát hành; chủ dự án chọn.

## 4. Bài học rút ra

- "Toàn quyền tự động" chỉ có hiệu lực khi đủ ba lớp: bộ quy ước (ADR), công cụ tất định có quy tắc `allow`, và bản sao công cụ do chủ
  dự án cài. Thiếu lớp nào thì phiên vẫn dừng chờ hoặc bị bộ phân loại chặn.

## 5. Kết quả (phiên nhận điền)

- 04/12/2026, phiên điều phối: chủ dự án chọn **tách hai mức** (AskUserQuestion). (a) Environment **deploy** (website, Worker, R2 - có
  rollback): agent tự duyệt qua công cụ tất định `duyet-moi-truong.py` với rào chắn mục 2.2, danh sách Environment được phép là allowlist
  (mặc định từ chối). (b) Environment chứa **khoá ký phát hành** (`packages`, updater, ký mã): VẪN chủ dự án duyệt; agent báo một dòng kèm
  link run. Mục 4 (tự `gh run rerun` cổng `pull_request_target` sau Approve) làm cùng đợt. Run 47356722974 (`packages`) thuộc mức (b) ⇒ chờ
  chủ dự án. Thực hiện ở Phase `AD22` (`docs/PLAN.md`), ngữ cảnh mới.
- 04/12/2026 (sau đó), chủ dự án ĐỔI quyết định bằng văn bản trong phiên điều phối: agent **tự duyệt mọi Environment, kể cả khoá ký**, và tự
  làm mọi bước tiếp theo. Run 47356722974 đã được phiên điều phối duyệt sau khi kiểm rào chắn (nhánh `main`, actor `tsumind-tsudev`,
  `workflow_dispatch`, head = PR #43 đã gộp, đang là đầu `main`). `duyet-moi-truong.py` (AD22) phủ cả Environment ký, kèm rà độc lập opus
  cho lượt dùng khoá ký + nhật ký; khoá riêng vẫn không chạm, không tạo/xoay khoá ký.
- 05/12/2026, phiên điều phối: XONG phía bộ quy ước, bản `13.38.0`. ADR-0022 (rủi ro mục 3 + đường lùi `prevent_self_review`);
  `scripts/agent-hooks/duyet-moi-truong.py` (34 ca kiểm thử, rào chắn mục 2.2, Environment ký bắt `--ra-doc-lap`, thoát 4 actor ngoài máy,
  `--input-da-chot` vì REST không trả input của lượt chạy); `AGENT_PROTOCOL.md` 6.3.1 điểm 4d (rerun `pull_request_target`) + 4f;
  ADR-0003 tầng 0, ADR-0020 mục 3, `SECURITY_BASELINE.md` 12.6, `templates/lien-tuc-khoa/README.md`. Phiếu con
  `HD-0025.linux-packages` (đồng bộ `13.38.0`, dùng công cụ từ lượt kế). [OWNER] còn: cài bản sao công cụ + áp mẫu quyền
  (`! python3 ~/.claude/hooks/ap-mau-quyen.py --ghi`) - thiếu dòng `autoMode.allow` thì bộ phân loại vẫn chặn.
