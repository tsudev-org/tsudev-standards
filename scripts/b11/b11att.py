#!/usr/bin/env python3
"""b11att.py <repo> : xử lý dòng xác minh chữ ký (gh attestation / cosign identity) sau D-18.

- .github/**: chỉ đổi tsudev-org/<repo> -> tsumind-org/<repo> (bản build mới mang danh tính mới).
- Tệp khác: đổi sang tên mới + ghi chú bản phát hành trước 30/11/2026 dùng tên cũ (TMNC-EXCEPTION).
  Dòng trong khối ``` : chèn ghi chú sau khối. Dòng có </pre>: chèn <p> sau. Còn lại: thêm ngoặc cuối dòng.
"""
import re, subprocess, sys
repo = sys.argv[1]
OLD, NEW = f"tsudev-org/{repo}", f"tsumind-org/{repo}"
TRIG = re.compile(r"certificate-identity|attestation verify")
NOTE_MD = (f"\nBản phát hành trước 30/11/2026 (khi org GitHub còn tên `tsudev-org`) mang danh tính ký cũ / Releases built before "
           f"30/11/2026 carry the old signing identity: dùng / use `{OLD}` thay cho / instead of `{NEW}` (TMNC-EXCEPTION).\n")
NOTE_HTML = (f"<p>Bản phát hành trước 30/11/2026 (khi tổ chức GitHub còn tên <code>tsudev-org</code>) mang danh tính ký cũ: "
             f"thay <code>{NEW}</code> bằng <code>{OLD}</code>.</p>")
files = subprocess.run(["git", "ls-files"], capture_output=True, text=True, check=True).stdout.split()
for f in files:
    if f.startswith(("logs/", ".standards/", "docs/adr/")) or "CHANGELOG" in f:
        continue
    try:
        raw = open(f, "rb").read()
        s = raw.decode("utf-8")
    except (UnicodeDecodeError, IsADirectoryError, FileNotFoundError):
        continue
    if OLD not in s:
        continue
    lines = s.splitlines(keepends=True)
    out, fence, pending, changed = [], False, False, False
    for ln in lines:
        stripped = ln.strip()
        if stripped.startswith("```") and not f.startswith(".github/"):
            out.append(ln)
            if fence and pending:
                out.append(NOTE_MD); pending = False
            fence = not fence
            continue
        if OLD in ln and TRIG.search(ln):
            ln = ln.replace(f"github.com/{OLD}/", f"github.com/{NEW}/").replace(OLD, NEW)
            changed = True
            if not f.startswith(".github/"):
                if fence:
                    pending = True
                elif "</pre>" in ln:
                    nl = "\n" if ln.endswith("\n") else ""
                    ln = ln.rstrip("\n") + "\n" + NOTE_HTML + nl
                else:
                    nl = "\n" if ln.endswith("\n") else ""
                    ln = ln.rstrip("\n") + f" (bản trước 30/11/2026: `{OLD}`, TMNC-EXCEPTION)" + nl
        out.append(ln)
    if changed:
        open(f, "wb").write("".join(out).encode("utf-8"))
        print("sửa", f)
