"""Join metro-vancouver-churches.csv to CRA 2025 open data (BC only).

After any BN_OVERRIDES or official-site URL change, re-verify Contact name, Role,
Email, and Source URL on the church's own pages (this script does not update contacts).
"""
from __future__ import annotations

import csv
import re
import urllib.parse
from collections import defaultdict
from pathlib import Path

DIR = Path(__file__).resolve().parent
CHURCHES_CSV = DIR / "metro-vancouver-churches.csv"
IDENT_CSV = DIR / "cra-ident-2025.csv"
WEBURL_CSV = DIR / "cra-weburl-2025.csv"
FIN_CSV = Path(r"C:\Users\srathjen\Downloads\financial_d_and_schedule_6_2025_updated.csv")
BC_FIN_OUT = DIR / "cra-bc-financial-2025.csv"
BC_IDENT_OUT = DIR / "cra-bc-ident-2025.csv"
REVIEW_CSV = DIR / "cra-match-review.csv"

STOPWORDS = {
    "the", "of", "and", "at", "in", "church", "churches", "community", "christian",
    "evangelical", "ministries", "ministry", "fellowship", "congregation", "society",
    "association", "corp", "corporation", "inc", "ltd", "bc", "canada",
}

MUNI_CITY_ALIASES: dict[str, set[str]] = {
    "burnaby": {"burnaby"},
    "vancouver": {"vancouver"},
    "new westminster": {"new westminster"},
    "delta": {"delta", "ladner", "tsawwassen"},
    "richmond": {"richmond"},
    "north vancouver": {"north vancouver"},
    "west vancouver": {"west vancouver"},
    "surrey": {"surrey", "cloverdale", "fleetwood", "white rock", "south surrey"},
    "langley": {"langley", "aldergrove", "willoughby", "walnut grove"},
    "coquitlam": {"coquitlam"},
    "port coquitlam": {"port coquitlam", "poco"},
    "port moody": {"port moody", "port coquitlam"},
}

# Verified BN overrides (CRA ident + weburl on church site)
BN_OVERRIDES: dict[str, str] = {
    "Willingdon Church": "802772277RR0001",
    "New Westminster Christian Reformed Church": "119233054RR0001",
    "Burnaby Alliance Church": "118821545RR0001",
    "Richmond Alliance Church": "107894867RR0001",
    "Capilano Christian Community (Cap Church)": "118837723RR0001",
    "Surrey Alliance Church": "119206472RR0001",
    "Langley Vineyard": "119286482RR0001",
    "Kitsilano Christian Community Church": "130841612RR0001",
    "Christ Church Cathedral": "106917958RR0001",
    "North Shore Christian Centre": "132883398RR0001",
    "Northview Community Church": "847519618RR0001",
    "New Life Assembly": "107832271RR0001",
    "Cedar Park Church": "106883333RR0001",  # CRA legal name: Refuge Church Ladner (cedarparkchurch.org)
    "Church of God in Vancouver": "873217004RR0001",  # thechurchofgodinvancouver.org
    "Bridge Community Church": "895681047RR0001",
    "Revive Richmond (Capstan Alliance)": "726543119RR0001",  # English ministry; cacweb.ca/ministries/revive.html
    "Centre Point Church": "833762859RR0001",
    "Tsawwassen United Church": "108144387RR0001",  # Tsawwassen Pastoral Charge (UC); tsawwassenunitedchurch.ca
    "First Lutheran Church": "118918390RR0001",  # firstlutheranvancouver.com
}

# Church plants operating under a parent registered charity (outreach row stays local; CRA totals = parent)
PARENT_CHARITY_BNS: dict[str, str] = {
    "Covenant City Church": "814302253RR0001",
    "Sunrise Church": "814302253RR0001",
    "Christ Church Kitsilano": "814302253RR0001",
}

# BNs verified on CRA but missing from the local 2025 open-data extract (see CRA T3010 public view).
MANUAL_CRA_SUPPLEMENT: dict[str, dict] = {
    "118918390RR0001": {
        "Legal Name": "FIRST LUTHERAN CHURCH OF VANCOUVER, BRITISH COLUMBIA",
        "City": "VANCOUVER",
        "FPE": "2025-12-31",
        "4700": 184358,
        "4950": 175609,
        "source": "https://apps.cra-arc.gc.ca/ebci/hacc/srch/pub/t3010ovrvw/118918390RR0001/0",
    },
}


