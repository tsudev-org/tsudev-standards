#!/usr/bin/env python3
"""phan-loai-tsudev.py - phân loại mọi dòng chứa chữ `tsudev` trong bộ quy ước (Phase TM12, phiếu NB1 mục 3.3).

Mỗi dòng `git grep -in tsudev` được xếp vào một trong ba nhóm:

  lich-su  tệp lịch sử giữ nguyên văn (logs/, CHANGELOG, ADR đã chốt, đề xuất cũ) - không bao giờ đổi
  bat-bien mọi lần xuất hiện của `tsudev` trên dòng đều thuộc định danh đã công bố / bất khả xâm phạm
           (tên repo/org/tài khoản cũ, tên miền cũ 301, `com.tsudev.*`, mã winget/Scoop, SKU, đường dẫn máy...)
  cho-chu  tệp chỉ chủ dự án duyệt được (LICENSE, workflow, hook bảo mật) - liệt kê để chủ dự án quyết
  sot      còn ít nhất một lần xuất hiện KHÔNG thuộc mẫu bất biến ⇒ phải đổi sang `tsumind`/`TsuMIND`

Dòng có `TMNC-EXCEPTION` được tính là bất biến (NAMING_CONVENTION mục 13).

  python3 scripts/phan-loai-tsudev.py            in bảng tổng + mọi dòng `sot`; thoát 1 khi còn dòng sót
  python3 scripts/phan-loai-tsudev.py --tong     chỉ in bảng tổng
  python3 scripts/phan-loai-tsudev.py --nhom bat-bien   in dòng của một nhóm (để rà mẫu bất biến)
"""
from __future__ import annotations

import argparse
import re
import subprocess
import sys

# Tệp lịch sử: giữ nguyên văn (NAMING_CONVENTION mục 13 ý 3, ADR là quyết định đã chốt).
LICH_SU = [
    r"^logs/",
    r"^CHANGELOG\.md$",
    r"^docs/adr/",
    r"^proposals/",
    r"^exceptions/",
    r"^MANIFEST\.sha256$",
    r"^allowlist-legacy\.txt$",
    # Tài liệu định nghĩa chính cuộc đổi tên: phải nhắc tên cũ.
    r"^docs/TSUMIND_MIGRATION\.md$",
    r"^docs/NAMING_CONVENTION\.md$",
    r"^scripts/check-naming\.sh$",
    r"^scripts/test-check-naming\.sh$",
    r"^scripts/phan-loai-tsudev\.py$",
    r"^docs/PLAN\.md$",  # kế hoạch chuyển đổi: nhật ký các Phase
    r"^docs/templates/TM7_PHIEU_REPO\.md$",  # bảng ánh xạ cũ -> mới
    r"^templates/legal/BRAND_TRANSITION_NOTICE\.md$",
    r"^tokens/products/tsudev\.json$",  # lớp bản sắc cũ, giữ tới Phase TM6 (supersededBy)
    r"^scripts/agent-hooks/quyen-guard\.py$",  # danh sách tên cũ bất khả xâm phạm
    r"^templates/ban-quyen/bao-ve-ban-quyen\.test\.mjs$",  # ca test chủ ý dùng chuỗi bản quyền cũ
]

# Tệp chỉ chủ dự án duyệt được (duyet-pr.py nhóm DỪNG: bản quyền, workflow, hook bảo mật) - báo riêng, không tính sót.
CHO_CHU = [
    r"^LICENSE$",
    r"^\.github/workflows/",
    r"^scripts/agent-hooks/",
    r"^scripts/apple/",  # ký phát hành (ADR-0014 2.3 nhóm DỪNG)
    r"^templates/apple/",
]

