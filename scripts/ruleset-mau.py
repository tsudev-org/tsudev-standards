#!/usr/bin/env python3
"""ruleset-mau.py - đưa ruleset nhánh mặc định các repo về mẫu ADR-0011 mục 2.1 (ADR-0024 mục 2.5, phiếu XD-0013 mục 2 điểm 2).

Chỉ SIẾT, không bao giờ nới: với mỗi ruleset nhánh có luật `pull_request` - `required_approving_review_count` = max(1, hiện tại),
`dismiss_stale_reviews_on_push` = true, `require_last_push_approval` = true, `bypass_actors` = [] (0 bypass). Luật khác (check bắt buộc,
chặn xoá/force-push, tên check) giữ nguyên. Hook `quyen-guard.py` chặn agent ghi ruleset (ADR-0011 2.5 điểm 4) ⇒ agent chạy `--kiem`
(chỉ đọc), chủ dự án chạy `--ghi`. Trước khi ghi công cụ chép ruleset cũ vào `~/.local/share/tsumind/ruleset-sao-luu/` (đảo lại được).

`--doi-check CU=MOI` (lặp được): đổi tên check bắt buộc trong luật `required_status_checks` (giữ `integration_id`, không bớt check
nào - chỉ đổi tên, không nới). Dùng khi repo con đổi tên job (vd. `Quy ước tsudev` -> `Quy ước TsuMIND`, NAMING_CONVENTION mục 21):
repo con mở PR đổi tên job, chủ dự án chạy `--ghi --repo <tên> --doi-check ...`, PR đó chạy check tên mới rồi gộp.

Điều kiện tiên quyết (ADR-0011 2.4): tài khoản người duyệt có quyền `write` trở lên trên repo - thiếu ⇒ bỏ qua repo đó, báo.

Chạy:  python3 scripts/ruleset-mau.py [--org tsumind-org] [--repo <tên> ...] [--doi-check CU=MOI ...] (--kiem | --ghi)
       GH_TOKEN của tài khoản admin org: đặt sẵn `GH_TOKEN=$(gh auth token --user tsumind-tsudev)` trước lệnh.
       --tu-kiem: kiểm thử hàm biến đổi (không mạng).
Mã thoát: 0 khớp mẫu / đã ghi xong, 1 còn repo lệch (với --kiem) hoặc ghi lỗi, 2 lỗi dùng/mạng.
"""
from __future__ import annotations

import argparse
import copy
import json
import os
import subprocess
import sys
import time

NGUOI_DUYET = "nguyentrangtinhsu"
SAO_LUU = os.path.expanduser("~/.local/share/tsumind/ruleset-sao-luu")
GIU_KHOA = ("name", "target", "enforcement", "conditions", "rules", "bypass_actors")


def gh(args: list[str], nhap: str | None = None) -> tuple[int, str]:
    r = subprocess.run(["gh", "api", "-H", "Accept: application/vnd.github+json"] + args, capture_output=True, text=True, input=nhap)
    return r.returncode, r.stdout


def gh_json(path: str, trang: bool = False):
    ma, out = gh((["--paginate", "--slurp"] if trang else []) + [path])
    if ma == 0 and trang:
        return [x for p in json.loads(out or "[]") for x in p]
    if ma != 0:
        raise RuntimeError(f"gh api {path} lỗi (mã {ma}): {out[:160]}")
    return json.loads(out or "null")


