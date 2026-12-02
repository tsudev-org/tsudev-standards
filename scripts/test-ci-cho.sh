#!/usr/bin/env bash
# test-ci-cho.sh - test scripts/ci-cho.sh bằng `gh`/`curl` giả (không gọi mạng). Chạy: ./scripts/test-ci-cho.sh
# Ca: xanh, đỏ (in job + dòng lỗi), check ứng dụng ngoài không tính, 0 run ⇒ dispatch đúng workflow một lần, hết trần + sự cố ⇒ 3.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SCRIPT="$HERE/ci-cho.sh"
command -v jq >/dev/null 2>&1 || { echo "BỎ QUA: cần jq cho gh giả"; exit 0; }
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
PASS=0; FAILN=0

mkdir -p "$T/bin" "$T/repo/.github/workflows" "$T/fx"
# gh giả: pulls/<n> ⇒ sha<n>/nhanh<n>; check-runs đọc $T/fx/<sha>.json qua jq; workflow run ghi vào $T/fx/dispatch.log.
cat > "$T/bin/gh" <<'G'
#!/usr/bin/env bash
FX="$FX_DIR"
case "$1 $2" in
  "api user") echo agent; exit 0 ;;
  "workflow run") echo "$3 $*" >> "$FX/dispatch.log"; exit 0 ;;
  "run view") echo "2026-12-03T00:00:00.0Z   TRƯỢT test_gia hỏng"; exit 0 ;;
esac
if [[ "$1" == api ]]; then
  url="$2"; shift 2; q="."
  while [[ $# -gt 0 ]]; do [[ "$1" == --jq ]] && q="$2"; shift; done
  case "$url" in
    */pulls/*) n="${url##*/pulls/}"; echo "{\"head\":{\"sha\":\"sha$n\",\"ref\":\"nhanh$n\"}}" | jq -r "$q" ;;
    */commits/*/check-runs*) s="${url#*/commits/}"; s="${s%%/*}"
      f="$FX/$s.json"; [[ -f "$f" ]] || echo '{"check_runs":[]}' > "$f"; jq -r "$q" "$f" ;;
    */actions/runs*) echo '{"workflow_runs":[{"id":1,"conclusion":"failure"}]}' | jq -r "$q" ;;
    *) echo '[]' ;;
  esac
  exit 0
fi
exit 0
G
cat > "$T/bin/curl" <<'C'
#!/usr/bin/env bash
cat "$FX_DIR/status.json"
C
chmod +x "$T/bin/gh" "$T/bin/curl"
echo '{"components":[{"name":"Actions","status":"operational"}],"incidents":[]}' > "$T/fx/status.json"
printf 'on:\n  pull_request:\n  workflow_dispatch:\n' > "$T/repo/.github/workflows/ci.yml"
printf 'on:\n  push:\n    branches: [main]\n  workflow_dispatch:\n' > "$T/repo/.github/workflows/scorecard.yml"
printf 'on:\n  pull_request:\n' > "$T/repo/.github/workflows/khong-dispatch.yml"
git -C "$T/repo" init -q 2>/dev/null

run() { (cd "$T/repo" && PATH="$T/bin:$PATH" FX_DIR="$T/fx" GH_TOKEN=gia REPO=org/gia NHIP=0 "$@") ; }
cr() { # cr <sha> <json các check_run>
  echo "{\"check_runs\":[$2]}" > "$T/fx/$1.json"
}
A='"app":{"slug":"github-actions"}'
expect() { # expect <mã mong đợi> <mô tả> <mẫu grep phải có trong output | -> <lệnh...>
  local want="$1" name="$2" pat="$3" out got; shift 3
  out=$(run "$@" 2>&1); got=$?
  if [[ "$got" == "$want" ]] && { [[ "$pat" == - ]] || grep -qE -- "$pat" <<<"$out"; }; then
    PASS=$((PASS+1)); echo "  ok   $name"
  else
    FAILN=$((FAILN+1)); echo "  HỎNG $name (mong $want, được $got)"; tail -5 <<<"$out"
  fi
}

cr sha1 "{\"name\":\"build\",\"status\":\"completed\",\"conclusion\":\"success\",$A}"
expect 0 "PR xanh" "XANH 1" "$SCRIPT" 1

cr sha2 "{\"name\":\"build\",\"status\":\"completed\",\"conclusion\":\"failure\",\"html_url\":\"u\",$A},{\"name\":\"lint\",\"status\":\"completed\",\"conclusion\":\"success\",$A}"
expect 1 "PR đỏ in job hỏng + dòng TRƯỢT" "build \[failure\]" "$SCRIPT" 1 2
expect 1 "PR đỏ in dòng lỗi từ log" "TRƯỢT test_gia" "$SCRIPT" 2

# Check của ứng dụng ngoài (GitGuardian) không tính là CI đã chạy; 0 run + TRE=0 ⇒ dispatch workflow có pull_request + workflow_dispatch.
cr sha3 '{"name":"GitGuardian","status":"completed","conclusion":"success","app":{"slug":"gitguardian"}}'
rm -f "$T/fx/dispatch.log"
expect 2 "0 run github-actions ⇒ không coi là xong, hết trần" "HẾT TRẦN" env TRE=0 HAN_CHO=0 "$SCRIPT" 3
if [[ "$(cat "$T/fx/dispatch.log" 2>/dev/null)" == "ci.yml workflow run ci.yml -R org/gia --ref nhanh3" ]]; then
  PASS=$((PASS+1)); echo "  ok   dispatch đúng ci.yml --ref nhánh PR, bỏ scorecard (push) và workflow thiếu workflow_dispatch"
else
  FAILN=$((FAILN+1)); echo "  HỎNG dispatch sai: $(cat "$T/fx/dispatch.log" 2>/dev/null)"
fi
rm -f "$T/fx/dispatch.log"
expect 2 "--khong-kich không dispatch" - env TRE=0 HAN_CHO=0 "$SCRIPT" --khong-kich 3
if [[ ! -f "$T/fx/dispatch.log" ]]; then PASS=$((PASS+1)); echo "  ok   --khong-kich: không có lệnh workflow run"
else FAILN=$((FAILN+1)); echo "  HỎNG --khong-kich vẫn dispatch"; fi

echo '{"components":[{"name":"Actions","status":"major_outage"}],"incidents":[{"name":"Incident with Actions","status":"investigating"}]}' > "$T/fx/status.json"
expect 3 "hết trần, 0 run, GitHub sự cố ⇒ thoát 3" "Actions=major_outage" env TRE=0 HAN_CHO=0 "$SCRIPT" 3

cr sha4 "{\"name\":\"build\",\"status\":\"in_progress\",\"conclusion\":null,$A}"
expect 2 "check còn chạy ⇒ chờ tới trần (không báo xanh sớm)" "HẾT TRẦN" env HAN_CHO=0 "$SCRIPT" 4
expect 4 "tham số lạ ⇒ thoát 4" - "$SCRIPT" --la

echo "Kết quả: $PASS đạt, $FAILN hỏng"
[[ $FAILN == 0 ]]
