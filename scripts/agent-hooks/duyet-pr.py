#!/usr/bin/env python3
"""duyet-pr.py - agent tự Approve + gộp PR của máy qua rào chắn TẤT ĐỊNH (ADR-0015, ADR-0020; chủ dự án ủy quyền 03 + 04/12/2026).

Chủ dự án ủy quyền agent tự Approve (không thao tác tay) để duyệt + gộp nhanh và chính xác. Lệnh Approve trần
(`GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review ...`) bị bộ phân loại Claude Code chặn và không có rào chắn máy
⇒ thay bằng công cụ này: chủ dự án CÀI vào `~/.claude/hooks/` (agent không ghi được - hook `quyen-guard.py` + deny `Edit`) và cho
phép đúng một quy tắc `Bash(python3 ~/.claude/hooks/duyet-pr.py *)`. Agent không sửa được rào chắn ⇒ không tự nới được.

Rào chắn (thiếu một ⇒ KHÔNG Approve):
  1. `kiem-tai-khoan-may.sh` (cạnh tệp này) OK - tài khoản active là `agent`.
  2. `kiem-tai-khoan-may.sh --pr <n> --repo <o/r>` thoát 0 - PR của máy (tác giả `agent`, mọi commit của tài khoản trên máy).
  3. PR mở, không nháp, không xung đột (`mergeable_state` khác `dirty`); tác giả khác người duyệt.
  4. Mọi check trên head SHA xong và đạt (`success`/`neutral`/`skipped`), có ít nhất một check. Ngoại lệ DUY NHẤT: check có tên
     trong `.github/check-ghim-duyet.txt` đọc từ NHÁNH MẶC ĐỊNH (không phải từ PR) - check đòi lượt duyệt đúng head SHA (ADR-0014 2.4.1).
  5. Làn C (ADR-0020, thay nhóm DỪNG của ADR-0014 2.3): ruleset, CODEOWNERS, khoá/chứng thư, cấu hình ký/updater/deploy/phát hành
     (trừ tài liệu `.md`/`.txt`), quyền/hook Claude Code, bản gốc hook agent (gồm chính tệp này); workflow THÊM dòng `permissions:`,
     `secrets.`, `environment:`, `pull_request_target`, `workflow_run`, hoặc `uses:` action chưa có trong phần bị thay của diff
     ⇒ bắt buộc CẢ `--da-ra` lẫn `--ra-doc-lap "<kết luận của subagent model opus rà độc lập>"` (mỗi cái >= 40 ký tự).
  6. PR chạm tệp nhạy cảm còn lại (làn B) ⇒ bắt buộc `--da-ra "<kết luận rà sâu>"` (>= 40 ký tự), ghi vào nội dung Approve.
  7. PR không phải của máy (tác giả hoặc commit của tài khoản ngoài máy) ⇒ thoát 4: KHÔNG Approve, BÁO NGAY chủ dự án.
  8. --gop chỉ khi nhánh đích là nhánh mặc định (KN-0024: PR xếp chồng gộp nhầm vào nhánh gốc); gộp xong kiểm commit gộp là tổ tiên
     của nhánh mặc định.
--gop: Approve xong thì gộp luôn bằng tài khoản `agent`, ghim đúng head SHA đã kiểm (`sha`), cách gộp theo cài đặt repo (squash, rồi
merge), rồi xoá nhánh nguồn cùng repo. Gộp qua công cụ để lệnh khớp đúng một quy tắc `allow`; không bao giờ `--admin`/bypass.
Approve gắn đúng head SHA đã kiểm (`commit_id`) ⇒ có commit mới chen vào thì GitHub không tính lượt duyệt này cho commit đó.
Nhật ký kiểm toán: `~/.local/share/tsumind/duyet-pr.log` (TSV, không bí mật). Token người duyệt chỉ nằm trong biến môi trường của
tiến trình con, không in.

Chạy:  python3 ~/.claude/hooks/duyet-pr.py --repo <o/r> --pr <n> [--da-ra "<kết luận>"] [--ra-doc-lap "<kết luận>"] [--gop] [--thu]
       --thu: chỉ kiểm rào chắn, không Approve, không gộp.
Mã thoát: 0 đã Approve (và đã gộp nếu --gop; hoặc --thu đạt), 1 trượt rào chắn / GitHub từ chối gộp, 2 lỗi dùng/mạng,
          4 PR của tài khoản ngoài máy - báo ngay chủ dự án.
"""
from __future__ import annotations

