#!/usr/bin/env bash
# test-check-naming.sh - kiểm check-naming.sh KHÔNG fail-open (phiếu TM7X): mẫu allowlist sai cú pháp => thoát 2,
# mẫu BRE đúng vẫn miễn được, tệp mới chưa commit vẫn bị quét. Chạy ngoại tuyến trong repo git tạm.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
n_fail=0
bad='Tsu'' Mind'   # biến thể bị cấm (tách chuỗi để chính tệp này không vi phạm)

mk() { # $1 tên ca, $2 nội dung allowlist (rỗng = không có tệp) -> repo có lib/a.txt chứa vi phạm
  local d="$tmp/$1"; mkdir -p "$d/lib" "$d/test"
  git -C "$d" init -q
  printf '%s\n' "$bad" > "$d/lib/a.txt"; printf '%s\n' "$bad" > "$d/test/b.txt"
  [[ -n "$2" ]] && printf '%s\n' "$2" > "$d/allowlist-legacy.txt"
  git -C "$d" add -A >/dev/null; git -C "$d" -c user.name=t -c user.email=t@example.invalid commit -qm init
  echo "$d"
}
expect() { # $1 tên ca, $2 thư mục, $3 mã thoát mong đợi, $4 mẫu mong đợi trong output (grep -E)
  local rc=0 out
  out="$(cd "$2" && NAMING_STRICT=1 bash "$here/check-naming.sh" 2>&1)" || rc=$?
  if [[ $rc -eq $3 ]] && grep -qE "$4" <<<"$out"; then echo "  ĐẠT   $1"
  else echo "  TRƯỢT $1 - mã $rc (mong $3), output:"; printf '%s\n' "$out"; n_fail=$((n_fail + 1)); fi
}

expect vi-pham        "$(mk vi-pham '')"                   1 '2 dòng dùng biến thể'
expect bre-loi        "$(mk bre-loi '^lib/\(')"            2 'lỗi cú pháp'
expect kieu-ere       "$(mk kieu-ere '^(lib|test)/')"      1 'cảnh báo - mẫu'
expect bre-dung       "$(mk bre-dung '^\(lib\|test\)/')"   0 'OK'
expect mot-phan       "$(mk mot-phan '^lib/')"             1 '^test/b.txt'
d="$(mk chua-commit '^\(lib\|test\)/')"; printf '%s\n' "$bad" > "$d/moi.txt"
expect chua-commit    "$d"                                 1 '^moi.txt'

[[ $n_fail -eq 0 ]] && echo "check-naming: mọi ca đạt." || { echo "check-naming: $n_fail ca trượt." >&2; exit 1; }
