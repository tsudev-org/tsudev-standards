#!/usr/bin/env bash
# test-check-kien-truc-phu.sh - test cổng 5j (kiến trúc phụ chỉ chạy tay, ADR-0009 2.2.1) bằng repo giả.
# Chạy: ./scripts/test-check-kien-truc-phu.sh
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
GATE="$HERE/check-kien-truc-phu.py"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
PASS=0; FAILN=0

mk() { # mk <tên> ; đọc workflow từ stdin vào ci.yml
  local d="$T/$1"; rm -rf "$d"; mkdir -p "$d/.github/workflows" "$d/docs/adr"
  cat > "$d/.github/workflows/ci.yml"
  echo "$d"
}
expect() { # expect <mã mong đợi> <mô tả> <thư mục>
  local want="$1" name="$2" d="$3" got
  python3 -I "$GATE" --root "$d" >/dev/null 2>&1; got=$?
  if [[ "$got" == "$want" ]]; then PASS=$((PASS+1)); echo "  ok   $name"
  else FAILN=$((FAILN+1)); echo "  HỎNG $name (mong $want, được $got)"; python3 -I "$GATE" --root "$d" 2>&1 | tail -3; fi
}

d=$(mk x64 <<'Y'
on: [push, pull_request]
jobs:
  build:
    runs-on: windows-latest
    steps: [{run: dotnet publish -r win-x64}]
Y
); expect 0 "chỉ x64 trên push/PR" "$d"

d=$(mk runner-arm <<'Y'
on:
  push:
    branches: [main]
  pull_request:
jobs:
  build-arm64:
    runs-on: windows-11-arm
    steps: [{run: echo hi}]
Y
); expect 1 "runner windows-11-arm chạy mỗi lần gộp" "$d"

d=$(mk ubuntu-arm <<'Y'
on: pull_request
jobs:
  t:
    runs-on: ubuntu-24.04-arm
    steps: [{run: echo hi}]
Y
); expect 3 "runner ubuntu-24.04-arm trên PR ⇒ chỉ LƯU Ý (Linux theo ADR-0009 2.4)" "$d"

d=$(mk ma-tran <<'Y'
on: push
jobs:
  build:
    strategy:
      matrix:
        rid: [win-x64, win-arm64]
    runs-on: windows-latest
    steps: [{run: "dotnet publish -r ${{ matrix.rid }}"}]
Y
); expect 1 "ma trận RID có win-arm64" "$d"

d=$(mk ma-tran-runner <<'Y'
on: push
jobs:
  build:
    strategy:
      matrix:
        include:
          - os: windows-latest
          - os: windows-11-arm
    runs-on: ${{ matrix.os }}
    steps: [{run: echo hi}]
Y
); expect 1 "runs-on lấy từ ma trận có windows-11-arm" "$d"

d=$(mk rust-dich <<'Y'
on: push
jobs:
  build:
    runs-on: windows-latest
    steps: [{run: cargo build --release --target aarch64-pc-windows-msvc}]
Y
); expect 1 "Rust đích aarch64-pc-windows-msvc" "$d"

d=$(mk chi-dispatch <<'Y'
on:
  workflow_dispatch:
    inputs:
      arm64: {type: boolean, default: false}
jobs:
  build-arm64:
    runs-on: windows-11-arm
    steps: [{run: echo hi}]
Y
); expect 0 "workflow chỉ workflow_dispatch" "$d"

d=$(mk if-input <<'Y'
on:
  push:
  pull_request:
  workflow_dispatch:
    inputs:
      arm64: {type: boolean, default: false}
jobs:
  build:
    runs-on: windows-latest
    steps: [{run: echo x64}]
  build-arm64:
    if: ${{ inputs.arm64 }}
    runs-on: windows-11-arm
    steps: [{run: echo arm}]
Y
); expect 0 "job ARM có if: inputs.arm64 (mẫu tsufiles)" "$d"

d=$(mk if-su-kien <<'Y'
on: [push, workflow_dispatch]
jobs:
  build-arm64:
    if: github.event_name == 'workflow_dispatch' && (inputs.arch == 'arm64' || inputs.arch == 'all')
    runs-on: windows-11-arm
    steps: [{run: echo arm}]
Y
); expect 0 "if: event_name == workflow_dispatch && (… || …)" "$d"

d=$(mk if-hoac-push <<'Y'
on: [push, workflow_dispatch]
jobs:
  build-arm64:
    if: inputs.arm64 || github.event_name == 'push'
    runs-on: windows-11-arm
    steps: [{run: echo arm}]
Y
); expect 1 "if: inputs.arm64 || push (vẫn chạy khi gộp)" "$d"