import argparse
import base64
import json
import os
import re
import subprocess
import sys
import time

NGUOI_DUYET = "nguyentrangtinhsu"
TAI_KHOAN_AGENT = "tsumind-tsudev"
HERE = os.path.dirname(os.path.abspath(__file__))
KIEM = os.path.join(HERE, "kiem-tai-khoan-may.sh")
NHAT_KY = os.path.expanduser("~/.local/share/tsumind/duyet-pr.log")
CHECK_DAT = {"success", "neutral", "skipped"}
LOAI_DUNG = ("ruleset", "CODEOWNERS", "khoá/chứng thư", "deploy/updater/ký", "phát hành/ký/updater", "quyền/hook Claude Code",
             "hook bảo mật agent")
LOAI_DUNG_TRU_TAI_LIEU = ("deploy/updater/ký", "phát hành/ký/updater")
WF_DUNG = re.compile(r"^\s*(permissions\s*:|environment\s*:)|secrets\.|pull_request_target|workflow_run")
USES = re.compile(r"^\s*-?\s*uses\s*:\s*['\"]?([^@'\"\s]+)@")


class TruotRaoChan(Exception):
    """Trượt rào chắn (mã 1) hoặc nhóm DỪNG (mã 3)."""

    def __init__(self, ly_do: str, ma: int = 1):
        super().__init__(ly_do)
        self.ma = ma


def chay(cmd: list[str], token_user: str | None = None, nhap: str | None = None) -> tuple[int, str]:
    """Chạy lệnh, trả (mã thoát, stdout). token_user: đặt GH_TOKEN của nhãn đó cho tiến trình con (không in)."""
    env = dict(os.environ)
    if token_user:
        r = subprocess.run(["gh", "auth", "token", "--user", token_user], capture_output=True, text=True)
        if r.returncode != 0 or not r.stdout.strip():
            raise TruotRaoChan(f"không lấy được token nhãn {token_user} (gh auth)", 2)
        env["GH_TOKEN"] = r.stdout.strip()
    r = subprocess.run(cmd, capture_output=True, text=True, env=env, input=nhap)
    return r.returncode, r.stdout


def gh_json(path: str, user: str = TAI_KHOAN_AGENT):
    ma, out = chay(["gh", "api", "-H", "Accept: application/vnd.github+json", path], token_user=user)
    if ma != 0:
        raise TruotRaoChan(f"gh api {path} lỗi (mã {ma})", 2)
    return json.loads(out or "null")


def phan_loai_tep(tep: list[str]) -> dict[str, str]:
    """Tệp nhạy cảm -> lý do, theo `kiem-tai-khoan-may.sh --tep-nhay-cam` (một nguồn sự thật)."""
    _, out = chay(["bash", KIEM, "--tep-nhay-cam"], nhap="\n".join(tep) + "\n")
    kq = {}
    for dong in out.splitlines():
        m = re.match(r"^NHẠY CẢM \((.+)\): (.+)$", dong.strip())
        if m:
            kq[m.group(2)] = m.group(1)
    return kq


def tach_diff(diff: str) -> dict[str, tuple[list[str], list[str]]]:
    """Tệp -> (dòng thêm, dòng bỏ)."""
    kq: dict[str, tuple[list[str], list[str]]] = {}
    hien = None
    for dong in diff.splitlines():
        if dong.startswith("diff --git "):
            m = re.match(r"diff --git a/(.+) b/(.+)$", dong)
            hien = m.group(2) if m else None
            if hien:
                kq.setdefault(hien, ([], []))
        elif hien and dong.startswith("+") and not dong.startswith("+++"):
            kq[hien][0].append(dong[1:])
        elif hien and dong.startswith("-") and not dong.startswith("---"):
            kq[hien][1].append(dong[1:])
    return kq


