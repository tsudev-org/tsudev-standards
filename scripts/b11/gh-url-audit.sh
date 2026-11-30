#!/usr/bin/env bash
# gh-url-audit.sh - đếm URL còn trỏ tới một chủ sở hữu GitHub cũ (org hoặc tài khoản) trong ~/projects.
# Danh mục "trước bước 5" (TSUMIND_MIGRATION.md mục 0.6.1) và bước 3 của D-19 (mục 0.6.2, GIT_WORKFLOW.md mục 7).
#
#   scripts/b11/gh-url-audit.sh [--owner <tên>]... [--chi-tiet] [thư-mục-gốc]
#     --owner     tên org/tài khoản cũ cần đo; lặp được. Mặc định: tsudev-org
#                 vd. --owner tsudev-tsudev (D-19), --owner b4djl1h
#     --chi-tiet  in thêm từng dòng khớp (tệp:dòng), không chỉ bảng đếm
#     thư-mục     mặc định ~/projects
#
# Bỏ qua: .git, .standards (bản sao chỉ-đọc), logs (lịch sử), CHANGELOG, thư mục build/phụ thuộc, lock.
# Bản gốc ở tsumind-infra/scripts/gh-url-audit.sh chỉ đo tsudev-org; bản này thay thế và đo được nhiều tên.
set -euo pipefail
owners=() detail=0 root=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --owner) owners+=("$2"); shift 2 ;;
    --chi-tiet) detail=1; shift ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    -*) echo "Tham số không hiểu: $1" >&2; exit 2 ;;
    *) root="$1"; shift ;;
  esac
done
[[ ${#owners[@]} -gt 0 ]] || owners=(tsudev-org)
root="${root:-$HOME/projects}"

for o in "${owners[@]}"; do
  [[ "$o" =~ ^[A-Za-z0-9-]+$ ]] || { echo "Tên không hợp lệ: $o" >&2; exit 2; }
done
alt="$(IFS='|'; echo "${owners[*]}")"
# Chỉ khớp dạng URL/đường dẫn GitHub, có ranh giới trước tên (tránh khớp tsudev-org trong tsumind-tsudev-org...).
pat="(github\.com|githubusercontent\.com|api\.github\.com/repos|api\.github\.com/users)[:/]($alt)(/|\b)|(^|[^A-Za-z0-9-])($alt)/[A-Za-z0-9._-]+"
excl=(--exclude-dir=.git --exclude-dir=.standards --exclude-dir=logs --exclude-dir=node_modules --exclude-dir=target
      --exclude-dir=build --exclude-dir=dist --exclude-dir=.dart_tool --exclude-dir=.next --exclude-dir=vendor
      --exclude-dir=third_party --exclude=CHANGELOG.md --exclude='*.lock' --exclude=package-lock.json --exclude=MANIFEST.sha256)

echo "Đo: ${owners[*]} trong $root"
echo
echo "| Repo | Tệp | Dòng |"
echo "|---|---:|---:|"
total=0
for d in "$root"/*/ "$root"/*/*/; do
  [[ -d "$d/.git" ]] || continue   # bỏ worktree (.git là tệp): tránh đếm trùng nhánh tạm
  [[ ! -L "${d%/}" ]] || continue
  lines=$( { grep -rIEc "${excl[@]}" "$pat" "$d" 2>/dev/null || true; } | awk -F: '$NF > 0 {f++; n += $NF} END {print f+0, n+0}')
  read -r nf nl <<<"$lines"
  ((nl > 0)) || continue
  echo "| ${d#"$root"/} | $nf | $nl |"
  total=$((total + nl))
  if [[ $detail == 1 ]]; then
    grep -rIEn "${excl[@]}" "$pat" "$d" 2>/dev/null | sed "s#^$root/#    #" | cut -c1-200 || true
  fi
done
echo
echo "Tổng: $total dòng ($(date +'%H:%M %d/%m/%Y'))."
