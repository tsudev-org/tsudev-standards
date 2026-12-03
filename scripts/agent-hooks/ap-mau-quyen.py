#!/usr/bin/env python3
"""ap-mau-quyen.py - CHỦ DỰ ÁN chạy để gộp mẫu quyền hẹp nhất vào cấu hình Claude Code của máy (SECURITY_BASELINE.md 12.9).

Agent KHÔNG chạy công cụ này (hook `quyen-guard.py` chặn mọi lệnh chạm tệp cấu hình quyền). Chủ dự án gõ trong phiên:
    ! python3 ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py           # xem trước, không ghi
    ! python3 ~/projects/tsudev-standards/tsudev-standards/scripts/agent-hooks/ap-mau-quyen.py --ghi     # sao lưu rồi ghi
    python3 .../ap-mau-quyen.py --kiem    # CHỈ ĐỌC (agent/cổng chạy được): thoát 0 khi máy đã khớp mẫu và không quy tắc lỗi
Uỷ quyền bằng lời KHÔNG mở được lớp quyền máy (HD-0002): agent đưa đúng một dòng `!` trên cho chủ dự án, không tự đề xuất từng dòng.

Làm gì:
  1. Thêm mọi quy tắc `allow`/`ask`/`deny` của `templates/claude-permissions.json` còn thiếu (không trùng lặp).
  2. Gỡ quy tắc `allow` RỘNG đã được mẫu thay thế (danh sách BO bên dưới).
  3. Gỡ khỏi `allow` mọi quy tắc trùng y hệt một quy tắc `deny`/`ask` của mẫu (tránh mâu thuẫn).
  4. Đăng ký hook `quyen-guard.py` CHỈ KHI tệp đã cài ở ~/.claude/hooks/ (đăng ký trước khi cài ⇒ mọi lệnh lỗi - bẫy 03/12/2026).
  5. Kiểm khuôn bằng `scripts/kiem-quyen-claude.py` (HD-0002): mẫu có quy tắc lỗi ⇒ TỪ CHỐI (thoát 2, không ghi); cấu hình máy sau gộp
     được dọn SAI-KHUON/TRUNG/CHET/QUA-RONG (allow trọn công cụ như `Bash(*)`); MO-HO (cùng quy tắc ở allow + ask) chỉ báo.
Sao lưu: <tệp>.bak-<YYYYMMDD-HHMMSS> cạnh tệp gốc, quyền 600. Không đọc/in bí mật (tệp cấu hình quyền không chứa token).
"""
import importlib.util
import json
import os
import shutil
import sys
import time

GOC = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MAU = os.path.join(GOC, "templates", "claude-permissions.json")
CAU_HINH = os.path.expanduser(os.environ.get("CLAUDE_SETTINGS", "~/.claude/settings.json"))
HOOK = os.path.expanduser("~/.claude/hooks/quyen-guard.py")
BO = [
    "Bash(gh pr merge:*)",
    "Bash(GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review:*)",
    "Bash(gh repo create tsudev-org/:*)",
    # ADR-0015: Approve trần bằng token người duyệt thay bằng duyet-pr.py (rào chắn tất định) - gỡ allow cũ.
    "Bash(GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review * --approve)",
    "Bash(GH_TOKEN=$(gh auth token --user nguyentrangtinhsu) gh pr review * --approve --body *)",
]


