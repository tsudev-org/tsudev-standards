#!/usr/bin/env bash
# ci-cho.sh - chờ CI theo SHA tới khi XONG, tự xử lý sự cố GitHub Actions/Webhooks, in kết luận gọn (AGENT_PROTOCOL 4.3.2).
# Gộp: tsulink `scripts/ci-cho.sh` (KN3), tsufiles `tools/kich-lai-ci.sh` (KN2), tsumind `scripts/cho-ci.sh` (KN2) - 03/12/2026.
#
# Chạy MỘT lần trong tiến trình nền (Bash run_in_background) - tiến trình tự báo khi thoát; agent KHÔNG vòng echo/sleep.
#
# Cách dùng:
#   .standards/scripts/ci-cho.sh                 # commit HEAD của nhánh hiện tại
#   .standards/scripts/ci-cho.sh 192 193         # một hoặc nhiều PR
#   .standards/scripts/ci-cho.sh <SHA>           # một commit (không tự dispatch được vì không biết nhánh)
#   .standards/scripts/ci-cho.sh --tat-ca        # mọi PR mở của tài khoản agent (thay `kich-lai-ci.sh`)
#   .standards/scripts/ci-cho.sh --khong-kich 192  # chỉ chờ + chẩn đoán, không dispatch
#
# Mỗi nhịp (NHIP giây, mặc định 60), với từng đích:
#   1. Đọc check-run của app `github-actions` gắn SHA (`commits/<sha>/check-runs`) - KHÔNG dùng `gh pr checks --watch` (đọc bảng check
#      của PR qua webhook, báo "no checks reported" và thoát ngay khi GitHub sự cố) và KHÔNG dùng bộ lọc `actions/runs?head_sha=` (trễ
#      đúng lúc sự cố). Check của ứng dụng ngoài (GitGuardian, CodeQL default) không được tính là "CI đã chạy".
#   2. Chưa có check nào sau TRE giây (mặc định 600) ⇒ tra githubstatus.com, in trạng thái, rồi gọi `gh workflow run <wf> --ref <nhánh>`
#      MỘT lần cho SHA đó với mọi workflow có cả `workflow_dispatch:` và `pull_request` (đo 03/12/2026: dispatch đi qua API,
#      không qua hàng đợi webhook, tạo run ngay cả lúc Actions `major_outage`; run gắn SHA đầu nhánh nên ruleset tính).
#      Đặt CI_CHO_WORKFLOWS="ci.yml security.yml" để chỉ định tay.
#   3. Mọi đích có check và không còn check nào chạy ⇒ in kết luận; đỏ ⇒ in tên job + dòng lỗi/test hỏng (không mở log dài).
#
# Mã thoát: 0 mọi check xanh · 1 có check đỏ · 2 hết trần HAN_CHO (mặc định 5400 giây) · 3 hết trần, không có run nào VÀ GitHub đang
#           sự cố (chạy lại sau khi githubstatus hết sự cố) · 4 lỗi dùng/công cụ.
# CẤM (script không bao giờ làm, agent cũng không): commit rỗng, đóng/mở PR lặp, `gh pr merge --admin`, thêm `bypass_actors`, tắt check
# bắt buộc, nhờ phiên khác duyệt/gộp hộ.
# Token: GH_TOKEN có sẵn thì dùng; không thì `gh auth token --user $GH_USER` (mặc định tsudev-tsudev) - không bao giờ in token.
set -euo pipefail

HAN_CHO="${HAN_CHO:-5400}"
NHIP="${NHIP:-60}"
TRE="${TRE:-600}"
GH_USER="${GH_USER:-tsudev-tsudev}"
KICH=1
TAT_CA=0
DICH=()
for a in "$@"; do
  case "$a" in
    --khong-kich) KICH=0 ;;
    --tat-ca) TAT_CA=1 ;;
    -h|--help) sed -n '2,30p' "$0"; exit 0 ;;
    -*) echo "ci-cho: tham số lạ: $a" >&2; exit 4 ;;
    *) DICH+=("$a") ;;
  esac
done
for c in gh git curl python3; do
  command -v "$c" >/dev/null 2>&1 || { echo "ci-cho: thiếu $c" >&2; exit 4; }