def la_workflow(p: str) -> bool:
    return bool(re.search(r"(^|/)\.github/(workflows|actions)/", p))


def kiem_dung(nhay: dict[str, str], dien: dict[str, tuple[list[str], list[str]]]) -> list[str]:
    """Danh sách lý do thuộc nhóm DỪNG ADR-0014 2.3."""
    ly_do = []
    for p, loai in sorted(nhay.items()):
        if any(k in loai for k in LOAI_DUNG):
            if any(k in loai for k in LOAI_DUNG_TRU_TAI_LIEU) and p.lower().endswith((".md", ".txt")):
                continue
            ly_do.append(f"{p}: {loai}")
    for p, (them, bo) in sorted(dien.items()):
        if not la_workflow(p):
            continue
        action_cu = {m.group(1) for d in bo if (m := USES.match(d))}
        for d in them:
            if WF_DUNG.search(d):
                ly_do.append(f"{p}: workflow thêm `{d.strip()[:80]}` (quyền/bí mật/environment/trigger nguy hiểm)")
            m = USES.match(d)
            if m and not m.group(1).startswith("./") and m.group(1) not in action_cu:
                ly_do.append(f"{p}: action mới `{m.group(1)}`")
    return ly_do


def check_ghim_duyet(repo: str, nhanh_mac_dinh: str) -> set[str]:
    try:
        d = gh_json(f"repos/{repo}/contents/.github/check-ghim-duyet.txt?ref={nhanh_mac_dinh}")
    except TruotRaoChan:
        return set()
    if not isinstance(d, dict) or "content" not in d:
        return set()
    txt = base64.b64decode(d["content"]).decode("utf-8", "replace")
    return {s.strip() for s in txt.splitlines() if s.strip() and not s.lstrip().startswith("#")}


def kiem_check(repo: str, sha: str, mien: set[str]) -> None:
    d = gh_json(f"repos/{repo}/commits/{sha}/check-runs?per_page=100")
    runs = d.get("check_runs", [])
    if d.get("total_count", len(runs)) > len(runs):
        raise TruotRaoChan(f"hơn {len(runs)} check - công cụ không đọc hết, chủ dự án duyệt tay")
    stt = gh_json(f"repos/{repo}/commits/{sha}/status").get("statuses", [])
    if not runs and not stt:
        raise TruotRaoChan("head SHA chưa có check nào - chờ CI")
    xau = []
    for r in runs:
        ten = r.get("name", "")
        if r.get("status") != "completed":
            if ten not in mien:
                xau.append(f"{ten}: đang chạy")
        elif r.get("conclusion") not in CHECK_DAT and ten not in mien:
            xau.append(f"{ten}: {r.get('conclusion')}")
    for s in stt:
        if s.get("state") != "success" and s.get("context") not in mien:
            xau.append(f"{s.get('context')}: {s.get('state')}")
    if xau:
        raise TruotRaoChan("check chưa xanh: " + "; ".join(xau[:8]))


def ghi_nhat_ky(repo: str, pr: int, sha: str, kq: str, ly_do: str) -> None:
    try:
        os.makedirs(os.path.dirname(NHAT_KY), mode=0o700, exist_ok=True)
        with open(NHAT_KY, "a", encoding="utf-8") as f:
            f.write("\t".join([time.strftime("%Y-%m-%dT%H:%M:%S%z"), repo, str(pr), sha[:12], kq, ly_do.replace("\t", " ")[:300]]) + "\n")
    except OSError:
        pass


