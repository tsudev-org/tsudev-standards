#!/usr/bin/env bash
# kiem-tai-khoan-may.sh - đối chiếu tài khoản GitHub đăng nhập trên máy với DANH SÁCH TÀI KHOẢN MÁY (ADR-0004).
#
# Danh sách (nguồn sự thật, CHỈ siêu dữ liệu - không token): $TAI_KHOAN_MAY hoặc ~/.local/share/tsumind/tai-khoan-may.tsv
# Mẫu: templates/tai-khoan-may.tsv. Cột (TAB): login  nhan_gh  vai_tro  pham_vi  ghi_chu
#   vai_tro: agent          tạo PR + tự gộp PR của máy (ADR-0002/0004) trong pham_vi
#            cam            đăng nhập trên máy nhưng agent KHÔNG BAO GIỜ dùng (vd. tài khoản giữ tên)
#            ngoai-pham-vi  dùng cho hệ khác trên máy (vd. UBND) - không bao giờ dùng cho repo TsuMIND
#            nguoi-duyet    người duyệt cổng (bản quyền, CODEOWNERS) - MUST NOT đăng nhập trên máy
#
#   ./scripts/kiem-tai-khoan-may.sh              kiểm: thoát 1 nếu có tài khoản lạ hoặc `nguoi-duyet` đang đăng nhập
#   ./scripts/kiem-tai-khoan-may.sh --vai-tro <login>
#                                                in vai trò của tác giả PR: agent | cam | ngoai-pham-vi | nguoi-duyet |
#                                                bot-dependabot | ngoai (không có trong danh sách => KHÔNG tự xử lý)
#   KIEM_GH_STATUS=<tệp> ...                     (test) đọc output `gh auth status` từ tệp, nhãn = login
#
# Không in token: chỉ gọi `GH_TOKEN=$(gh auth token --user <nhãn>) gh api user` để biết login thật của nhãn.
set -euo pipefail

ds="${TAI_KHOAN_MAY:-$HOME/.local/share/tsumind/tai-khoan-may.tsv}"
[[ -f "$ds" ]] || { echo "kiem-tai-khoan-may: thiếu danh sách $ds (mẫu templates/tai-khoan-may.tsv)." >&2; exit 2; }

declare -A vai
while IFS=$'\t' read -r login _nhan v _rest; do
  [[ -z "${login// }" || "$login" == \#* || "$login" == login ]] && continue
  case "$v" in agent|cam|ngoai-pham-vi|nguoi-duyet) ;; *)
    echo "kiem-tai-khoan-may: vai trò không hợp lệ '$v' cho '$login' trong $ds." >&2; exit 2 ;;
  esac
  vai["${login,,}"]="$v"
done < "$ds"

vai_tro() {
  local l="${1,,}"
  case "$l" in dependabot\[bot\]|app/dependabot) echo bot-dependabot; return ;; esac
  echo "${vai[$l]:-ngoai}"
}

if [[ "${1:-}" == --vai-tro ]]; then
  [[ -n "${2:-}" ]] || { echo "Cách dùng: $0 --vai-tro <login>" >&2; exit 2; }
  vai_tro "$2"; exit 0
fi

if [[ -n "${KIEM_GH_STATUS:-}" ]]; then status=$(cat -- "$KIEM_GH_STATUS"); else status=$(gh auth status 2>&1 || true); fi
mapfile -t nhans < <(sed -n 's/.*Logged in to [^ ]* account \([^ ]*\).*/\1/p' <<<"$status")
(( ${#nhans[@]} )) || { echo "kiem-tai-khoan-may: không đọc được tài khoản nào từ gh auth status." >&2; exit 2; }

loi=0
printf '%-28s %-28s %s\n' "nhãn gh" "login thật" "vai trò"
for n in "${nhans[@]}"; do
  if [[ -n "${KIEM_GH_STATUS:-}" ]]; then login="$n"
  else login=$(GH_TOKEN=$(gh auth token --user "$n") gh api user -q .login 2>/dev/null) || login="?"; fi
  v=$(vai_tro "$login")
  printf '%-28s %-28s %s\n' "$n" "$login" "$v"
  case "$v" in
    ngoai) echo "  LỖI: '$login' không có trong danh sách tài khoản máy - thêm (kèm vai trò) hoặc đăng xuất." >&2; loi=1 ;;
    nguoi-duyet) echo "  LỖI: '$login' là người duyệt - MUST NOT đăng nhập trên máy: gh auth logout --user $n" >&2; loi=1 ;;
  esac
done
(( loi == 0 )) && echo "kiem-tai-khoan-may: OK." || echo "kiem-tai-khoan-may: KHÔNG ĐẠT (ADR-0004 mục 2.1)." >&2
exit $loi
