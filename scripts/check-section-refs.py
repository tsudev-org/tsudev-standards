#!/usr/bin/env python3
"""check-section-refs.py - cổng: tham chiếu "`TEN.md` mục X.Y" phải trỏ tới mục có thật.

Bài học LO3 (03/12/2026): tài liệu trỏ "`APP_INTEGRITY.md` mục 2.2" trong khi tiêu đề đã đổi số - người đọc lạc,
agent làm sai. Cổng này quét tài liệu của bộ quy ước và báo mọi tham chiếu chéo tới tệp `docs/<TEN>.md` hoặc
`ADR-<NNNN>` mà số mục không tồn tại.

Một mục "X.Y.Z" hợp lệ khi:
  (a) có tiêu đề Markdown đánh số đúng "X.Y.Z" (vd. `### 2.2. ...`, `## Mục 4 ...`), HOẶC
  (b) có tiêu đề "X.Y" và trong thân mục đó có ý danh sách đánh số "Z." ở đầu dòng (thụt <= 3) - quy ước
      "`SECURITY_BASELINE.md` mục 1.2" = nguyên tắc 2 của mục 1.

Chỉ kiểm tham chiếu có tên tệp/ADR đi kèm (tham chiếu trần "mục 3" mơ hồ - bỏ qua). Tham chiếu tới tệp không có
trong `docs/` của repo này (vd. `AGENTS.md` của repo con) - bỏ qua. Tham chiếu ADR kèm "trong repo <x>" - bỏ qua.

Cách dùng:
  python3 -I scripts/check-section-refs.py [GOC_REPO]   # thoát 1 nếu có tham chiếu hỏng
  python3 -I scripts/check-section-refs.py --tu-kiem    # tự kiểm các ca mẫu (chạy trong check-standards.sh)
"""
import glob
import os
import re
import sys
import tempfile

TIEU_DE = re.compile(r'^(#{1,6})\s+(?:Mục\s+)?(\d+(?:\.\d+)*)(?=[.\s:)\-]|$)')
Y_DS = re.compile(r'^ {0,3}(?:[-*]\s+)?(?:\*\*)?(\d+)[.)](?:\*\*)?\s')
# `docs/TEN.md` v1.2.3 mục 4.5, 6 / ADR-0011 mục 2.5
THAM_CHIEU = re.compile(
    r'(?:`(?:\.standards/)?(?:docs/)?(?P<tep>[A-Z][A-Z0-9_]*\.md)`|\bADR-(?P<adr>\d{4})\b)'
    r'(?:\s+v\d+(?:\.\d+)*)?\s+mục\s+(?P<ds>\d+(?:\.\d+)*(?:\s*(?:,|-|–|và)\s*\d+(?:\.\d+)*)*)'
    r'(?P<sau>[^\n]{0,40})')
QUET = ['docs/**/*.md', 'templates/**/*.md', 'README.md', 'AGENTS.md', 'CONTRIBUTING.md', 'SECURITY.md']
BO_QUA = ('docs/PLAN.md',)  # nhật ký kế hoạch: trích dẫn lịch sử, có thể nói về số mục cũ


def doc_muc(duong_dan):
    """Trả (tập số tiêu đề, {số tiêu đề: tập số ý danh sách trong thân})."""
    tieu_de, y = set(), {}
    hien = []  # ngăn xếp (cấp, số)
    trong_khoi_ma = False
    with open(duong_dan, encoding='utf-8') as f:
        for dong in f:
            if dong.lstrip().startswith('```'):
                trong_khoi_ma = not trong_khoi_ma
                continue
            if trong_khoi_ma:
                continue
            m = TIEU_DE.match(dong)
            if m or dong.startswith('#'):
                cap = len(dong) - len(dong.lstrip('#'))
                while hien and hien[-1][0] >= cap:
                    hien.pop()
                if m:
                    so = m.group(2).rstrip('.')
                    tieu_de.add(so)
                    hien.append((cap, so))
                continue
            m = Y_DS.match(dong)
            if m and hien:
                y.setdefault(hien[-1][1], set()).add(m.group(1))
    return tieu_de, y