def norm(s: str) -> str:
    s = s.lower()
    s = re.sub(r"[^a-z0-9\s]", " ", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s


def tokens(s: str) -> set[str]:
    return {t for t in norm(s).split() if t and t not in STOPWORDS and len(t) > 2}


def domain_from_row(email: str, url: str) -> str | None:
    for raw in (email, url):
        if not raw:
            continue
        raw = raw.strip()
        if "@" in raw and not raw.startswith("http"):
            dom = raw.split("@", 1)[1].lower()
            if dom and "rcav.org" not in dom:
                return dom.split("/")[0]
        if "://" in raw or raw.startswith("www."):
            try:
                if not raw.startswith("http"):
                    raw = "https://" + raw
                host = urllib.parse.urlparse(raw).netloc.lower()
                if host.startswith("www."):
                    host = host[4:]
                if host:
                    return host
            except Exception:
                pass
    return None


def city_ok(municipality: str, cra_city: str) -> bool:
    m = norm(municipality)
    c = norm(cra_city)
    aliases = MUNI_CITY_ALIASES.get(m, {m})
    return any(a in c or c in a for a in aliases) or m in c or c in m


def load_bc_ident() -> list[dict]:
    rows = []
    with IDENT_CSV.open(newline="", encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            if row.get("Province") == "BC":
                rows.append(row)
    return rows


def load_national_ident_by_bn() -> dict[str, dict]:
    by_bn: dict[str, dict] = {}
    with IDENT_CSV.open(newline="", encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            bn = row.get("BN", "")
            if bn:
                by_bn[bn] = row
    return by_bn


def load_weburl_by_domain() -> dict[str, list[str]]:
    by_dom: dict[str, list[str]] = defaultdict(list)
    if not WEBURL_CSV.exists():
        return by_dom
    with WEBURL_CSV.open(newline="", encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            bn = row.get("BN", "")
            url = (row.get("Contact URL", "") or "").strip().strip('"').lower()
            if not url.startswith("http"):
                url = "https://" + url.lstrip("/")
            dom = domain_from_row("", url)
            if bn and dom:
                if bn not in by_dom[dom]:
                    by_dom[dom].append(bn)
    return by_dom


def pick_bn_for_domain(
    dom: str,
    municipality: str,
    church_name: str,
    by_dom: dict[str, list[str]],
    ident_by_bn: dict[str, dict],
) -> tuple[str, str]:
    """Return (bn, confidence)."""
    cands = by_dom.get(dom, [])
    if not cands:
        return "", ""
    if len(cands) == 1:
        return cands[0], "high"
    in_muni = [b for b in cands if city_ok(municipality, ident_by_bn.get(b, {}).get("City", ""))]
    pool = in_muni or cands
    best_bn, best_s = "", 0.0
    for bn in pool:
        s = score_match(church_name, municipality, ident_by_bn[bn])
        if s > best_s:
            best_s = s
            best_bn = bn
    if not best_bn:
        return pool[0], "review"
    return best_bn, "high" if best_s >= 0.55 and in_muni else "review"


def load_financial_for_bns(bns: set[str]) -> dict[str, dict]:
    out: dict[str, dict] = {}
    with FIN_CSV.open(newline="", encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            bn = row.get("BN", "")
            if bn not in bns:
                continue
            prev = out.get(bn)
            if prev:
                # keep latest FPE
                if row.get("FPE", "") < prev.get("FPE", ""):
                    continue
            out[bn] = row
    return out


def score_match(church_name: str, municipality: str, cra: dict) -> float:
    if not city_ok(municipality, cra.get("City", "")):
        return 0.0
    ct = tokens(church_name)
    lt = tokens(cra.get("Legal Name", ""))
    at = tokens(cra.get("Account Name", ""))
    if not ct:
        return 0.0
    overlap = len(ct & lt) / len(ct)
    overlap_a = len(ct & at) / len(ct)
    best = max(overlap, overlap_a)
    if best == 0 and norm(church_name) in norm(cra.get("Legal Name", "")):
        best = 0.5
    cat = cra.get("Category", "")
    if cat == "0030":
        best += 0.05
    return best


def amt(row: dict, key: str) -> int | None:
    v = (row.get(key) or "").strip()
    if not v:
        return None
    try:
        return int(float(v))
    except ValueError:
        return None


def is_lower_priority_office_row(ch: dict) -> bool:
    """Generic inbox / parish office rows — sorted to bottom of master list (see merge-partials.ps1)."""
    cn = (ch.get("Contact name") or "").strip()
    role = (ch.get("Role") or "").strip()
    email = (ch.get("Email") or "").strip()
    if re.match(r"(?i)^(Church office|Parish office)$", cn):
        return True
    if re.search(r"(?i)(Church office|Parish office)", role):
        return True
    if not cn and re.match(r"(?i)^(info|office|admin|hello|churchoffice)@", email):
        return True
    return bool(not cn and not role and email)


def revenue_sort_key(ch: dict) -> int:
    rev = amt(ch, "CRA_Total_Revenue_4700")
    return rev if rev is not None else -1


def sort_church_rows(churches: list[dict]) -> None:
    """Named contacts first (CRA revenue desc), then church/parish office rows (revenue desc)."""
    churches.sort(
        key=lambda ch: (
            is_lower_priority_office_row(ch),
            -revenue_sort_key(ch),
            norm(ch.get("Church", "")),
        )
    )


def write_churches_csv(churches: list[dict]) -> None:
    if not churches:
        return
    base_fields = list(churches[0].keys())
    for k in [
        "CRA_BN", "CRA_Legal_Name", "CRA_City", "CRA_FPE",
        "CRA_Total_Revenue_4700", "CRA_Total_Expenditures_4950",
        "CRA_Match_Method", "CRA_Match_Confidence",
    ]:
        if k not in base_fields:
            base_fields.append(k)
    with CHURCHES_CSV.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=base_fields, extrasaction="ignore", quoting=csv.QUOTE_MINIMAL)
        w.writeheader()
        w.writerows(churches)


def sort_churches_only() -> None:
    with CHURCHES_CSV.open(newline="", encoding="utf-8-sig") as f:
        churches = list(csv.DictReader(f))
    sort_church_rows(churches)
    write_churches_csv(churches)
    office_n = sum(1 for ch in churches if is_lower_priority_office_row(ch))
    print(f"Sorted {len(churches)} rows in {CHURCHES_CSV.name} ({office_n} office rows at bottom)")


def main() -> None:
    bc_ident = load_bc_ident()
    with BC_IDENT_OUT.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=bc_ident[0].keys())
        w.writeheader()
        w.writerows(bc_ident)

    bc_bns = {r["BN"] for r in bc_ident}
    pinned_bns = set(BN_OVERRIDES.values()) | set(PARENT_CHARITY_BNS.values())
    fin_by_bn = load_financial_for_bns(bc_bns | pinned_bns)

    fin_fields = ["BN", "FPE", "Section Used", "4700", "4950", "5100"]
    with BC_FIN_OUT.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fin_fields, extrasaction="ignore")
        w.writeheader()
        for bn in sorted(fin_by_bn):
            w.writerow(fin_by_bn[bn])

    web_by_dom = load_weburl_by_domain()
    ident_by_bn = {r["BN"]: r for r in bc_ident}
    national_ident_by_bn = load_national_ident_by_bn()

    churches: list[dict] = []
    with CHURCHES_CSV.open(newline="", encoding="utf-8-sig") as f:
        churches = list(csv.DictReader(f))

    review_rows = []
    for ch in churches:
        name = ch["Church"]
        muni = ch["Municipality"]
        dom = domain_from_row(ch.get("Email", ""), ch.get("Contact page URL", ""))

        bn = ""
        method = ""
        confidence = ""

        if name in PARENT_CHARITY_BNS:
            bn = PARENT_CHARITY_BNS[name]
            method = "parent_charity"
            confidence = "high"
        elif BN_OVERRIDES.get(name):
            bn = BN_OVERRIDES[name]
            method = "override"
            confidence = "high"
        elif dom and web_by_dom.get(dom):
            bn, confidence = pick_bn_for_domain(dom, muni, name, web_by_dom, ident_by_bn)
            method = "weburl_domain"

        if not bn:
            best_score = 0.0
            best_bn = ""
            for cra in bc_ident:
                s = score_match(name, muni, cra)
                if s > best_score:
                    best_score = s
                    best_bn = cra["BN"]
            if best_score >= 0.55:
                bn = best_bn
                method = "name_city_fuzzy"
                confidence = "high" if best_score >= 0.75 else "review"
            elif best_score >= 0.4:
                bn = best_bn
                method = "name_city_fuzzy"
                confidence = "low"

        cra_row = ident_by_bn.get(bn or "") or national_ident_by_bn.get(bn or "", {})
        # Reject absurd fuzzy hits (e.g. City of Richmond ↔ Covenant City Church)
        legal = (cra_row.get("Legal Name") or "").upper()
        if bn and method == "name_city_fuzzy":
            if legal.startswith("CITY OF ") and "church" in norm(name):
                bn, method, confidence = "", "", ""
                cra_row = {}
            elif legal.startswith("CITY OF ") and "city" not in norm(name):
                bn, method, confidence = "", "", ""
                cra_row = {}
            if "JEHOVAH" in legal and "jehovah" not in norm(name):
                bn, method, confidence = "", "", ""
                cra_row = {}
            if "FAMILY SERVICES" in legal and "church" in norm(name):
                bn, method, confidence = "", "", ""
                cra_row = {}
            if "CHURCH OF CHRIST" in legal and "revive" in norm(name):
                bn, method, confidence = "", "", ""
                cra_row = {}
            if "FIRST CHURCH OF THE NAZARENE" in legal and "lutheran" in norm(name):
                bn, method, confidence = "", "", ""
                cra_row = {}

        fin_row = fin_by_bn.get(bn or "", {})
        manual = MANUAL_CRA_SUPPLEMENT.get(bn or "", {})
        if manual and not cra_row.get("Legal Name"):
            cra_row = {
                **cra_row,
                "Legal Name": manual.get("Legal Name", ""),
                "City": manual.get("City", cra_row.get("City", "")),
            }

        rev = amt(fin_row, "4700")
        exp = amt(fin_row, "4950")
        if manual and rev is None and manual.get("4700") is not None:
            rev = int(manual["4700"])
            exp = int(manual["4950"]) if manual.get("4950") is not None else None

        cra_fpe = fin_row.get("FPE", "") or manual.get("FPE", "")

        ch["CRA_BN"] = bn or ""
        ch["CRA_Legal_Name"] = cra_row.get("Legal Name", "")
        ch["CRA_City"] = cra_row.get("City", "")
        ch["CRA_FPE"] = cra_fpe
        ch["CRA_Total_Revenue_4700"] = str(rev) if rev is not None else ""
        ch["CRA_Total_Expenditures_4950"] = str(exp) if exp is not None else ""
        ch["CRA_Match_Method"] = method
        ch["CRA_Match_Confidence"] = confidence

        review_rows.append({
            "Church": name,
            "Municipality": muni,
            "Domain": dom or "",
            "CRA_BN": bn or "",
            "CRA_Legal_Name": cra_row.get("Legal Name", ""),
            "CRA_City": cra_row.get("City", ""),
            "Revenue_4700": rev or "",
            "Match": confidence,
            "Method": method,
        })

    sort_church_rows(churches)
    write_churches_csv(churches)
    office_n = sum(1 for ch in churches if is_lower_priority_office_row(ch))

    with REVIEW_CSV.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(review_rows[0].keys()))
        w.writeheader()
        w.writerows(review_rows)

    matched = sum(1 for r in review_rows if r["CRA_BN"])
    high = sum(1 for r in review_rows if r["Match"] == "high")
    print(f"BC charities in ident: {len(bc_ident)}")
    print(f"BC rows in financial subset: {len(fin_by_bn)}")
    print(f"Churches matched to BN: {matched}/{len(review_rows)} (high confidence: {high})")
    print(f"Wrote {CHURCHES_CSV.name} ({office_n} office rows at bottom), {BC_IDENT_OUT.name}, {BC_FIN_OUT.name}, {REVIEW_CSV.name}")


if __name__ == "__main__":
    import sys

    if len(sys.argv) > 1 and sys.argv[1] == "--sort-only":
        sort_churches_only()
    else:
        main()