done
if [[ -z "${GH_TOKEN:-}" ]]; then
  GH_TOKEN="$(gh auth token --user "$GH_USER" 2>/dev/null || gh auth token 2>/dev/null || true)"
fi
[[ -n "$GH_TOKEN" ]] || { echo "ci-cho: không lấy được token gh" >&2; exit 4; }
export GH_TOKEN
REPO="${REPO:-$(gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null || true)}"
[[ -n "$REPO" ]] || { echo "ci-cho: không xác định được REPO (đặt REPO=org/ten)" >&2; exit 4; }

if (( TAT_CA )); then
  toi=$(gh api user --jq .login)
  mapfile -t DICH < <(gh api "repos/$REPO/pulls?state=open&per_page=100" --jq ".[] | select(.user.login == \"$toi\") | .number")
  (( ${#DICH[@]} )) || { echo "ci-cho: $REPO không có PR mở của $toi"; exit 0; }
fi
(( ${#DICH[@]} )) || DICH=(HEAD)

# Workflow dispatch được: có workflow_dispatch và chạy cho PR (tạo check bắt buộc). Đọc từ cây làm việc (cùng nhánh với đích thường gặp).
workflows() {
  if [[ -n "${CI_CHO_WORKFLOWS:-}" ]]; then
    printf '%s\n' $CI_CHO_WORKFLOWS
    return
  fi
  local top; top=$(git rev-parse --show-toplevel 2>/dev/null) || return 0
  local f
  for f in "$top"/.github/workflows/*.yml "$top"/.github/workflows/*.yaml; do
    [[ -f "$f" ]] || continue
    grep -qE '^\s*workflow_dispatch\s*:' "$f" || continue
    grep -qE '^\s*pull_request\s*:|^on:\s*\[?.*\bpull_request\b' "$f" || continue
    basename "$f"
  done
}

su_co_github() { # in một dòng khi có thành phần liên quan không operational hoặc sự cố chưa giải quyết; im lặng khi ổn
  curl -fsS --max-time 15 https://www.githubstatus.com/api/v2/summary.json 2>/dev/null | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
quan_trong = {"Actions", "Webhooks", "Pull Requests", "API Requests", "Git Operations"}
loi = ["%s=%s" % (c["name"], c["status"]) for c in d["components"] if c["name"] in quan_trong and c["status"] != "operational"]
su_co = ["sự cố: " + i["name"] for i in d.get("incidents", []) if i.get("status") != "resolved"]
if loi or su_co:
    print("GitHub đang sự cố: " + "; ".join(loi + su_co))
' 2>/dev/null || echo "không đọc được githubstatus.com"
}

giai() { # giai <đích> ⇒ "sha nhánh" (nhánh "-" khi không biết)
  local d="$1"
  if [[ "$d" =~ ^[0-9]+$ ]]; then
    gh api "repos/$REPO/pulls/$d" --jq '.head.sha + " " + .head.ref' 2>/dev/null
  elif [[ "$d" == HEAD ]]; then
    echo "$(git rev-parse HEAD) $(git rev-parse --abbrev-ref HEAD)"
  else
    echo "$d -"
  fi
}

tom_tat() { # tom_tat <sha> ⇒ "tổng chưa_xong đỏ" của check-run github-actions
  gh api "repos/$REPO/commits/$1/check-runs?per_page=100" --jq '
    [.check_runs[] | select(.app.slug == "github-actions")] as $r
    | "\($r | length) \([$r[] | select(.status != "completed")] | length) \([$r[] | select(.conclusion == "failure" or .conclusion == "timed_out" or .conclusion == "cancelled" or .conclusion == "action_required")] | length)"' 2>/dev/null || echo "0 0 0"
}

in_loi() { # in_loi <sha>: tên job đỏ + dòng lỗi/test hỏng (đủ để sửa mà không mở log dài)
  gh api "repos/$REPO/commits/$1/check-runs?per_page=100" --jq '
    .check_runs[] | select(.app.slug == "github-actions")
    | select(.conclusion == "failure" or .conclusion == "timed_out" or .conclusion == "cancelled" or .conclusion == "action_required")
    | "  - \(.name) [\(.conclusion)] \(.html_url)"'
  local run
  for run in $(gh api "repos/$REPO/actions/runs?head_sha=$1&per_page=50" --jq '.workflow_runs[] | select(.conclusion == "failure") | .id' 2>/dev/null); do
    gh run view "$run" -R "$REPO" --log-failed 2>/dev/null | sed 's/^.*Z //' |
      grep -E '^\s*(FAIL|✕|not ok|Tests:|Test Suites:|error(\[E[0-9]+\])?:|LỖI|TRƯỢT|HỎNG)|● .* › |##\[error\]|panicked at' |
      sort -u | head -25 || true
  done
}

echo "ci-cho: $REPO, đích: ${DICH[*]} (trần ${HAN_CHO}s, tự dispatch sau ${TRE}s: $([[ $KICH == 1 ]] && echo có || echo không))"
declare -A THAY_LUC=() DA_KICH=() KQ=()
bat_dau=$SECONDS
da_bao=0
while :; do
  troi=$((SECONDS - bat_dau))
  xong=0
  khong_run=0
  for d in "${DICH[@]}"; do
    read -r sha nhanh < <(giai "$d")
    [[ -n "${sha:-}" ]] || { echo "ci-cho: không giải được đích $d" >&2; exit 4; }
    read -r tong chua do < <(tom_tat "$sha")
    if (( tong > 0 && chua == 0 )); then
      KQ[$d]="$sha $tong $do"
      xong=$((xong + 1))
      continue
    fi
    if (( tong == 0 )); then
      khong_run=$((khong_run + 1))
      : "${THAY_LUC[$sha]:=$SECONDS}"
      if (( SECONDS - THAY_LUC[$sha] >= TRE )) && [[ -z "${DA_KICH[$sha]:-}" ]]; then
        DA_KICH[$sha]=1
        tin=$(su_co_github)
        echo "ci-cho: $d (${sha:0:12}) chưa có check github-actions sau ${TRE}s. ${tin:-GitHub không báo sự cố ⇒ xem 'on:'/paths-ignore/quyền Actions.}"
        if (( KICH )) && [[ "$nhanh" != - ]]; then
          mapfile -t wfs < <(workflows)
          (( ${#wfs[@]} )) || echo "ci-cho: không có workflow nào khai workflow_dispatch ⇒ không tự kích được (thêm 'workflow_dispatch:' - GIT_WORKFLOW 4.6)."
          for wf in "${wfs[@]}"; do
            if gh workflow run "$wf" -R "$REPO" --ref "$nhanh" >/dev/null 2>&1; then
              echo "ci-cho: đã dispatch $wf --ref $nhanh"
            else
              echo "ci-cho: KHÔNG dispatch được $wf --ref $nhanh (nhánh thiếu workflow_dispatch hoặc API lỗi)"
            fi
          done
        fi
      fi
    fi
  done
  (( xong == ${#DICH[@]} )) && break
  if (( troi >= HAN_CHO )); then
    tin=$(su_co_github)
    if (( khong_run > 0 )) && [[ -n "$tin" && "$tin" != "không đọc được githubstatus.com" ]]; then
      echo "ci-cho: HẾT TRẦN ${HAN_CHO}s, $khong_run đích không có run. $tin"
      exit 3
    fi
    echo "ci-cho: HẾT TRẦN ${HAN_CHO}s - xong $xong/${#DICH[@]} đích"
    exit 2
  fi
  if (( troi >= TRE * 2 && da_bao == 0 )); then
    da_bao=1
    echo "ci-cho: $(date +%H:%M) đang chờ, xong $xong/${#DICH[@]} đích. $(su_co_github)"
  fi
  sleep "$NHIP"
done

ma=0
for d in "${DICH[@]}"; do
  read -r sha tong do <<<"${KQ[$d]}"
  if (( do == 0 )); then
    echo "ci-cho: XANH $d (${sha:0:12}) - $tong check github-actions"
  else
    echo "ci-cho: ĐỎ $d (${sha:0:12}) - $do/$tong check hỏng:"
    in_loi "$sha"
    ma=1
  fi
done
exit "$ma"