def duyet(repo: str, pr: int, da_ra: str, thu: bool, ra_doc_lap: str = "", gop: bool = False) -> tuple[str, str]:
    """Kiểm mọi rào chắn rồi Approve. Trả (sha, nội dung). Trượt ⇒ TruotRaoChan."""
    ma, _ = chay(["bash", KIEM])
    if ma != 0:
        raise TruotRaoChan("kiem-tai-khoan-may.sh không OK (tài khoản active sai / danh sách lệch)")
    ma, _ = chay(["bash", KIEM, "--pr", str(pr), "--repo", repo])
    if ma != 0:
        raise TruotRaoChan("PR của tài khoản ngoài máy (kiem-tai-khoan-may.sh --pr thoát khác 0) - KHÔNG Approve, BÁO NGAY chủ dự án "
                           "(AGENT_PROTOCOL 6.3.1 điểm 5)", 4)
    p = gh_json(f"repos/{repo}/pulls/{pr}")
    if p.get("state") != "open" or p.get("draft"):
        raise TruotRaoChan("PR không mở hoặc còn nháp")
    if (p.get("user") or {}).get("login") == NGUOI_DUYET:
        raise TruotRaoChan("tác giả PR trùng người duyệt")
    if p.get("mergeable_state") == "dirty":
        raise TruotRaoChan("PR xung đột với nhánh đích - cập nhật nhánh trước")
    sha = p["head"]["sha"]
    mac_dinh = (p.get("base", {}).get("repo") or {}).get("default_branch") or "main"
    dich = (p.get("base") or {}).get("ref") or mac_dinh
    if gop and dich != mac_dinh:
        raise TruotRaoChan(f"--gop từ chối: nhánh đích `{dich}` khác nhánh mặc định `{mac_dinh}` (PR xếp chồng - KN-0024). Gộp PR gốc, "
                           "chờ PR này đổi đích sang nhánh mặc định + CI chạy lại rồi mới gộp")
    kiem_check(repo, sha, check_ghim_duyet(repo, mac_dinh))
    ma, diff = chay(["gh", "pr", "diff", str(pr), "--repo", repo], token_user=TAI_KHOAN_AGENT)
    if ma != 0:
        raise TruotRaoChan("không đọc được diff PR", 2)
    dien = tach_diff(diff)
    nhay = phan_loai_tep(list(dien))
    dung = kiem_dung(nhay, dien)
    if dung and (len(da_ra.strip()) < 40 or len(ra_doc_lap.strip()) < 40):
        raise TruotRaoChan("làn C ADR-0020 - cần --da-ra VÀ --ra-doc-lap (kết luận subagent opus rà độc lập), mỗi cái >= 40 ký tự: "
                           + "; ".join(dung[:8]))
    if nhay and len(da_ra.strip()) < 40:
        raise TruotRaoChan(f"PR chạm {len(nhay)} tệp nhạy cảm (làn B) - cần --da-ra \"<kết luận rà sâu, >= 40 ký tự>\"")
    noi_dung = (f"Approve qua duyet-pr.py (ADR-0015, ADR-0020) tại {sha[:12]}: PR của máy, check xanh"
                + (f"; làn C ({'; '.join(dung[:4])}) - rà độc lập: {ra_doc_lap.strip()}" if dung else "")
                + (f"; làn B {len(nhay)} tệp nhạy cảm - đã rà: {da_ra.strip()}" if nhay else "; không tệp nhạy cảm")
                + (f". {da_ra.strip()}" if da_ra.strip() and not nhay else ""))
    if thu:
        return sha, noi_dung
    ma, _ = chay(["gh", "api", "-X", "POST", f"repos/{repo}/pulls/{pr}/reviews", "-f", "event=APPROVE", "-f", f"commit_id={sha}",
                  "-f", f"body={noi_dung}"], token_user=NGUOI_DUYET)
    if ma != 0:
        raise TruotRaoChan("GitHub từ chối lượt Approve (quyền người duyệt / PR đổi)", 2)
    return sha, noi_dung


