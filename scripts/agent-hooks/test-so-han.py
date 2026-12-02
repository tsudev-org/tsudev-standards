#!/usr/bin/env python3
"""Kiem thu so-han.py + nhac trong phase-context.py bang so GIA (thu muc tam). In "N/N dat"."""
import sys; sys.dont_write_bytecode = True  # noqa: E702
import datetime as dt
import importlib.util
import json
import os
import subprocess
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("so_han", os.path.join(HERE, "so-han.py"))
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

ok = total = 0


def check(name, cond):
    global ok, total
    total += 1
    ok += bool(cond)
    print(("dat   " if cond else "TRUOT ") + name)


today = dt.date(2027, 2, 20)
d = tempfile.mkdtemp()
path = os.path.join(d, "sub", "so-han.tsv")
os.environ["TSU_SO_HAN"] = path

check("so khong co => rong", m.doc(path) == [])
check("them: dong hop le", m.them(path, ["cloudflare.env", "CLOUDFLARE_API_TOKEN", "cloudflare", "tsumind-infra",
                                        "Zone DNS Edit", "2026-12-01", "01/03/2027"]) == 0)
check("them: quyen 600, thu muc 700", oct(os.stat(path).st_mode & 0o777) == "0o600"
      and oct(os.stat(os.path.dirname(path)).st_mode & 0o777) == "0o700")
check("them: tu tinh nhac = het - 14", m.doc(path)[0]["nhac_tao_lai"] == "2027-02-15")
check("them: tu choi chuoi giong bi mat",
      m.them(path, ["x.env", "X", "p", "d", "q", "2026-12-01", "2027-01-01", "test-token-not-real-" + "a1" * 20]) == 2)
check("them: duong dan dai khong bi coi la bi mat",
      m.them(os.path.join(d, "p.tsv"), ["~/.config/tsumind/cloudflare-tsumind-pages.env", "CLOUDFLARE_API_TOKEN", "p", "d",
                                        "q", "khong-ro", "2027-01-01"]) == 0)
check("them: tu choi ngay sai", m.them(path, ["x.env", "X", "p", "d", "q", "hom-qua", "2027-01-01"]) == 2)
m.them(path, ["pages.env", "CLOUDFLARE_API_TOKEN", "cloudflare", "chung", "Pages Edit", "2026-12-01", "2026-12-31"])
m.them(path, ["github.env", "GH_X", "github", "chung", "repo", "2026-12-01", "khong-han"])
m.them(path, ["xa.env", "Y", "neon", "d", "q", "2026-12-01", "2027-12-01"])
m.them(path, ["pages.env", "CLOUDFLARE_API_TOKEN", "cloudflare", "chung", "Pages Edit", "2026-12-01", "2027-01-31"])
rows = m.doc(path)
check("them: cung tep+bien => thay dong, khong nhan doi", sum(r["tep"] == "pages.env" for r in rows) == 1)
items = {r["tep"]: (muc, con) for muc, r, con in m.can_nhac(rows, hom_nay=today)}
check("da het han", items.get("pages.env") == ("HET HAN", -20))
check("sap het (qua ngay nhac)", items.get("cloudflare.env") == ("SAP HET", 9))
check("khong han", items.get("github.env", ("",))[0] == "KHONG HAN")
check("con xa => khong nhac", "xa.env" not in items)
lines = m.dong_nhac(m.can_nhac(rows, hom_nay=today))
check("dong nhac khong chua ky tu gia tri/id", all(not m.GIONG_BI_MAT.search(x) for x in lines) and len(lines) == 3)
cal = m.ics(rows, now=dt.datetime(2026, 12, 1, tzinfo=dt.timezone.utc))
check("ics: 2 su kien moi token co han (3 dong, bo khong-han)", cal.count("BEGIN:VEVENT") == 6 and cal.endswith("END:VCALENDAR\r\n"))
check("ics: nhac 15/02/2027 + bao truoc 7 ngay", "DTSTART;VALUE=DATE:20270215" in cal and "TRIGGER:-P7D" in cal)
# Cot ten_hien_thi + trang_quan_ly (chu du an tim token tren dashboard theo ten, khong theo ten tep).
check("them: ten hien thi + trang quan ly", m.them(path, ["pages.env", "CLOUDFLARE_API_TOKEN", "cloudflare", "chung",
                                                         "Pages Edit", "2026-12-01", "2027-02-25", "",
                                                         "tsumind-pages-deploy-20261201",
                                                         "Manage Account > Account API Tokens"]) == 0)
r_p = [r for r in m.doc(path) if r["tep"] == "pages.env"][0]
check("doc: ten hien thi doc lai dung", r_p["ten_hien_thi"] == "tsumind-pages-deploy-20261201"
      and r_p["trang_quan_ly"].startswith("Manage Account"))
nh = m.dong_nhac(m.can_nhac(m.doc(path), hom_nay=today))
check("dong nhac kem ten dashboard", any('dashboard: "tsumind-pages-deploy-20261201"' in x for x in nh))
check("ics kem ten dashboard", "tsumind-pages-deploy-20261201" in m.ics(m.doc(path)))
so_cu = os.path.join(d, "cu9.tsv")
with open(so_cu, "w", encoding="utf-8") as f:
    f.write("\t".join(m.COLS[:9]) + "\n" + "\t".join(["a.env", "A", "p", "d", "q", "2026-12-01", "2027-01-01", "", ""]) + "\n")
check("so cu 9 cot van doc duoc, cot moi rong", m.doc(so_cu)[0]["ten_hien_thi"] == ""
      and m.dong_nhac([("SAP HET", m.doc(so_cu)[0], 3)])[0].count("dashboard") == 0)
with open(path, "a", encoding="utf-8") as f:
    f.write("dong hong khong tab\n")
check("dong hong => khong nem loi", isinstance(m.can_nhac(m.doc(path), hom_nay=today), list))

# Hook phase-context: chen dong nhac (repo khong theo Phase, source=startup).
hook_so = os.path.join(d, "hook.tsv")
m.them(hook_so, ["cu.env", "OLD", "cloudflare", "d", "q", "2020-01-01", "2020-01-02"])
env = dict(os.environ, TSU_SO_HAN=hook_so)
r = subprocess.run([sys.executable, os.path.join(HERE, "phase-context.py")], input=json.dumps(
    {"cwd": d, "source": "startup"}), capture_output=True, text=True, env=env, timeout=20)
check("hook: in nhac token da het han", r.returncode == 0 and "TOKEN DA HET HAN" in r.stdout and "cu.env" in r.stdout)
env["TSU_SO_HAN"] = os.path.join(d, "khong-co.tsv")
r = subprocess.run([sys.executable, os.path.join(HERE, "phase-context.py")], input=json.dumps(
    {"cwd": d, "source": "startup"}), capture_output=True, text=True, env=env, timeout=20)
check("hook: khong co so => im lang, ma 0", r.returncode == 0 and "TOKEN" not in r.stdout)

print(f"{ok}/{total} dat")
sys.exit(0 if ok == total else 1)