# Mẫu bất biến (không phân biệt hoa/thường). Thứ tự: mẫu dài trước.
BAT_BIEN = [
    # Đường dẫn máy (đổi ở TM-L/TM8, không đổi trong văn bản trước đó).
    r"~/projects/tsudev[\w./-]*",
    r"/home/\w+/projects/tsudev[\w./-]*",
    r"projects/tsudev[\w./-]*",
    r"~/\.config/tsudev[\w./-]*",
    r"/\.config/tsudev/",
    r"/mnt/[a-z]/tsudev-sao-luu[\w./-]*",
    r"tsudev-sao-luu",
    # Tài khoản / org / repo cũ (CLAUDE.md ⛔ - bất khả xâm phạm, chỉ còn chạy nhờ chuyển hướng).
    r"tsumind-tsudev",
    r"tsudev-tsudev",
    r"tsudev-org(?:-dotgithub)?(?:/[\w.-]+)?",
    r"tsugamelabs/tsudev-[\w-]+",
    r"TsuGameLabs/tsudev-[\w<>-]*",
    r"tsudev-(?:standards|cwico|swico|contact|trafficmonitor|files|ui-flutter|lotus|nuicam3d|game-kit|"
    r"chu-chim-vo-canh|lat-manh-ghep|luyen-go-phim|xin-chao-nui-cam|noi-hinh-giong-nhau|ban-do-3d|"
    r"mta-sts|web|design-tokens)(?:[\w.-]*)",
    r"github\.com/tsudev[\w/.-]*",
    r"@tsudev(?:-[\w-]+)?\b",
    r"\btsudev/[\w.-]+",  # tên repo đầy đủ owner/repo cũ (vd. tsudev/tsudev)
    # Tên miền cũ: còn phục vụ 301 (giữ vĩnh viễn, D-10).
    r"(?:[\w-]+\.)*tsudev\.com\b",
    # Định danh app / gói đã công bố.
    r"com\.tsudev\.[\w.<>*-]*",
    r"com\.tsudev\b",
    r"tsudev\.(?:SWICO|cwico|TrafficMonitor|[A-Z][\w]*)\b",
    r"tsudev_pro\w*",
    r"tsudev-pro\|",
    r"tsudev_ui\w*",
    r"pkg-tsudev[\w-]*",
    r"TSUDEV_STANDARDS_REF",
    r"tsudev-standards-\d+",
    # Tệp đã công bố đường dẫn.
    r"logo-tsudev[\w{},.-]*",
    r"tsudev-badge-[\w.-]+",
    r"tokens/products/tsudev\.json",
    r"brand/tsudev[\w./-]*",
    # Định danh đã phát hành/được tham chiếu ngoài repo (đổi là gãy âm thầm).
    r"data-product=\\?\"tsudev\\?\"",
    r"tsudev-theme",  # khoá localStorage đang chạy trên website
    r"tsudev-xd-code-v\d+",  # nhãn HKDF - đổi là mọi mã đang chờ hết hiệu lực
    r"tsudev-(?:generic-api-key|connection-string|vn-pii)",  # id luật gitleaks, nằm trong vân tay .gitleaksignore
    r"TSUDEV_(?:APPLE|ASC)_\w+",  # biến môi trường script ký Apple (ADR-0009: Apple dừng, không đổi)
    r"tsudev[.-]<[^>]*>",  # khuôn mã winget/gói đã công bố (đổi ở Phase TM9)
    r"tsudev-archive-keyring\.gpg",
    r"keyrings/tsudev\.gpg",
    r"\btsudev\.<",
    # Câu nói về chính cuộc chuyển đổi / tên cũ.
    r"TsuDEV\s*(?:→|->|sang)\s*\**TsuMIND",
    r"(?:trước đây là|tên cũ|kể cả tên cũ|từ hệ sinh thái|trước 30/11/2026 là)\s+\**TsuDEV\**",
    r"TsuDEV Sync",  # dịch vụ cũ đã bỏ (PRODUCT_POLICY mục 7)
    r"\(tsudev\.com, cũ",
    r"lớp (?:cũ )?`tsudev`",
    r"`tsudev` \(nay `tsumind`\)",
    r"tên cũ `© \{năm\} TsuDEV`",
    r"TsuDEV - tsudev-org/tsudev",  # khối sinh từ tokens/products/tsudev.json (lớp cũ)
    r"\(tên cũ\) \"Mọi ứng dụng TsuDEV",
    r"\| `tsudev` \| TsuDEV",
    r"AKB `tsudev#[\w-]+`",
    r"tên (?:repo )?`tsudev\*?`",  # câu nói về tên cũ (D-18, tên bất khả xâm phạm)
    r"kế nhiệm `tsudev`",
    r"#1-tsudevcom",  # neo mục "tsudev.com là gì" (tên miền cũ)
    r"`tsudev: <",  # tên luật Email Routing đang chạy trên Cloudflare
    r"`tsudev-[0-9a-f]{1,3}`",  # tên phiên agent (ví dụ)
    r"tên cũ `tsudev`",
    r"`tsudev` hay `tsumind`",
    r"tiền tố `tsudev-`",  # tên gói Linux đã công bố (đổi ở Phase TM9)
    r"`tsu`/`tsumind`/`tsudev`",
    r"^\| `tsudev` \| repo",  # thư mục máy hiện tại (đổi ở TM-L)
    r"`tsudev` \(website chính\)",
    r"tsudev-edge-nop-duyet",  # thư mục hồ sơ trình duyệt đang có trên máy
    r"com\\\.tsudev\\\.",  # biểu thức kiểm bundle id cũ trong script Apple (ADR-0009: Apple dừng)
    r"tsudev-apple-keys",  # tên tệp sao lưu khoá đã có
    r"\(tsumind\|tsudev\|",
    r"lớp cũ tsudev",
    r"chữ \"tsudev\"",  # chữ nướng trong ảnh logo cũ (mô tả hình)
    r"tsudev-logo\.png",  # tên tệp công khai của tsucwico
]

