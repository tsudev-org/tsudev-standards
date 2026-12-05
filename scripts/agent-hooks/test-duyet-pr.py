#!/usr/bin/env python3
"""test-duyet-pr.py - kiểm thử duyet-pr.py bằng dữ liệu giả (không gọi GitHub, không đọc token).

Thay hàm `chay` của mô-đun bằng bộ giả trả kết quả theo lệnh. Chạy: python3 scripts/agent-hooks/test-duyet-pr.py
"""
import base64
import importlib.util
import json
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("duyet_pr", os.path.join(HERE, "duyet-pr.py"))
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
m.NHAT_KY = os.path.join(tempfile.mkdtemp(), "duyet-pr.log")
m.KIEM = os.path.join(os.path.dirname(HERE), "kiem-tai-khoan-may.sh")  # phân loại tệp thật (không cần mạng)

SHA = "a" * 40


def diff_cua(tep: dict) -> str:
    out = []
    for p, (them, bo) in tep.items():
        out.append(f"diff --git a/{p} b/{p}\n--- a/{p}\n+++ b/{p}\n@@ -1 +1 @@")
        out += [f"-{d}" for d in bo] + [f"+{d}" for d in them]
    return "\n".join(out) + "\n"


def ca(ten, mong, *, may=0, pr_may=0, pr=None, runs=None, statuses=None, tep=None, ghim=None, da_ra="", reviews_rc=0, ra_doc_lap="", gop=False, merge_rc=0, so_sanh="identical"):
    pr = pr or {"state": "open", "draft": False, "user": {"login": "tsumind-tsudev"}, "mergeable_state": "clean",
                "head": {"sha": SHA}, "base": {"repo": {"default_branch": "main"}}}
    runs = [{"name": "build", "status": "completed", "conclusion": "success"}] if runs is None else runs
    tep = {"src/a.ts": (["x"], ["y"])} if tep is None else tep
    goi = []
    kiem_that = m.chay.__wrapped__ if hasattr(m.chay, "__wrapped__") else None

    def gia(cmd, token_user=None, nhap=None):
        goi.append((cmd, token_user))
        if cmd[:2] == ["bash", m.KIEM]:
            if len(cmd) == 2:
                return may, ""
            if cmd[2] == "--pr":
                return pr_may, ""
            return kiem_that(cmd, nhap=nhap)
        if cmd[:2] == ["gh", "api"] and "-X" not in cmd:
            path = cmd[-1]
            if path.endswith(f"/pulls/7"):
                return 0, json.dumps(pr)
            if "/check-runs" in path:
                return 0, json.dumps({"check_runs": runs})
            if path.endswith("/status"):
                return 0, json.dumps({"statuses": statuses or []})
            if "check-ghim-duyet.txt" in path:
                if ghim is None:
                    return 1, ""
                return 0, json.dumps({"content": base64.b64encode(ghim.encode()).decode()})
        if cmd[:3] == ["gh", "pr", "diff"]:
            return 0, diff_cua(tep)
        if cmd[:4] == ["gh", "api", "-X", "POST"]:
            return reviews_rc, "{}"
        if cmd[:4] == ["gh", "api", "-X", "PUT"]:
            return merge_rc, json.dumps({"sha": "b" * 40})
        if cmd[:2] == ["gh", "api"] and "/compare/" in cmd[-1]:
            return 0, json.dumps({"status": so_sanh})
        if cmd[:4] == ["gh", "api", "-X", "DELETE"]:
            return 0, ""
        if cmd[:2] == ["gh", "api"] and cmd[-1] == "repos/tsumind-org/x":
            return 0, json.dumps({"allow_squash_merge": False, "allow_merge_commit": True})
        raise AssertionError(f"lệnh lạ {cmd}")

    goc = m.chay
    m.chay = gia
    try:
        rc = m.main(["--repo", "tsumind-org/x", "--pr", "7"] + (["--da-ra", da_ra] if da_ra else [])
                    + (["--ra-doc-lap", ra_doc_lap] if ra_doc_lap else []) + (["--gop"] if gop else []))
    finally:
        m.chay = goc
    approve = [g for g in goi if g[0][:4] == ["gh", "api", "-X", "POST"]]
    if rc == 0:
        assert approve and approve[0][1] == m.NGUOI_DUYET and f"commit_id={SHA}" in approve[0][0], "Approve phải dùng nhãn người duyệt + đúng SHA"
    elif not reviews_rc and not merge_rc and so_sanh == "identical":
        assert not approve, "trượt mà vẫn gọi Approve"
    gop_goi = [g for g in goi if g[0][:4] == ["gh", "api", "-X", "PUT"]]
    if gop_goi:
        assert gop and approve, "gộp mà chưa Approve hoặc không có --gop"
        assert gop_goi[0][1] == m.TAI_KHOAN_AGENT and f"sha={SHA}" in gop_goi[0][0] and "merge_method=merge" in gop_goi[0][0], \
            "gộp phải bằng tài khoản agent, ghim SHA, theo cài đặt repo"
        assert not any("--admin" in x for g in goi for x in g[0]), "không bao giờ --admin"
    elif gop and rc == 0:
        raise AssertionError("có --gop, Approve đạt mà không gộp")
    return ten, rc == mong, rc, mong


