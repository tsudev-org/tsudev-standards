#!/usr/bin/env bash
# test-check-codeowners.sh - kiểm check-standards.sh mục 5c (GIT_WORKFLOW.md mục 7, D-19) bắt đúng:
# tên người, email, team org cũ => LƯU Ý; chỉ team org mới => ĐẠT. Chạy ngoại tuyến (không remote GitHub).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
n_fail=0

run_case() { # $1 tên ca, $2 nội dung CODEOWNERS, $3 mẫu mong đợi (grep -E) trong khối 5c
  local d="$tmp/$1"
  mkdir -p "$d/.github"
  git -C "$d" init -q
  printf '%s\n' "$2" > "$d/.github/CODEOWNERS"
  local out
  out="$(cd "$d" && GH_TOKEN="" bash "$here/check-standards.sh" 2>&1 | sed -n '/^5c\./,/^$/p' || true)"
  if grep -qE "$3" <<<"$out"; then
    echo "  ĐẠT   $1"
  else
    echo "  TRƯỢT $1 - không thấy /$3/ trong:"; printf '%s\n' "$out"; n_fail=$((n_fail + 1))
  fi
}

run_case nguoi      '*  @tsudev-tsudev'                              'LƯU Ý .*tên người/email: @tsudev-tsudev'
run_case email      '/docs/  chu@example.com'                        'LƯU Ý .*tên người/email: chu@example.com'
run_case org-cu     '*  @tsudev-org/chu-so-huu'                      'LƯU Ý .*org cũ: @tsudev-org/chu-so-huu'
run_case tron       $'*  @tsumind-org/chu-so-huu\n/a/  @tsudev-tsudev' 'LƯU Ý .*@tsudev-tsudev'
run_case team-org   $'# ghi chú @tsudev-tsudev\n*  @tsumind-org/maintainers  # chú thích' 'ĐẠT   .*chỉ dùng team org'
run_case chuyen-tiep '*  @tsumind-org/chu-so-huu'                    'ĐẠT   .*tên chuyển tiếp @tsumind-org/chu-so-huu'
run_case goi-y-moi  '*  @tsudev-tsudev'                              'đổi sang team org \(@tsumind-org/maintainers\)'

# Ca team-org và chuyen-tiep không được có LƯU Ý (chú thích chứa tên người phải bị bỏ qua; tên chuyển tiếp vẫn ĐẠT)
for c in team-org chuyen-tiep; do
  d="$tmp/$c"
  if (cd "$d" && bash "$here/check-standards.sh" 2>&1 | sed -n '/^5c\./,/^$/p' | grep -q 'LƯU Ý'); then
    echo "  TRƯỢT $c - có LƯU Ý giả"; n_fail=$((n_fail + 1))
  fi
done

[[ $n_fail -eq 0 ]] && echo "Mục 5c: mọi ca đạt." || { echo "Mục 5c: $n_fail ca trượt." >&2; exit 1; }
