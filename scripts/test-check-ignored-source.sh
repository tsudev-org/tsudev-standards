#!/usr/bin/env bash
#
# test-check-ignored-source.sh - kiểm thử mục 3c của check-standards.sh (GI1: mã nguồn bị .gitignore gốc giấu).
#
# Dựng repo giả trong thư mục tạm, chạy cổng qua từng ca. Không cần mạng.
#
#   ./scripts/test-check-ignored-source.sh        # mã thoát khác 0 = có ca sai
set -euo pipefail

GATE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-standards.sh"
STD="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=0

cd "$TMP" && git init -q .
section3c() { { bash "$GATE" --standards-dir "$STD" 2>&1 || true; } | sed -n '/^3c\./,/^4\./p'; }

expect() {
  # $1 = tên ca, $2 = "dat" | "luu-y", $3 = chuỗi bắt buộc có trong đầu ra (rỗng = bỏ qua)
  local out ok=1; out="$(section3c)"
  if [[ "$2" == dat ]]; then grep -q 'ĐẠT' <<< "$out" || ok=0; grep -q 'LƯU Ý' <<< "$out" && ok=0; fi
  if [[ "$2" == luu-y ]]; then grep -q 'LƯU Ý' <<< "$out" || ok=0; fi
  grep -q 'TRƯỢT' <<< "$out" && ok=0
  if [[ -n "${3:-}" ]] && ! grep -qF -- "$3" <<< "$out"; then ok=0; fi
  if [[ $ok == 1 ]]; then echo "  ĐÚNG $1"; else echo "  SAI   $1"; echo "$out" | sed 's/^/      /'; FAILED=1; fi
}

mkdir -p src apps/tray node_modules/x android/app/src
printf 'fn main() {}\n' > src/main.rs
expect "repo sạch" dat

printf '*secret*\n.npmrc\nnode_modules/\n' > .gitignore
printf 'pub struct Masked;\n' > src/secret.rs
expect "src/secret.rs bị *secret* giấu (ca tsuguard)" luu-y "src/secret.rs (.gitignore:1:*secret*)"

printf '!src/secret.rs\n' >> .gitignore
expect "ngoại lệ hẹp SAU mẫu chặn -> hết lưu ý" dat

printf 'module.exports = {}\n' > node_modules/x/secret.js
expect "thư mục phụ thuộc/sinh không xét" dat

printf 'GeneratedPluginRegistrant.java\n' > android/.gitignore
mkdir -p android/app/src/main/java && printf 'class G {}\n' > android/app/src/main/java/GeneratedPluginRegistrant.java
expect ".gitignore con do công cụ sinh không xét" dat

printf 'echo 1\n' > apps/tray/secret-helper.sh
expect "tệp .sh dưới apps/ bị giấu" luu-y "apps/tray/secret-helper.sh"

if [[ $FAILED == 0 ]]; then echo "test-check-ignored-source: mọi ca đúng"; else echo "test-check-ignored-source: CÓ CA SAI" >&2; exit 1; fi
