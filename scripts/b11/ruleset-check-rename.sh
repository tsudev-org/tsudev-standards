#!/usr/bin/env bash
# ruleset-check-rename.sh - đổi tên MỘT check CI bắt buộc trong ruleset của MỘT repo (TSUMIND_MIGRATION.md mục 0.6.3).
# Dùng ngay trước khi merge PR đổi tên job, để PR đó không treo chờ check tên cũ (phiếu TM7X mục 3).
#
#   scripts/b11/ruleset-check-rename.sh --kiem <owner/repo>                 liệt kê check bắt buộc mọi ruleset (chỉ đọc)
#   scripts/b11/ruleset-check-rename.sh <owner/repo> "<tên cũ>" "<tên mới>"  chạy thử: in ruleset nào đổi, không ghi
#   scripts/b11/ruleset-check-rename.sh --ap <owner/repo> "<tên cũ>" "<tên mới>"  ghi thật (PUT ruleset)
#
# Cần quyền admin repo: GH_TOKEN=$(gh auth token --user <tài khoản admin org>) ... (không in token).
# Chỉ thay đúng `context` khớp nguyên văn tên cũ, giữ `integration_id`, mọi luật/bypass khác của ruleset; sau khi ghi
# đọc lại và so sánh, lệch ⇒ thoát 1. Không bao giờ xoá check: tên cũ không có trong ruleset ⇒ không làm gì.
set -euo pipefail
mode=thu
case "${1:-}" in
  --kiem) mode=kiem; shift ;;
  --ap) mode=ap; shift ;;
  -h|--help|"") sed -n '2,12p' "$0"; exit 0 ;;
esac
repo="${1:?thiếu owner/repo}"
command -v jq >/dev/null || { echo "Cần jq." >&2; exit 2; }

ids=$(gh api "repos/$repo/rulesets" --paginate -q '.[] | select(.source_type == "Repository") | .id')
if [[ $mode == kiem ]]; then
  for id in $ids; do
    gh api "repos/$repo/rulesets/$id" | jq -r --arg r "$repo" \
      '.name as $n | .rules[]? | select(.type == "required_status_checks")
       | .parameters.required_status_checks[] | "\($r)\truleset \($n)\t\(.context)"'
  done
  exit 0
fi

old="${2:?thiếu tên check cũ}" new="${3:?thiếu tên check mới}"
[[ "$old" != "$new" ]] || { echo "Tên cũ và mới trùng nhau." >&2; exit 2; }
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
changed=0
for id in $ids; do
  gh api "repos/$repo/rulesets/$id" > "$tmp/cu.json"
  if ! jq -e --arg o "$old" '[.rules[]? | select(.type == "required_status_checks")
        | .parameters.required_status_checks[] | select(.context == $o)] | length > 0' "$tmp/cu.json" >/dev/null; then
    continue
  fi
  name=$(jq -r .name "$tmp/cu.json")
  if ! jq -e 'has("bypass_actors") and (.bypass_actors | type == "array")' "$tmp/cu.json" >/dev/null; then
    echo "$repo: ruleset \"$name\" (#$id) không trả bypass_actors (token thiếu quyền admin?) - dừng để không xoá bypass." >&2
    exit 1
  fi
  # Thân PUT: chỉ các trường ghi được; rules giữ nguyên trừ context khớp.
  jq --arg o "$old" --arg n "$new" '{name, target, enforcement, conditions, bypass_actors,
      rules: [.rules[] | if .type == "required_status_checks"
        then .parameters.required_status_checks |= map(if .context == $o then .context = $n else . end)
        else . end]}' "$tmp/cu.json" > "$tmp/moi.json"
  echo "$repo: ruleset \"$name\" (#$id): \"$old\" -> \"$new\""
  changed=1
  [[ $mode == ap ]] || continue
  gh api -X PUT "repos/$repo/rulesets/$id" --input "$tmp/moi.json" > "$tmp/sau.json"
  # Đối chiếu: ngoài context đã đổi, rules + bypass phải y như trước.
  norm='{rules: [.rules[] | del(.parameters.required_status_checks)], bypass: (.bypass_actors // []), enforcement,
         checks: [.rules[]? | select(.type == "required_status_checks") | .parameters.required_status_checks[].context] | sort}'
  if ! diff <(jq -S --arg o "$old" --arg n "$new" "$norm | .checks |= (map(if . == \$o then \$n else . end) | sort)" "$tmp/cu.json") \
            <(jq -S "$norm" "$tmp/sau.json") >/dev/null; then
    echo "  LỆCH sau khi ghi - kiểm tra tay ruleset #$id ngay." >&2; exit 1
  fi
  echo "  đã ghi, đọc lại khớp."
done
[[ $changed == 1 ]] || { echo "$repo: không ruleset nào đòi check \"$old\" - không làm gì."; exit 0; }
[[ $mode == ap ]] || echo "(chạy thử - thêm --ap để ghi)"