LICH_SU_RE = [re.compile(p) for p in LICH_SU]
CHO_CHU_RE = [re.compile(p) for p in CHO_CHU]
BAT_BIEN_RE = re.compile("|".join(f"(?:{p})" for p in BAT_BIEN), re.IGNORECASE)
TSUDEV_RE = re.compile(r"tsu[ _-]?dev", re.IGNORECASE)


def dong_git_grep() -> list[tuple[str, int, str]]:
    out = subprocess.run(
        ["git", "grep", "--untracked", "-nIP", r"(?i)tsu[ _-]?dev", "--", ".", ":!.standards/"],
        capture_output=True, text=True, check=False,
    )
    if out.returncode > 1:
        sys.stderr.write(f"phan-loai-tsudev: git grep lỗi ({out.returncode}): {out.stderr}")
        sys.exit(2)
    rows = []
    for line in out.stdout.splitlines():
        path, so, text = line.split(":", 2)
        rows.append((path, int(so), text))
    return rows


def phan_loai(path: str, text: str) -> str:
    if any(r.search(path) for r in LICH_SU_RE):
        return "lich-su"
    if "TMNC-EXCEPTION" in text or not TSUDEV_RE.search(BAT_BIEN_RE.sub("", text)):
        return "bat-bien"
    return "cho-chu" if any(r.search(path) for r in CHO_CHU_RE) else "sot"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tong", action="store_true", help="chỉ in bảng tổng")
    ap.add_argument("--nhom", choices=["lich-su", "cho-chu", "bat-bien", "sot"], help="in dòng của một nhóm")
    a = ap.parse_args()

    rows = dong_git_grep()
    nhom: dict[str, list[tuple[str, int, str]]] = {"lich-su": [], "cho-chu": [], "bat-bien": [], "sot": []}
    for path, so, text in rows:
        nhom[phan_loai(path, text)].append((path, so, text))

    print("| Nhóm | Dòng | Tệp |")
    print("| --- | --- | --- |")
    for k, v in nhom.items():
        print(f"| {k} | {len(v)} | {len({p for p, _, _ in v})} |")
    if a.tong:
        return 1 if nhom["sot"] else 0
    for path, so, text in nhom[a.nhom or "sot"]:
        print(f"{path}:{so}: {text.strip()[:200]}")
    return 1 if nhom["sot"] else 0


if __name__ == "__main__":
    sys.exit(main())