def chay_that(cmd, token_user=None, nhap=None):
    import subprocess
    r = subprocess.run(cmd, capture_output=True, text=True, input=nhap)
    return r.returncode, r.stdout


m.chay.__wrapped__ = chay_that

RA = "đã rà toàn diff: không nới quyền, không bí mật, không shell ghép chuỗi"
CAC_CA = [
    ca("PR thường, check xanh ⇒ Approve", 0),
    ca("máy sai tài khoản ⇒ trượt", 1, may=1),
    ca("PR ngoài máy ⇒ báo ngay (4)", 4, pr_may=1),
    ca("PR nháp ⇒ trượt", 1, pr={"state": "open", "draft": True, "user": {"login": "tsumind-tsudev"}, "head": {"sha": SHA}}),
    ca("PR xung đột ⇒ trượt", 1, pr={"state": "open", "draft": False, "user": {"login": "tsumind-tsudev"}, "mergeable_state": "dirty", "head": {"sha": SHA}}),
    ca("tác giả là người duyệt ⇒ trượt", 1, pr={"state": "open", "draft": False, "user": {"login": "nguyentrangtinhsu"}, "head": {"sha": SHA}}),
    ca("check đỏ ⇒ trượt", 1, runs=[{"name": "build", "status": "completed", "conclusion": "failure"}]),
    ca("check đang chạy ⇒ trượt", 1, runs=[{"name": "build", "status": "in_progress"}]),
    ca("không có check ⇒ trượt", 1, runs=[]),
    ca("status cũ đỏ ⇒ trượt", 1, statuses=[{"context": "ci/x", "state": "failure"}]),
    ca("check ghim duyệt đỏ, có trong danh sách main ⇒ Approve", 0,
       runs=[{"name": "build", "status": "completed", "conclusion": "success"},
             {"name": "Bảo vệ bản quyền", "status": "completed", "conclusion": "failure"}], ghim="# ghim\nBảo vệ bản quyền\n"),
    ca("check ghim duyệt đỏ, KHÔNG có danh sách ⇒ trượt", 1,
       runs=[{"name": "Bảo vệ bản quyền", "status": "completed", "conclusion": "failure"}]),
    ca("script cổng (làn B) thiếu --da-ra ⇒ trượt", 1, tep={"scripts/check-x.sh": (["a"], [])}),
    ca("script cổng (làn B) có --da-ra ⇒ Approve", 0, tep={"scripts/check-x.sh": (["a"], [])}, da_ra=RA),
    ca("--da-ra quá ngắn ⇒ trượt", 1, tep={"scripts/check-x.sh": (["a"], [])}, da_ra="ok"),
    ca("CODEOWNERS thiếu rà độc lập ⇒ trượt", 1, tep={".github/CODEOWNERS": (["* @x"], [])}, da_ra=RA),
    ca("ruleset thiếu rà độc lập ⇒ trượt", 1, tep={".github/rulesets/main.json": (["{}"], [])}, da_ra=RA),
    ca("khoá ký thiếu rà độc lập ⇒ trượt", 1, tep={"keys/release.pfx": (["x"], [])}, da_ra=RA),
    ca("tauri.conf.json (updater) thiếu rà độc lập ⇒ trượt", 1, tep={"src-tauri/tauri.conf.json": (["x"], [])}, da_ra=RA),
    ca("hook agent (gồm duyet-pr.py) thiếu rà độc lập ⇒ trượt", 1, tep={"scripts/agent-hooks/duyet-pr.py": (["x"], [])}, da_ra=RA),
    ca("cấu hình quyền Claude thiếu rà độc lập ⇒ trượt", 1, tep={".claude/settings.json": (["x"], [])}, da_ra=RA),
    ca("tài liệu phát hành .md ⇒ không DỪNG", 0, tep={"docs/RELEASE.md": (["x"], [])}, da_ra=RA),
    ca("workflow đổi bước thường ⇒ Approve (làn B)", 0, tep={".github/workflows/ci.yml": (["      run: npm test"], ["      run: npm t"])}, da_ra=RA),
    ca("workflow thêm permissions thiếu rà độc lập ⇒ trượt", 1, tep={".github/workflows/ci.yml": (["permissions:", "  contents: write"], [])}, da_ra=RA),
    ca("workflow dùng secrets thiếu rà độc lập ⇒ trượt", 1, tep={".github/workflows/ci.yml": (["  TOKEN: ${{ secrets.X }}"], [])}, da_ra=RA),
    ca("workflow pull_request_target thiếu rà độc lập ⇒ trượt", 1, tep={".github/workflows/ci.yml": (["on: pull_request_target"], [])}, da_ra=RA),
    ca("workflow action mới thiếu rà độc lập ⇒ trượt", 1, tep={".github/workflows/ci.yml": (["      - uses: evil/act@0123456789abcdef"], [])}, da_ra=RA),
    ca("workflow nâng SHA action cũ ⇒ Approve", 0,
       tep={".github/workflows/ci.yml": (["      - uses: actions/checkout@1111"], ["      - uses: actions/checkout@0000"])}, da_ra=RA),
    ca("GitHub từ chối Approve ⇒ lỗi 2", 2, reviews_rc=1),
    ca("làn C CODEOWNERS có rà độc lập ⇒ Approve", 0, tep={".github/CODEOWNERS": (["* @x"], [])}, da_ra=RA, ra_doc_lap=RA),
    ca("làn C workflow secrets có rà độc lập + gộp ⇒ gộp", 0,
       tep={".github/workflows/ci.yml": (["  TOKEN: ${{ secrets.X }}"], [])}, da_ra=RA, ra_doc_lap=RA, gop=True),
    ca("làn C chỉ có --da-ra ⇒ trượt", 1, tep={"keys/release.pfx": (["x"], [])}, da_ra=RA),
    ca("làn C rà độc lập quá ngắn ⇒ trượt", 1, tep={"keys/release.pfx": (["x"], [])}, da_ra=RA, ra_doc_lap="ok"),
    ca("PR thường + gộp ⇒ gộp", 0, gop=True),
    ca("GitHub từ chối gộp ⇒ trượt 1", 1, gop=True, merge_rc=1),
    ca("PR ngoài máy + gộp ⇒ 4, không Approve, không gộp", 4, pr_may=1, gop=True),
    ca("PR xếp chồng (base khác main) + gộp ⇒ trượt, không Approve", 1, gop=True,
       pr={"state": "open", "draft": False, "user": {"login": "tsumind-tsudev"}, "mergeable_state": "clean", "head": {"sha": SHA},
           "base": {"ref": "chore/x", "repo": {"default_branch": "main"}}}),
    ca("PR xếp chồng không --gop ⇒ Approve", 0,
       pr={"state": "open", "draft": False, "user": {"login": "tsumind-tsudev"}, "mergeable_state": "clean", "head": {"sha": SHA},
           "base": {"ref": "chore/x", "repo": {"default_branch": "main"}}}),
    ca("gộp xong commit không nằm trong main ⇒ trượt 1", 1, gop=True, so_sanh="diverged"),
    ca("check đỏ + gộp ⇒ không gộp", 1, gop=True, runs=[{"name": "build", "status": "completed", "conclusion": "failure"}]),
]

dat = sum(1 for c in CAC_CA if c[1])
for ten, ok, rc, mong in CAC_CA:
    print(("  ok   " if ok else "  HỎNG ") + ten + ("" if ok else f" (mong {mong}, được {rc})"))
print(f"{dat}/{len(CAC_CA)} dat")
sys.exit(0 if dat == len(CAC_CA) else 1)
