#!/usr/bin/env python3
"""Kiểm thử ap-mau-quyen.py (HD-0002) trên tệp cấu hình GIẢ trong thư mục tạm (biến CLAUDE_SETTINGS) - không chạm cấu hình máy."""
import json
import os
import subprocess
import sys
import tempfile

TOOL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ap-mau-quyen.py")
MAU = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "templates",
                   "claude-permissions.json")
fail = 0


def ca(ten, dk):
    global fail
    print(("ĐẠT " if dk else "TRƯỢT ") + ten)
    if not dk:
        fail += 1


def chay(p, *a):
    env = dict(os.environ, CLAUDE_SETTINGS=p, HOME=os.path.dirname(p))
    return subprocess.run([sys.executable, "-I", TOOL, *a], capture_output=True, text=True, env=env)


mau = json.load(open(MAU, encoding="utf-8"))["permissions"]
with tempfile.TemporaryDirectory() as d:
    p = os.path.join(d, "settings.json")
    goc = {"env": {"X": "1"}, "permissions": {
        "allow": ["Bash(ls)", "Bash(ls)", "GH_TOKEN=$(gh auth token) gh pr view", "Bash(*)", "Bash(gh pr merge:*)"],
        "deny": ["Bash(rm *)"]}}
    json.dump(goc, open(p, "w"))
    r = chay(p, "--kiem")
    ca("--kiem lệch mẫu ⇒ thoát 1, in đúng một dòng !", r.returncode == 1 and r.stdout.count("! python3") == 1)
    ca("--kiem không ghi", json.load(open(p)) == goc)
    r = chay(p)
    ca("xem trước thoát 0, không ghi", r.returncode == 0 and json.load(open(p)) == goc)
    ca("xem trước báo SAI-KHUON, TRUNG, QUA-RONG", all(m in r.stdout for m in ("SAI-KHUON", "TRUNG", "QUA-RONG")))
    r = chay(p, "--ghi", "--kiem")
    ca("--ghi cùng --kiem ⇒ thoát 4", r.returncode == 4)
    r = chay(p, "--ghi")
    sau = json.load(open(p))
    al = sau["permissions"]["allow"]
    ca("--ghi thoát 0", r.returncode == 0)
    ca("--ghi giữ khoá khác (env)", sau.get("env") == {"X": "1"})
    ca("--ghi gỡ sai khuôn + QUA-RONG + allow rộng đã thay", not any(x in al for x in
       ("GH_TOKEN=$(gh auth token) gh pr view", "Bash(*)", "Bash(gh pr merge:*)")))
    ca("--ghi không để trùng", len(al) == len(set(al)) and al.count("Bash(ls)") == 1)
    ca("--ghi thêm đủ allow/deny của mẫu", set(mau["allow"]) <= set(al) and set(mau["deny"]) <= set(sau["permissions"]["deny"]))
    ca("--ghi tạo sao lưu", any(f.startswith("settings.json.bak-") for f in os.listdir(d)))
    ca("--ghi quyền 600", os.stat(p).st_mode & 0o777 == 0o600)
    r = chay(p, "--kiem")
    ca("sau --ghi, --kiem thoát 0", r.returncode == 0)
    r = chay(p, "--ghi")
    ca("chạy lại --ghi không đổi gì (idempotent)", json.load(open(p)) == sau)

print(("ĐẠT" if fail == 0 else "TRƯỢT") + ": %d ca trượt" % fail)
sys.exit(1 if fail else 0)
