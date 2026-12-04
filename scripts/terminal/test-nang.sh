#!/usr/bin/env bash
# test-nang.sh - test scripts/terminal/nang theo 8 ca của phiếu KN-0012 mục 8. Chạy: bash scripts/terminal/test-nang.sh
# Ca: chạy nối tiếp, giữ mã thoát, gọi lồng, stdin, hết hạn chờ = 75, tiến trình nền không giữ khoá, TERM và Ctrl+C nhả khoá
# không sót tiến trình, vượt trần RAM = 137. Dùng khoá riêng (NANG_KHOA), không đụng khoá thật của máy.
# Cần systemd --user (máy WSL có linger); thiếu thì BỎ QUA - runner CI thường không có phiên systemd người dùng.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
NANG="$HERE/nang"
command -v flock >/dev/null 2>&1 || { echo "BỎ QUA: thiếu flock"; exit 0; }
systemd-run --user --scope --quiet --collect true >/dev/null 2>&1 || { echo "BỎ QUA: không có systemd --user"; exit 0; }

T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export NANG_KHOA="$T/nang.lock"
unset NANG_GIU
PASS=0; FAILN=0
ok()  { PASS=$((PASS+1)); echo "  ĐẠT  $1"; }
bad() { FAILN=$((FAILN+1)); echo "  TRƯỢT $1"; }
khoa_tu_do() { flock -n "$NANG_KHOA" true; }

echo "1. Hai lệnh gọi cùng lúc chạy nối tiếp"
"$NANG" sh -c "echo A1 >> '$T/thu-tu'; sleep 2; echo A2 >> '$T/thu-tu'" 2>/dev/null &
a=$!; sleep 0.5
"$NANG" sh -c "echo B >> '$T/thu-tu'" 2> "$T/b.err"
wait "$a"
if [[ "$(tr '\n' ' ' < "$T/thu-tu")" == "A1 A2 B " ]] && grep -q 'đang chờ lượt' "$T/b.err"; then ok "nối tiếp, in 'đang chờ lượt'"
else bad "thứ tự '$(tr '\n' ' ' < "$T/thu-tu")', stderr: $(cat "$T/b.err")"; fi

echo "2. Giữ nguyên mã thoát của lệnh"
"$NANG" sh -c 'exit 7'; ma=$?
[[ $ma -eq 7 ]] && ok "mã 7 giữ nguyên" || bad "mong 7, nhận $ma"

echo "3. Gọi lồng nhau không kẹt khoá"
timeout 20 "$NANG" "$NANG" -c 1 sh -c 'exit 0'; ma=$?
[[ $ma -eq 0 ]] && ok "nang trong nang chạy thẳng" || bad "mã $ma (75 = kẹt khoá)"

echo "4. Truyền stdin cho lệnh"
ra="$(echo xin-chao | "$NANG" cat)"
[[ "$ra" == xin-chao ]] && ok "stdin tới lệnh" || bad "nhận '$ra'"

echo "5. Hết hạn chờ = 75, lệnh chưa chạy"
flock "$NANG_KHOA" sleep 4 & g=$!; sleep 0.5
"$NANG" -c 1 touch "$T/da-chay" 2> "$T/c.err"; ma=$?
wait "$g"
if [[ $ma -eq 75 && ! -e "$T/da-chay" ]] && grep -q 'CHƯA chạy' "$T/c.err"; then ok "mã 75, lệnh không chạy"
else bad "mã $ma, đã chạy: $([[ -e "$T/da-chay" ]] && echo có || echo không)"; fi

echo "6. Tiến trình nền của build không giữ khoá"
"$NANG" sh -c "sleep 30 >/dev/null 2>&1 & echo \$! > '$T/nen.pid'"
if khoa_tu_do; then ok "khoá nhả dù tiến trình nền còn chạy"; else bad "khoá bị tiến trình nền giữ"; fi
kill "$(cat "$T/nen.pid")" 2>/dev/null

echo "7. TERM và Ctrl+C nhả khoá, không sót tiến trình"
set -m
for tin_hieu in TERM INT; do
  dau="31.$RANDOM"
  "$NANG" sleep "$dau" & p=$!; sleep 1
  if [[ $tin_hieu == INT ]]; then kill -INT -- "-$p"; else kill -TERM "$p"; fi   # Ctrl+C = INT cho cả nhóm tiến trình
  wait "$p" 2>/dev/null; sleep 1
  if khoa_tu_do && ! pgrep -f "sleep $dau" >/dev/null; then ok "$tin_hieu: khoá nhả, không sót 'sleep'"
  else bad "$tin_hieu: khoá còn giữ hoặc sót tiến trình"; fi
done
set +m

echo "8. Vượt trần RAM bị giết, mã 137"
if command -v python3 >/dev/null 2>&1; then
  "$NANG" -r 64M python3 -c 'b = b"x" * (512 * 1024 * 1024)' 2> "$T/r.err"; ma=$?
  if [[ $ma -eq 137 ]] && grep -q 'trần RAM' "$T/r.err"; then ok "mã 137, báo trần RAM"; else bad "mã $ma"; fi
else echo "  BỎ QUA: thiếu python3"; fi

echo "Kết quả: $PASS đạt, $FAILN trượt"
[[ $FAILN -eq 0 ]]