def nap_kiem():
    """Nạp scripts/kiem-quyen-claude.py (tên có gạch ngang) làm module."""
    p = os.path.join(GOC, "scripts", "kiem-quyen-claude.py")
    spec = importlib.util.spec_from_file_location("kiem_quyen_claude", p)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def main():
    args = sys.argv[1:]
    ghi, kiem = "--ghi" in args, "--kiem" in args
    if ghi and kiem:
        print("--ghi và --kiem loại trừ nhau")
        return 4
    kq = nap_kiem()
    mau = json.load(open(MAU, encoding="utf-8"))["permissions"]
    loi_mau = kq.kiem_perm(mau)
    if loi_mau:
        print("TỪ CHỐI: mẫu %s có quy tắc lỗi - sửa mẫu trước:" % MAU)
        for ma, k, r in loi_mau:
            print("  %-9s [%s] %s" % (ma, k, r))
        return 2
    d = json.load(open(CAU_HINH, encoding="utf-8")) if os.path.exists(CAU_HINH) else {}
    perm = d.setdefault("permissions", {})
    doi = []
    allow = perm.get("allow", [])
    cam = set(mau.get("deny", [])) | set(mau.get("ask", []))
    moi_allow = [r for r in allow if r not in BO and r not in cam]
    doi += ["- allow  " + r for r in allow if r not in moi_allow]
    for r in mau.get("allow", []):
        if r not in moi_allow:
            moi_allow.append(r)
            doi.append("+ allow  " + r)
    perm["allow"] = moi_allow
    for k in ("ask", "deny"):
        ds = perm.get(k, [])
        for r in mau.get(k, []):
            if r not in ds:
                ds.append(r)
                doi.append("+ %-6s %s" % (k, r))
        perm[k] = ds
    pre = d.setdefault("hooks", {}).setdefault("PreToolUse", [])
    da_dk = any("quyen-guard.py" in h.get("command", "") for e in pre for h in e.get("hooks", []))
    if not da_dk:
        if os.path.exists(HOOK):
            pre.append({"matcher": "Bash|Write|Edit|MultiEdit|NotebookEdit",
                        "hooks": [{"type": "command", "command": "python3 ~/.claude/hooks/quyen-guard.py", "timeout": 10}]})
            doi.append("+ hook   quyen-guard.py (PreToolUse)")
        else:
            doi.append("! hook   quyen-guard.py CHƯA cài ở ~/.claude/hooks/ - cài tệp trước (README), rồi chạy lại")
    loi = kq.kiem_perm(perm)
    for ma, k, r in loi:
        if ma == "MO-HO":
            doi.append("! MO-HO  %s (ở cả allow và ask - chủ dự án tự quyết giữ bên nào)" % r)
        else:
            doi.append("- %-6s %s  [%s]" % (k, r, ma))
    if [x for x in loi if x[0] != "MO-HO"]:
        kq.sua_perm(perm)
    if perm.get("defaultMode") == "bypassPermissions":
        doi.append("! defaultMode=bypassPermissions - trái 12.9 điểm 4, đổi tay về 'auto' hoặc 'default'")
    print("Tệp: %s" % CAU_HINH)
    print("\n".join(doi) if doi else "Không có gì cần đổi - đã khớp mẫu.")
    can_doi = [x for x in doi if x[0] in "+-"]
    if kiem:
        if can_doi:
            print("\nLỆCH MẪU: %d thay đổi chờ áp. Chủ dự án chạy (một dòng):" % len(can_doi))
            print("  ! python3 %s --ghi" % os.path.abspath(__file__))
            return 1
        return 0
    if not ghi:
        print("\n(xem trước - chưa ghi; thêm --ghi để sao lưu rồi ghi)")
        return 0
    if not can_doi:
        return 0
    if os.path.exists(CAU_HINH):
        bak = "%s.bak-%s" % (CAU_HINH, time.strftime("%Y%m%d-%H%M%S"))
        shutil.copy2(CAU_HINH, bak)
        os.chmod(bak, 0o600)
        print("Sao lưu: %s" % bak)
    tam = CAU_HINH + ".tam"
    with open(tam, "w", encoding="utf-8") as f:
        json.dump(d, f, ensure_ascii=False, indent=2)
        f.write("\n")
    json.load(open(tam, encoding="utf-8"))  # kiểm JSON hợp lệ trước khi thay
    os.replace(tam, CAU_HINH)
    os.chmod(CAU_HINH, 0o600)
    print("Đã ghi. allow %d, ask %d, deny %d." % (len(perm["allow"]), len(perm["ask"]), len(perm["deny"])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