def hop_le(muc, tieu_de, y):
    if muc in tieu_de:
        return True
    if '.' in muc:
        cha, con = muc.rsplit('.', 1)
        return cha in tieu_de and con in y.get(cha, set())
    return False


def kiem(goc):
    docs = {os.path.basename(p): p for p in glob.glob(os.path.join(goc, 'docs', '*.md'))}
    adrs = {}
    for p in glob.glob(os.path.join(goc, 'docs', 'adr', '[0-9][0-9][0-9][0-9]-*.md')):
        adrs[os.path.basename(p)[:4]] = p
    bo_nho = {}

    def muc_cua(p):
        if p not in bo_nho:
            bo_nho[p] = doc_muc(p)
        return bo_nho[p]

    tep_quet = set()
    for mau in QUET:
        tep_quet.update(glob.glob(os.path.join(goc, mau), recursive=True))
    loi = []
    for p in sorted(tep_quet):
        rel = os.path.relpath(p, goc)
        if rel in BO_QUA:
            continue
        with open(p, encoding='utf-8') as f:
            for i, dong in enumerate(f, 1):
                for m in THAM_CHIEU.finditer(dong):
                    if m.group('tep'):
                        dich = docs.get(m.group('tep'))
                        ten = '`%s`' % m.group('tep')
                    else:
                        if re.match(r'\s*(?:trong|của|ở)\s+repo\b', m.group('sau') or ''):
                            continue
                        dich = adrs.get(m.group('adr'))
                        ten = 'ADR-%s' % m.group('adr')
                    if not dich:
                        continue
                    tieu_de, y = muc_cua(dich)
                    for muc in re.findall(r'\d+(?:\.\d+)*', m.group('ds')):
                        if not hop_le(muc, tieu_de, y):
                            loi.append('%s:%d: %s mục %s không có trong %s' % (rel, i, ten, muc,
                                                                               os.path.relpath(dich, goc)))
    return loi


def tu_kiem():
    with tempfile.TemporaryDirectory() as t:
        os.makedirs(os.path.join(t, 'docs', 'adr'))

        def viet(ten, noi_dung):
            with open(os.path.join(t, ten), 'w', encoding='utf-8') as f:
                f.write(noi_dung)
        viet('docs/A.md', '# A\n## 1. Một\n1. ý một\n2. ý hai\n### 1.3. Ba\n## Mục 4 Bốn\n```\n## 9. trong khối mã\n```\n')
        viet('docs/adr/0001-x.md', '# ADR\n## 2. Quyết định\n### 2.5. Lộ trình\n')
        ca = [
            ('`A.md` mục 1.2', 0), ('`A.md` mục 1.3', 0), ('`docs/A.md` v1.0.0 mục 4', 0), ('`A.md` mục 1, 4', 0),
            ('`A.md` mục 1.4', 1), ('`A.md` mục 9', 1), ('`A.md` mục 1, 5', 1), ('`.standards/docs/A.md` mục 2', 1),
            ('ADR-0001 mục 2.5', 0), ('ADR-0001 mục 3', 1), ('ADR-0001 mục 3 trong repo tsufiles', 0),
            ('`B.md` mục 7', 0), ('ADR-0009 mục 7', 0), ('mục 77 trần', 0),
        ]
        dat = truot = 0
        for van_ban, mong in ca:
            viet('docs/Z.md', '# Z\n' + van_ban + '\n')
            so = len(kiem(t))
            if so == mong:
                dat += 1
            else:
                truot += 1
                print('TRƯỢT tự kiểm: %r ⇒ %d lỗi, mong %d' % (van_ban, so, mong))
        print('tự kiểm check-section-refs: %d đạt, %d trượt' % (dat, truot))
        return 1 if truot else 0


def main():
    if sys.argv[1:] == ['--tu-kiem']:
        return tu_kiem()
    goc = sys.argv[1] if len(sys.argv) > 1 else '.'
    loi = kiem(goc)
    for l in loi:
        print(l)
    if loi:
        print('%d tham chiếu "mục" hỏng - sửa số mục cho khớp tiêu đề hiện tại' % len(loi), file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
