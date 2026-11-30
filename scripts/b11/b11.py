#!/usr/bin/env python3
"""B11 (D-18): đổi URL GitHub tsudev-org -> tsumind-org trong một worktree.

Dùng: python3 -I b11.py <thư-mục-repo>   (chỉ tệp git theo dõi)
Bỏ qua: logs/, .standards/, CHANGELOG*, *.lock, docs/adr/ (lịch sử), manifest winget đã phát hành.
Dòng nhạy cảm (danh tính chữ ký, tên repo cũ bất khả xâm phạm) KHÔNG tự sửa - in ra để xử lý tay.
"""
import re, subprocess, sys, pathlib

root = pathlib.Path(sys.argv[1])
files = subprocess.run(["git", "-C", str(root), "ls-files", "-z"], capture_output=True, text=True, check=True).stdout.split("\0")
SKIP = re.compile(r"^(logs/|\.standards/|CHANGELOG|.*\.lock$|.*package-lock\.json$|docs/adr/|.*winget/manifests/|MANIFEST\.sha256$|allowlist-legacy\.txt$|.*bao-ve-ban-quyen.*|(.*/)?(NOTICE|LICENSE)[^/]*$|.*pubspec\.yaml$|.*pubspec\.lock$)")
OLD = re.compile(r"(tsudev-org|tsudev-tsudev|TsuGameLabs)/(tsudev-cwico|tsudev-swico|swico|tsudev-contact|tsudev-files|tsudev-trafficmonitor)\b")
MANUAL = re.compile(r"certificate-identity|cert-identity|attestation verify|signer-repo|BẤT KHẢ XÂM PHẠM|KHÔNG BAO GIỜ|KHÔNG tạo|repo:tsudev-org|TMNC-EXCEPTION|predate|trước khi đổi tên|bản cũ|old release")
RULES = [
    (re.compile(r"tsudev-org/tsudev-standards\b"), "tsumind-org/tsumind-standards"),
    (re.compile(r"tsudev-org/tsudev-ui-flutter\b"), "tsumind-org/tsumind-ui-flutter"),
    (re.compile(r"tsudev-org/tsudev(?![\w-])"), "tsumind-org/tsumind"),
    (re.compile(r"TsuGameLabs/tsudev-"), "TsuGameLabs/tsumind-"),
    (re.compile(r"(?<![\w])tsudev-org/"), "tsumind-org/"),
    (re.compile(r"(?<![\w])tsudev-org\\/"), r"tsumind-org\\/"),
    (re.compile(r"github\.com/tsudev-org(?![\w-])"), "github.com/tsumind-org"),
]
ANY = re.compile(r"tsudev-org|TsuGameLabs/tsudev-")
changed = manual = 0
for f in files:
    if not f or SKIP.match(f):
        continue
    p = root / f
    if p.is_symlink() or not p.is_file():
        continue
    try:
        text = p.open(encoding="utf-8", newline="").read()
    except (UnicodeDecodeError, OSError):
        continue
    if not ANY.search(text):
        continue
    out = []
    for i, line in enumerate(text.splitlines(keepends=True), 1):
        if ANY.search(line) and (MANUAL.search(line) or OLD.search(line)):
            print(f"TAY {f}:{i}: {line.strip()[:180]}")
            manual += 1
            out.append(line)
            continue
        new = line
        for rx, rep in RULES:
            new = rx.sub(rep, new)
        if new != line:
            changed += 1
        out.append(new)
    p.open("w", encoding="utf-8", newline="").write("".join(out))
print(f"Đã đổi {changed} dòng; cần xử lý tay {manual} dòng.")