d=$(mk if-khac <<'Y'
on: [push, workflow_dispatch]
jobs:
  build-arm64:
    if: inputs.arch != 'x64'
    runs-on: windows-11-arm
    steps: [{run: echo arm}]
Y
); expect 1 "if: inputs.arch != 'x64' (đúng cả lúc push vì inputs rỗng)" "$d"

d=$(mk if-tag <<'Y'
on:
  push:
    tags: ['v*']
jobs:
  release-arm64:
    if: startsWith(github.ref, 'refs/tags/')
    runs-on: windows-11-arm
    steps: [{run: echo arm}]
Y
); expect 1 "phát hành ARM64 theo tag mà không khai ngoại lệ" "$d"

d=$(mk needs <<'Y'
on: [push, workflow_dispatch]
jobs:
  build-arm64:
    if: inputs.arm64
    runs-on: windows-11-arm
    steps: [{run: echo arm}]
  test-arm64:
    needs: build-arm64
    runs-on: windows-11-arm
    steps: [{run: echo test}]
Y
); expect 0 "job ARM needs job chạy tay" "$d"

d=$(mk needs-always <<'Y'
on: [push, workflow_dispatch]
jobs:
  build-arm64:
    if: inputs.arm64
    runs-on: windows-11-arm
    steps: [{run: echo arm}]
  test-arm64:
    needs: [build-arm64]
    if: always()
    runs-on: windows-11-arm
    steps: [{run: echo test}]
Y
); expect 1 "job ARM needs + always() (vẫn chạy)" "$d"

d=$(mk ma-tran-dong <<'Y'
on: [push, workflow_dispatch]
jobs:
  build:
    strategy:
      matrix:
        rid: ${{ fromJSON(inputs.arm64 && '["win-x64","win-arm64"]' || '["win-x64"]') }}
    runs-on: windows-latest
    steps: [{run: "dotnet publish -r ${{ matrix.rid }}"}]
Y
); expect 0 "ma trận động theo input (arm64 chỉ khi chạy tay)" "$d"

d=$(mk runs-on-dong <<'Y'
on: [push, workflow_dispatch]
jobs:
  build:
    runs-on: ${{ inputs.arm64 && 'windows-11-arm' || 'windows-latest' }}
    steps: [{run: echo hi}]
Y
); expect 0 "runs-on động theo input" "$d"

d=$(mk android <<'Y'
on: push
jobs:
  apk:
    runs-on: ubuntu-latest
    steps: [{run: flutter build apk --target-platform android-arm,android-arm64,android-x64}]
Y
); expect 0 "Android ABI arm64 không phải kiến trúc phụ Windows" "$d"

d=$(mk ngoai-le <<'Y'
on: push
jobs:
  build-arm64:
    runs-on: windows-11-arm
    steps: [{run: echo arm}]
Y
); echo "# Kiến trúc" > "$d/docs/ARCHITECTURE.md"
echo "Ngoại lệ ARM64: (b) shell extension Explorer - docs/adr/0011-arm64-shell-extension.md" >> "$d/docs/ARCHITECTURE.md"
touch "$d/docs/adr/0011-arm64-shell-extension.md"
expect 0 "có ngoại lệ (b) + ADR có thật" "$d"

rm "$d/docs/adr/0011-arm64-shell-extension.md"
expect 1 "ngoại lệ trỏ ADR không tồn tại" "$d"

printf 'Ngoại lệ ARM64: (d) cho chắc - docs/adr/0012-x.md\n' > "$d/docs/ARCHITECTURE.md"; touch "$d/docs/adr/0012-x.md"
expect 1 "ngoại lệ ngoài (a)/(b)/(c)" "$d"

d=$(mk self-hosted <<'Y'
on: push
jobs:
  b:
    runs-on: [self-hosted, Windows, ARM64]
    steps: [{run: echo hi}]
Y
); expect 1 "self-hosted [Windows, ARM64]" "$d"

d=$(mk ma-tran-linux-arm <<'Y'
on: push
jobs:
  cli:
    strategy:
      matrix:
        include:
          - os: windows-2025
          - os: ubuntu-22.04-arm
    runs-on: ${{ matrix.os }}
    steps: [{run: echo hi}]
Y
); expect 3 "ma trận Windows x64 + Linux ARM ⇒ LƯU Ý, không TRƯỢT" "$d"

d=$(mk hong <<'Y'
on: [push
jobs: {
Y
); expect 2 "YAML hỏng ⇒ không kiểm được (LƯU Ý)" "$d"

d="$T/khong-wf"; mkdir -p "$d"; expect 0 "không có workflow" "$d"

echo "Kết quả: $PASS đạt, $FAILN hỏng"
[[ "$FAILN" -eq 0 ]]
