#!/usr/bin/env bash
# test-kiem-tai-khoan-may.sh - kiểm kiem-tai-khoan-may.sh (ADR-0004) ngoại tuyến, không gọi GitHub.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
n_fail=0
export TAI_KHOAN_MAY="$here/../templates/tai-khoan-may.tsv"
st() { for a in "$@"; do printf '  ✓ Logged in to github.com account %s (/x/hosts.yml)\n' "$a"; done > "$tmp/s"; echo "$tmp/s"; }
expect() { # $1 tên ca, $2 mã mong đợi, $3 mẫu output (grep -E), rest: lệnh
  local ten=$1 ma=$2 mau=$3 rc=0 out; shift 3
  out="$("$@" 2>&1)" || rc=$?
  if [[ $rc -eq $ma ]] && grep -qE -- "$mau" <<<"$out"; then echo "  ĐẠT   $ten"
  else echo "  TRƯỢT $ten - mã $rc (mong $ma):"; printf '%s\n' "$out"; n_fail=$((n_fail + 1)); fi
}
k="$here/kiem-tai-khoan-may.sh"
expect dung-may        0 'OK'               env KIEM_GH_STATUS="$(st tsumind-tsudev tsudev-tsudev dieuhanhcongviecxanuicam)" bash "$k"
expect nguoi-duyet     1 'MUST NOT đăng'    env KIEM_GH_STATUS="$(st tsumind-tsudev nguyentrangtinhsu)" bash "$k"
expect tai-khoan-la    1 'không có trong'   env KIEM_GH_STATUS="$(st tsumind-tsudev someone-else)" bash "$k"
expect vai-agent       0 '^agent$'          bash "$k" --vai-tro TSUMIND-tsudev
expect vai-bot         0 '^bot-dependabot$' bash "$k" --vai-tro 'dependabot[bot]'
expect vai-la          0 '^ngoai$'          bash "$k" --vai-tro renovate
printf 'x\tx\tsieu-quyen\t-\t-\n' > "$tmp/hong.tsv"
expect vai-hong        2 'không hợp lệ'     env TAI_KHOAN_MAY="$tmp/hong.tsv" bash "$k" --vai-tro x
expect thieu-ds        2 'thiếu danh sách'  env TAI_KHOAN_MAY="$tmp/khong-co.tsv" bash "$k"
[[ $n_fail -eq 0 ]] && echo "kiem-tai-khoan-may: mọi ca đạt." || { echo "kiem-tai-khoan-may: $n_fail ca trượt." >&2; exit 1; }
