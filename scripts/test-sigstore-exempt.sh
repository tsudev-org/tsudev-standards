#!/usr/bin/env bash
#
# test-sigstore-exempt.sh - kiểm thử ngoại lệ 4 của AGENTS.md mục 7.1 (bó Sigstore do cosign sinh, bất biến byte).
#
# Dựng repo giả trong thư mục tạm rồi chạy mục 4 của check-standards.sh qua từng ca. Không cần mạng.
#
#   ./scripts/test-sigstore-exempt.sh        # mã thoát khác 0 = có ca sai
set -euo pipefail

GATE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-standards.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
EM="$(printf '\xe2\x80\x94')"
G=(git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false)
FAILED=0

mkdir "$TMP/repo" && cd "$TMP/repo" && git init -q .
mkdir -p .standards .well-known
printf '# Readme\n' > README.md
"${G[@]}" add -A && "${G[@]}" commit -qm goc

section4() { { bash "$GATE" 2>&1 || true; } | sed -n "/^4\./,/^5\./p"; }

expect() {
  # $1 = tên ca, $2 = "dat" | "truot", $3 = chuỗi bắt buộc có trong đầu ra (rỗng = bỏ qua)
  local out; out="$(section4)"
  local ok=1
  if [[ "$2" == dat ]]; then grep -q 'TRƯỢT' <<< "$out" && ok=0; else grep -q 'TRƯỢT' <<< "$out" || ok=0; fi
  [[ -n "${3:-}" ]] && ! grep -qF -- "$3" <<< "$out" && ok=0
  if [[ $ok == 1 ]]; then echo "  ĐÚNG $1"; else echo "  SAI   $1"; echo "$out" | sed 's/^/      /'; FAILED=1; fi
}

bundle() {
  printf '{"mediaType":"application/vnd.dev.sigstore.bundle.v0.3+json","verificationMaterial":{"tlogEntries":[{"inclusionProof":{"checkpoint":{"envelope":"rekor.sigstore.dev - 1\\n42\\nabc=\\n\\n%s rekor.sigstore.dev wNI9aj==\\n"}}}]}}\n' "$EM"
}

echo "Kiểm thử ngoại lệ bó Sigstore (AGENTS.md mục 7.1, ngoại lệ 4)"

bundle > .well-known/a.json.sigstore.json && git add -A
expect "bó Sigstore thật có em-dash trong checkpoint được miễn" dat "miễn 1 bó Sigstore"
git rm -q --cached .well-known/a.json.sigstore.json && rm .well-known/a.json.sigstore.json

printf '{"ghi_chu":"tu viet %s lach"}\n' "$EM" > .well-known/gia.sigstore.json && git add -A
expect "tệp đặt đuôi .sigstore.json nhưng không phải bó thì trượt" truot "gia.sigstore.json"
git rm -q --cached .well-known/gia.sigstore.json && rm .well-known/gia.sigstore.json

bundle > .well-known/a.json && git add -A
expect "nội dung bó nhưng đuôi .json thường thì vẫn trượt" truot "a.json"
git rm -q --cached .well-known/a.json && rm .well-known/a.json

bundle > .well-known/a.json.sigstore.json && bundle > .well-known/b.json.sigstore.json && git add -A
expect "hai bó được đếm đúng" dat "miễn 2 bó Sigstore"
git rm -q --cached .well-known/*.sigstore.json && rm .well-known/*.sigstore.json

printf '{"mediaType":"application/vnd.dev.sigstore.bundle.v0.3+json","ghi_chu":"lach %s o truong khac"}\n' "$EM" \
  > .well-known/lach.json.sigstore.json && git add -A
expect "bó giả có mediaType nhưng gạch dài ngoài checkpoint thì trượt" truot "lach.json.sigstore.json"
git rm -q --cached .well-known/lach.json.sigstore.json && rm .well-known/lach.json.sigstore.json

{ bundle | head -c -2; printf ',"x":"%s"}\n' "$EM"; } > .well-known/c.json.sigstore.json && git add -A
expect "bó thật kèm gạch dài thêm ở trường khác thì trượt" truot "c.json.sigstore.json"
git rm -q --cached .well-known/c.json.sigstore.json && rm .well-known/c.json.sigstore.json

printf '{"mediaType":"application/vnd.dev.sigstore.bundle.v0.3+json" %s hong\n' "$EM" > .well-known/hong.json.sigstore.json && git add -A
expect "bó JSON hỏng thì trượt" truot "hong.json.sigstore.json"
git rm -q --cached .well-known/hong.json.sigstore.json && rm .well-known/hong.json.sigstore.json

[[ $FAILED == 0 ]] && echo "KẾT QUẢ: mọi ca đúng." || { echo "KẾT QUẢ: có ca sai." >&2; exit 1; }