def bien_doi(rs: dict, doi_check: dict[str, str] | None = None) -> tuple[dict, list[str]]:
    """Trả (ruleset mới chỉ gồm khoá PUT nhận, danh sách thay đổi). Không có luật pull_request và không đổi tên check ⇒ rỗng."""
    moi = {k: copy.deepcopy(rs[k]) for k in GIU_KHOA if k in rs}
    doi: list[str] = []
    for luat in moi.get("rules", []):
        if luat.get("type") != "required_status_checks" or not doi_check:
            continue
        for c in luat.get("parameters", {}).get("required_status_checks", []):
            if c.get("context") in doi_check:
                doi.append(f"check `{c['context']}` -> `{doi_check[c['context']]}`")
                c["context"] = doi_check[c["context"]]
    co_pr = False
    for luat in moi.get("rules", []):
        if luat.get("type") != "pull_request":
            continue
        co_pr = True
        p = luat.setdefault("parameters", {})
        cu = p.get("required_approving_review_count") or 0
        if cu < 1:
            p["required_approving_review_count"] = 1
            doi.append(f"người duyệt {cu} -> 1")
        for k in ("dismiss_stale_reviews_on_push", "require_last_push_approval"):
            if p.get(k) is not True:
                p[k] = True
                doi.append(f"{k} -> true")
    if not co_pr:
        return moi, doi
    if moi.get("bypass_actors"):
        doi.append("bỏ bypass " + ",".join(sorted({str(b.get("actor_type")) for b in moi["bypass_actors"]})))
        moi["bypass_actors"] = []
    return moi, doi