def gop(repo: str, pr: int, sha: str) -> str:
    """Gộp PR đã Approve bằng tài khoản agent, ghim head SHA. Trả cách gộp. GitHub từ chối ⇒ TruotRaoChan(1)."""
    r = gh_json(f"repos/{repo}")
    cach = next((c for c, k in (("squash", "allow_squash_merge"), ("merge", "allow_merge_commit"), ("rebase", "allow_rebase_merge"))
                 if r.get(k, c != "rebase")), "merge")
    ma, out = chay(["gh", "api", "-X", "PUT", f"repos/{repo}/pulls/{pr}/merge", "-f", f"sha={sha}", "-f", f"merge_method={cach}"],
                   token_user=TAI_KHOAN_AGENT)
    if ma != 0:
        raise TruotRaoChan("đã Approve nhưng GitHub từ chối gộp (nhánh cũ so với main, thiếu check bắt buộc, head đổi) - "
                           "gh pr update-branch rồi chạy lại; KHÔNG --admin")
    try:
        sha_gop = (json.loads(out or "{}") or {}).get("sha") or ""
    except ValueError:
        sha_gop = ""
    mac_dinh = r.get("default_branch") or "main"
    if sha_gop:
        ss = gh_json(f"repos/{repo}/compare/{sha_gop}...{mac_dinh}").get("status")
        if ss not in ("identical", "ahead"):
            raise TruotRaoChan(f"đã gộp nhưng commit gộp {sha_gop[:12]} KHÔNG nằm trong `{mac_dinh}` (so sánh: {ss}) - kiểm ngay "
                               "(KN-0024), đưa lại mã lên nhánh mặc định")
    p = gh_json(f"repos/{repo}/pulls/{pr}")
    head = p.get("head") or {}
    if (head.get("repo") or {}).get("full_name") == repo and head.get("ref"):
        chay(["gh", "api", "-X", "DELETE", f"repos/{repo}/git/refs/heads/{head['ref']}"], token_user=TAI_KHOAN_AGENT)
    return cach


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Agent tự Approve PR của máy qua rào chắn tất định (ADR-0015).")
    ap.add_argument("--repo", required=True)
    ap.add_argument("--pr", required=True, type=int)
    ap.add_argument("--da-ra", default="", help="kết luận rà sâu (bắt buộc khi PR chạm tệp nhạy cảm)")
    ap.add_argument("--ra-doc-lap", default="", help="kết luận rà độc lập của subagent opus (bắt buộc ở làn C)")
    ap.add_argument("--gop", action="store_true", help="Approve xong thì gộp luôn (ghim head SHA, xoá nhánh)")
    ap.add_argument("--thu", action="store_true", help="chỉ kiểm rào chắn, không Approve, không gộp")
    a = ap.parse_args(argv)
    if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", a.repo):
        print("LỖI: --repo phải dạng owner/repo", file=sys.stderr)
        return 2
    try:
        sha, noi_dung = duyet(a.repo, a.pr, a.da_ra, a.thu, a.ra_doc_lap, a.gop)
    except TruotRaoChan as e:
        nhan = {1: "TRƯỢT", 2: "LỖI", 4: "NGOÀI-MÁY"}.get(e.ma, "TRƯỢT")
        print(f"{nhan}: {e}", file=sys.stderr)
        ghi_nhat_ky(a.repo, a.pr, "-", nhan, str(e))
        return e.ma
    ghi_nhat_ky(a.repo, a.pr, sha, "THU-DAT" if a.thu else "APPROVE", noi_dung)
    print(("ĐẠT (thử, chưa Approve): " if a.thu else "ĐÃ APPROVE: ") + f"{a.repo}#{a.pr} @ {sha[:12]}")
    if a.gop and not a.thu:
        try:
            cach = gop(a.repo, a.pr, sha)
        except TruotRaoChan as e:
            print(f"TRƯỢT GỘP: {e}", file=sys.stderr)
            ghi_nhat_ky(a.repo, a.pr, sha, "GOP-TRUOT", str(e))
            return e.ma
        ghi_nhat_ky(a.repo, a.pr, sha, "GOP", cach)
        print(f"ĐÃ GỘP ({cach}): {a.repo}#{a.pr} @ {sha[:12]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
