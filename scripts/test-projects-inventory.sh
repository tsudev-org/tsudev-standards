#!/usr/bin/env bash
# test-projects-inventory.sh - kiểm scripts/projects-inventory.sh trên cây giả (không chạm ~/projects thật).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
S="$PWD/scripts/projects-inventory.sh"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
dat=0; truot=0
ok()   { if "$@" >/dev/null 2>&1; then dat=$((dat+1)); else echo "TRƯỢT (mong thoát 0): $*"; truot=$((truot+1)); fi; }
sai()  { if "$@" >/dev/null 2>&1; then echo "TRƯỢT (mong thoát khác 0): $*"; truot=$((truot+1)); else dat=$((dat+1)); fi; }

# 1. Tên
for t in tsumind/app-files tsumind/lib-ui-flutter xanuicam/web-cong-thong-tin personal/web-ca-nhan external/app-fork-demo \
         tsumind/game-nuicam3d tsumind/arc-sync tsumind/std-standards tsumind/dist-homebrew-tap tsumind/web-tsu2015; do ok "$S" --kiem-ten "$t"; done
for t in tsufiles tsumind/tsufiles khac/app-files tsumind/App-Files tsumind/app_files tsumind/app-la-ban-a9 tsumind/app-swico-pro3 \
         tsumind/app-tsufiles tsumind/app-files-v2 tsumind/web-demo-tong tsumind/ap-files tsumind/app- "tsumind/app-tệp"; do sai "$S" --kiem-ten "$t"; done

# 2. Kiểm kê cây giả: bố cục mới + mục cũ + worktree + khong-phai-du-an
R="$T/projects"; mkdir -p "$R/tsumind" "$R/logs"
git init -q "$R/tsumind/app-demo"; git -C "$R/tsumind/app-demo" remote add origin "https://user:test-token-not-real@github.com/tsumind-org/tsudemo.git"
git -C "$R/tsumind/app-demo" -c user.email=t@t -c user.name=t commit -q --allow-empty -m init
mkdir -p "$R/tsumind/app-demo/.tsu"; printf '{"v":1,"id":"PRJ-0099","aliases":["tsudemo-cu"],"name":"TsuDemo"}' > "$R/tsumind/app-demo/.tsu/project.json"
git -C "$R/tsumind/app-demo" worktree add -q "$R/tsudemo-wt" 2>/dev/null
git init -q "$R/tsucu"
printf '@AGENTS.md\n' > "$R/CLAUDE.md"
out=$(TSU_PROJECTS_ROOT="$R" TSU_PROJECTS_MAP=/dev/null "$S")
grep -q $'^tsumind/app-demo\trepo\tdung\ttsumind-org/tsudemo' <<<"$out" && dat=$((dat+1)) || { echo "TRƯỢT: repo bố cục mới"; truot=$((truot+1)); }
grep -q $'^tsudemo-wt\tworktree\tkhong' <<<"$out" && dat=$((dat+1)) || { echo "TRƯỢT: worktree cạnh repo"; truot=$((truot+1)); }
grep -q $'^logs\tkhong-phai-du-an' <<<"$out" && dat=$((dat+1)) || { echo "TRƯỢT: thư mục không phải dự án"; truot=$((truot+1)); }
grep -q 'test-token-not-real' <<<"$out" && { echo "TRƯỢT: lộ thông tin đăng nhập trong remote"; truot=$((truot+1)); } || dat=$((dat+1))
grep -q '^CLAUDE.md' <<<"$out" && { echo "TRƯỢT: CLAUDE.md gốc bị tính là mục"; truot=$((truot+1)); } || dat=$((dat+1))
sai env TSU_PROJECTS_ROOT="$R" TSU_PROJECTS_MAP=/dev/null "$S" --tom-tat
ok  env TSU_PROJECTS_ROOT="$R" TSU_PROJECTS_MAP=/dev/null "$S" --tim tsudemo-cu
ok  env TSU_PROJECTS_ROOT="$R" TSU_PROJECTS_MAP=/dev/null "$S" --tim PRJ-0099
sai env TSU_PROJECTS_ROOT="$R" TSU_PROJECTS_MAP=/dev/null "$S" --tim khong-ton-tai-xyz
sai "$S" --tham-so-la

echo "test-projects-inventory: đạt $dat, trượt $truot"
(( truot == 0 ))