def tu_kiem() -> int:
    ca = [
        ({"name": "m", "target": "branch", "enforcement": "active", "id": 9, "bypass_actors": [{"actor_type": "DeployKey"}],
          "rules": [{"type": "pull_request", "parameters": {"required_approving_review_count": 0}}, {"type": "deletion"}]}, 4),
        ({"name": "m", "rules": [{"type": "pull_request", "parameters": {"required_approving_review_count": 2,
          "dismiss_stale_reviews_on_push": True, "require_last_push_approval": True}}], "bypass_actors": []}, 0),
        ({"name": "tag", "rules": [{"type": "deletion"}], "bypass_actors": [{"actor_type": "OrganizationAdmin"}]}, 0),
    ]
    hong = 0
    for rs, so in ca:
        moi, doi = bien_doi(rs)
        ok = len(doi) == so and "id" not in moi
        if so:
            p = next(r for r in moi["rules"] if r["type"] == "pull_request")["parameters"]
            ok = ok and p["required_approving_review_count"] >= 1 and moi["bypass_actors"] == []
        if rs["name"] == "m" and so == 0:
            ok = ok and moi["rules"][0]["parameters"]["required_approving_review_count"] == 2  # không bao giờ hạ
        print(("ĐẠT " if ok else "TRƯỢT ") + json.dumps(doi, ensure_ascii=False))
        hong += not ok
    # Đổi tên check: giữ integration_id, không bớt check, không chạm ruleset không có check đó.
    rs = {"name": "c", "rules": [{"type": "required_status_checks", "parameters": {"required_status_checks": [
        {"context": "Quy ước tsudev", "integration_id": 15368}, {"context": "CodeQL"}]}}]}
    moi, doi = bien_doi(rs, {"Quy ước tsudev": "Quy ước TsuMIND"})
    ds = moi["rules"][0]["parameters"]["required_status_checks"]
    ok = (len(doi) == 1 and ds[0] == {"context": "Quy ước TsuMIND", "integration_id": 15368} and ds[1] == {"context": "CodeQL"}
          and rs["rules"][0]["parameters"]["required_status_checks"][0]["context"] == "Quy ước tsudev"
          and bien_doi(rs, {"Khác": "X"})[1] == [])
    print(("ĐẠT " if ok else "TRƯỢT ") + json.dumps(doi, ensure_ascii=False))
    hong += not ok
    print(f"{len(ca) + 1 - hong}/{len(ca) + 1} đạt")
    return 1 if hong else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Đưa ruleset về mẫu ADR-0011 2.1 (chỉ siết).")
    ap.add_argument("--org", default="tsumind-org")
    ap.add_argument("--repo", action="append", default=[])
    ap.add_argument("--doi-check", action="append", default=[], metavar="CU=MOI")
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--kiem", action="store_true")
    g.add_argument("--ghi", action="store_true")
    g.add_argument("--tu-kiem", action="store_true")
    a = ap.parse_args(argv)
    if a.tu_kiem:
        return tu_kiem()
    doi_check: dict[str, str] = {}
    for x in a.doi_check:
        cu, sep, moi_ten = x.partition("=")
        if not sep or not cu.strip() or not moi_ten.strip():
            print(f"LỖI: --doi-check cần dạng CU=MOI, nhận `{x}`", file=sys.stderr)
            return 2
        doi_check[cu.strip()] = moi_ten.strip()
    if doi_check and not a.repo:
        print("LỖI: --doi-check cần --repo (đổi tên check từng repo, cùng lúc PR đổi tên job)", file=sys.stderr)
        return 2
    try:
        repos = a.repo or [r["name"] for r in gh_json(f"orgs/{a.org}/repos?per_page=100&type=all", trang=True) if not r.get("archived")]
    except RuntimeError as e:
        print(f"LỖI: {e}", file=sys.stderr)
        return 2
    lech = loi = tay = 0
    for ten in repos:
        repo = f"{a.org}/{ten}"
        try:
            ds = gh_json(f"repos/{repo}/rulesets?per_page=100")
        except RuntimeError as e:
            print(f"{repo}: BỎ QUA - không đọc được ruleset ({str(e)[:80]})")
            continue
        try:
            quyen = gh_json(f"repos/{repo}/collaborators/{NGUOI_DUYET}/permission").get("permission")
        except RuntimeError:
            quyen = None
        bao_ve = False
        for tom in ds:
            if tom.get("target") != "branch":
                continue
            if tom.get("source_type") not in (None, "Repository"):
                print(f"{repo} #{tom['id']} `{tom.get('name')}`: BỎ QUA - ruleset cấp {tom.get('source_type')} (sửa ở cấp đó)")
                continue
            try:
                rs = gh_json(f"repos/{repo}/rulesets/{tom['id']}")
            except RuntimeError as e:
                print(f"{repo} #{tom['id']}: LỖI ĐỌC ({str(e)[:80]})")
                loi += 1
                continue
            moi, doi = bien_doi(rs, doi_check)
            co_pr = any(x.get("type") == "pull_request" for x in rs.get("rules", []))
            if co_pr and rs.get("enforcement") != "active":
                print(f"{repo} #{tom['id']} `{rs.get('name')}`: LỆCH - enforcement `{rs.get('enforcement')}` (cần active, sửa tay)")
                lech += 1
                tay += 1
            bao_ve = bao_ve or (co_pr and rs.get("enforcement") == "active")
            if not doi:
                print(f"{repo} #{tom['id']} `{rs.get('name')}`: khớp mẫu")
                continue
            if quyen not in ("admin", "maintain", "write"):
                print(f"{repo} #{tom['id']}: BỎ QUA - {NGUOI_DUYET} quyền `{quyen}` (cần write+, ADR-0011 2.4)")
                lech += 1
                loi += 1
                continue
            print(f"{repo} #{tom['id']} `{rs.get('name')}`: " + "; ".join(doi))
            lech += 1
            if not a.ghi:
                continue
            os.makedirs(SAO_LUU, mode=0o700, exist_ok=True)
            tep = os.path.join(SAO_LUU, f"{ten}-{tom['id']}-{time.strftime('%Y%m%d-%H%M%S')}.json")
            with open(tep, "w", encoding="utf-8") as f:
                json.dump(rs, f, ensure_ascii=False, indent=2)
            ma, out = gh(["-X", "PUT", f"repos/{repo}/rulesets/{tom['id']}", "--input", "-"], nhap=json.dumps(moi))
            if ma != 0:
                print(f"  LỖI GHI (mã {ma}): {out[:160]} - bản cũ: {tep}")
                loi += 1
            else:
                print(f"  ĐÃ GHI - bản cũ: {tep}")
        if not bao_ve:
            print(f"{repo}: LỆCH - không có ruleset nhánh `active` nào có luật pull_request (tạo theo ADR-0011 2.1, sửa tay)")
            lech += 1
            tay += 1
    if a.ghi:
        return 1 if loi else 0
    sua_duoc = lech - tay
    print(f"{lech} ruleset lệch mẫu" + (f" - {sua_duoc} sửa bằng --ghi (chủ dự án chạy)" if sua_duoc else "")
          + (f"; {tay} phải sửa tay trên GitHub (--ghi không sửa được)" if tay else ""))
    return 1 if lech else 0


if __name__ == "__main__":
    sys.exit(main())
