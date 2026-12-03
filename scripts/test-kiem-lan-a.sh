#!/usr/bin/env bash
# test-kiem-lan-a.sh - kiểm kiem-lan-a.py (ADR-0013) ngoại tuyến: mẫu PHẢI vào làn A và mẫu PHẢI rơi về làn B.
# actionlint/zizmor được thay bằng bản giả trên PATH (đạt / không đạt / vắng mặt).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
k="$here/kiem-lan-a.py"
n_fail=0
mkdir -p "$tmp/bin-dat" "$tmp/bin-truot" "$tmp/bin-thieu"
for t in actionlint zizmor; do printf '#!/bin/sh\nexit 0\n' > "$tmp/bin-dat/$t"; done
printf '#!/bin/sh\nexit 0\n' > "$tmp/bin-truot/actionlint"; printf '#!/bin/sh\nexit 1\n' > "$tmp/bin-truot/zizmor"
printf '#!/bin/sh\nexit 0\n' > "$tmp/bin-thieu/actionlint"
chmod +x "$tmp"/bin-*/*
PATH_GOC="$PATH"

git -C "$tmp" init -q repo && git -C "$tmp/repo" -c user.email=t@t -c user.name=t commit -q --allow-empty -m a
SHA="$(git -C "$tmp/repo" rev-parse HEAD)"

expect() { # $1 tên, $2 mã mong đợi, $3 mẫu output, $4 thư mục bin, rest: danh sách tệp
  local ten=$1 ma=$2 mau=$3 bin=$4 rc=0 out; shift 4
  out="$(printf '%s\n' "$@" | PATH="$tmp/$bin:$PATH_GOC" python3 "$k" --base "$tmp/c/$ten/base" --head "$tmp/c/$ten/head" \
         --git "$tmp/repo" 2>&1)" || rc=$?
  if [[ $rc -eq $ma ]] && grep -qE -- "$mau" <<<"$out"; then echo "  ĐẠT   $ten"
  else echo "  TRƯỢT $ten - mã $rc (mong $ma):"; printf '%s\n' "$out"; n_fail=$((n_fail + 1)); fi
}
# ca <tên> <tệp> : đọc base từ $B, head từ $H (rỗng = không có tệp ở bản đó)
ca() { local d="$tmp/c/$1"; mkdir -p "$d/base/$(dirname "$2")" "$d/head/$(dirname "$2")"
  [[ -n "${B-}" ]] && printf '%s' "$B" > "$d/base/$2"; [[ -n "${H-}" ]] && printf '%s' "$H" > "$d/head/$2"; return 0; }

W=.github/workflows/ci.yml
CO='actions/checkout@0123456789abcdef0123456789abcdef01234567'
CA='actions/cache@89abcdef0123456789abcdef0123456789abcdef'
read -r -d '' GOC <<EOF || true
name: CI
on:
  pull_request:
    branches: [main]
permissions:
  contents: read
jobs:
  test:
    runs-on: windows-latest
    steps:
      - uses: $CO
      - uses: $CA
        with: {path: ~/.nuget, key: x}
      - run: dotnet test
  test-macos:
    runs-on: macos-latest
    steps:
      - uses: $CO
      - run: dotnet test
  deploy:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - run: echo deploy
EOF

# --- LÀN A ---
MT='runs-on: windows-latest
    timeout-minutes: 30
    strategy:
      matrix:
        shard: [1, 2, 3]
    concurrency:
      group: ci-${{ github.ref }}-${{ matrix.shard }}
      cancel-in-progress: true'
B="$GOC" H="${GOC//runs-on: windows-latest/$MT}" ca a-ma-tran "$W"
expect a-ma-tran 0 'LÀN A \(workflow' bin-dat "$W" src/x.cs
H2="$(python3 - "$GOC" <<'PY'
import sys; s=sys.argv[1]; i=s.index('  test-macos:'); j=s.index('  deploy:'); print(s[:i]+s[j:], end='')
PY
)"
B="$GOC" H="$H2" ca a-xoa-job-macos "$W"
expect a-xoa-job-macos 0 'LÀN A' bin-dat "$W"
B="$GOC" H="${GOC//    branches: \[main\]/    branches: [main]
    paths-ignore: ['docs/**']}" ca a-paths "$W"
expect a-paths 0 'LÀN A' bin-dat "$W"
B="$GOC" H="${GOC}
  format:
    runs-on: ubuntu-latest
    steps:
      - uses: $CO
      - run: dotnet format --verify-no-changes
" ca a-job-moi-chung-action "$W"
expect a-job-moi-chung-action 0 'LÀN A' bin-dat "$W"
B="$GOC" H='' ca a-xoa-tep-macos .github/workflows/magick-native-macos.yml
expect a-xoa-tep-macos 0 'LÀN A' bin-dat .github/workflows/magick-native-macos.yml
B='# Ký mã' H='# Ký mã - SignPath' ca a-tai-lieu docs/CODE_SIGNING_POLICY.md
expect a-tai-lieu 0 'LÀN A \(phát hành' bin-dat docs/CODE_SIGNING_POLICY.md
B="aaaa:x:generic-api-key:1
" H="aaaa:x:generic-api-key:1
$SHA:src/a.ts:generic-api-key:12
$SHA:tests/b.cs:tsuguard-generic-secret:3
" ca a-gitleaks .gitleaksignore
expect a-gitleaks 0 'LÀN A \(cấu hình' bin-dat .gitleaksignore

# --- LÀN B ---
B="$GOC" H="${GOC//contents: read/contents: write}" ca b-permissions "$W"
expect b-permissions 1 'đổi `permissions`' bin-dat "$W"
B="$GOC" H="${GOC//  pull_request:/  pull_request_target:}" ca b-su-kien "$W"
expect b-su-kien 1 'đổi sự kiện' bin-dat "$W"
B="$GOC" H="${GOC//branches: \[main\]/branches: [main, dev]}" ca b-nhanh "$W"
expect b-nhanh 1 'ngoài paths' bin-dat "$W"
B="$GOC" H="${GOC//echo deploy/echo deploy2}" ca b-job-environment "$W"
expect b-job-environment 1 'environment' bin-dat "$W"
B="$GOC" H="${GOC//actions\/cache@89ab/actions/cache@99ab}" ca b-doi-sha "$W"
expect b-doi-sha 1 'đổi SHA' bin-dat "$W"
B="$GOC" H="${GOC//      - run: dotnet test
  test-macos/      - uses: evil/action@v1
      - run: dotnet test
  test-macos}" ca b-action-khong-ghim "$W"
expect b-action-khong-ghim 1 'không ghim SHA' bin-dat "$W"
SC='      - run: dotnet test
        env:
          T: ${{ secrets.NUGET_KEY }}
  test-macos'
B="$GOC" H="${GOC//      - run: dotnet test
  test-macos/$SC}" ca b-secrets "$W"
expect b-secrets 1 'secrets' bin-dat "$W"
B="$GOC" H="${GOC//      - run: dotnet test
  test-macos/      - run: git push origin HEAD:main
  test-macos}" ca b-git-push "$W"
expect b-git-push 1 'lenh-day-ky-phat-hanh' bin-dat "$W"
B="$GOC" H="${GOC//      - run: dotnet test
  test-macos/      - run: echo "\${{ github.event.pull_request.title }}"
  test-macos}" ca b-chen-du-lieu "$W"
expect b-chen-du-lieu 1 'chen-du-lieu-pr' bin-dat "$W"
H3="$(python3 - "$GOC" <<'PY'
import sys; s=sys.argv[1]; i=s.index('  deploy:'); print(s[:i], end='')
PY
)"
B="$GOC" H="$H3" ca b-xoa-job-deploy "$W"
expect b-xoa-job-deploy 1 'xoá job `deploy`' bin-dat "$W"
B='' H="$GOC" ca b-workflow-moi .github/workflows/new.yml
expect b-workflow-moi 1 'MỚI' bin-dat .github/workflows/new.yml
B="$GOC" H='' ca b-xoa-codeql .github/workflows/codeql.yml
expect b-xoa-codeql 1 'không thuộc nền tảng' bin-dat .github/workflows/codeql.yml
B="$GOC" H="${GOC//    runs-on: windows-latest/    runs-on: windows-2025}" ca b-lint-truot "$W"
expect b-lint-truot 1 'zizmor không đạt' bin-truot "$W"
B="$GOC" H="${GOC//    runs-on: windows-latest/    runs-on: windows-2025}" ca b-thieu-zizmor "$W"
expect b-thieu-zizmor 2 'thiếu zizmor' bin-thieu "$W"
B="$GOC" H="name: [" ca b-yaml-hong "$W"
expect b-yaml-hong 2 'YAML hỏng' bin-dat "$W"
B="aaaa:x:generic-api-key:1
" H="$SHA:src/a.ts:generic-api-key:12
" ca b-gitleaks-xoa .gitleaksignore
expect b-gitleaks-xoa 1 'xoá/sửa' bin-dat .gitleaksignore
B='' H="$SHA:src/a.ts:aws-access-token:12
" ca b-gitleaks-luat .gitleaksignore
expect b-gitleaks-luat 1 'nhóm chung' bin-dat .gitleaksignore
B='' H="ffffffffffffffffffffffffffffffffffffffff:src/a.ts:generic-api-key:12
" ca b-gitleaks-sha .gitleaksignore
expect b-gitleaks-sha 1 'không có trong lịch sử' bin-dat .gitleaksignore
B='' H="[allowlist]" ca b-gitleaks-toml .gitleaks.toml
expect b-gitleaks-toml 1 'luôn làn B' bin-dat .gitleaks.toml
for t in LICENSE .github/CODEOWNERS .github/FUNDING.yml wrangler.toml scripts/release.sh scripts/check-naming.sh \
         .github/actions/setup/action.yml RELEASE.md; do
  B=x H=y ca "b-ten:$t" "$t"
  expect "b-ten:$t" 1 'luôn làn B' bin-dat "$t"
done
B=x H=y ca thuong src/a.ts
expect thuong 0 'không tệp nhạy cảm' bin-dat src/a.ts README.md
B=x H=y ca b-cham-cham x
expect b-cham-cham 2 'đường dẫn' bin-dat ../etc/x.yml
B=x H=y ca rong x
expect rong 2 'không có tệp' bin-dat ''

if (( n_fail )); then echo "test-kiem-lan-a: $n_fail ca trượt."; exit 1; fi
echo "test-kiem-lan-a: mọi ca đạt."
