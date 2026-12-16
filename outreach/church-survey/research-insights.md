# Metro Vancouver church outreach research — insights

**Research date:** 13 December 2025  
**Method:** Targeted web search (parent agent: Vancouver → Burnaby/NW/Delta → Surrey/Langley → North/Richmond/Tri, **in sequence**) → verify on church-owned **staff / leadership / team** pages (see [PHASE1-RUNBOOK.md](PHASE1-RUNBOOK.md)). Merged via `merge-partials.ps1`. Subagents are not used for discovery.

## Coverage vs target

| Metric | Result |
|--------|--------|
| **Merged rows** | **68** distinct congregations (added Christ Church Kitsilano; 13 Dec 2025) |
| **Target** | 50± (min 40) — **met** (province-wide optional for more denominational depth) |
| **Named contact + church-domain personal email** | **52** rows |
| **Intentional “Church office” rows (generic inbox, no named pastor)** | **8** rows |
| **Blank Email** | **0** |
| **Municipalities** | Vancouver, Burnaby, New Westminster, Delta, Coquitlam, Surrey, Langley, Richmond, North Vancouver, West Vancouver, Port Coquitlam |

## Role quality (vs old `/contact` scrape)

- **Outreach-named roles found:** Dave Sattler (NSAC), Carla Wilks (Mount Seymour UC), Jamie Gillies (Peace Portal), Nicole Preston (Broadway Vancouver), Mark Buhler (Faith Fellowship), Mark Krampitz (Connections, River Valley), Andrew Au (Revive / Capstan English), Roselyn Tonge (Dwelling Place), John Best (Willingdon global/local outreach).
- **Small-groups / life-groups language** appears on most evangelical and many mainline sites; Catholic and some Anglican rows often route through parish office.

## Tools and platforms (from pages searched)

- **Planning Center / Church Center:** Tenth life groups (`tenth.churchcenter.com`).
- **Church management:** Westside references implementing ChMS for ~120 weekly volunteers (personal staff bio cross-linked to church).
- **Squarespace / Tilma / The Church Co:** common on contact-only pages (Royal City, Point, Cap).
- **Alpha, Kairos, small groups** named on NWCRC, Peace Portal, NLCC.

## Gaps for survey questions

- **Connection vs attendance:** Many churches describe groups clearly but do not publish who owns “assimilation” or neighbour-aware engagement beyond Sunday.
- **Multi-site / networks:** Willingdon, Christ City family, Broadway, NLCC — survey should ask how tools work across campuses.
- **Christ City (charity `814302253RR0001`):** Hub `christcitychurch.ca`. Plants on list with `parent_charity` CRA stamp: **Covenant City**, **Sunrise**, **Christ Church Kitsilano** (`christchurchkitsilano.ca`). **Redeemer City** (Surrey) is a related plant with **own** BN `700217425RR0001`. Not a plant: **Kitsilano Christian Community Church** (`kitschurch.com`).
- **Form-only contact:** ~25% of rows need form outreach or follow-up click to staff PDF; email-first campaign should segment these.

## Contact validation after manual CRA fixes (13 Dec 2025)

When Stephen supplies an official site or BN, **re-fetch that URL** and refresh the row (do not carry forward old partial research). Examples: **Church of God in Vancouver** ([contact-us](https://www.thechurchofgodinvancouver.org/contact-us/)) → `admin@churchofgodinvan.org`, church office (not eastsidechurch.ca / Drew Weber). **Revive** ([cacweb.ca/ministries/revive.html](https://cacweb.ca/ministries/revive.html)) → Andrew Au, Pastor of English Ministry; parent CRA BN Capstan Alliance.

## Email sleuthing pass (13 Dec 2025)

**Policy:** If a row had a **person’s name** but only `info@` / `office@` / `admin@`, search `site:<church-domain> <name> email` on the church’s own site. Upgrade to a published personal/role address on that domain, **swap to a better named contact** on the same church, or **drop the row**.

**Upgraded (examples):** `pastor.sion@nwcrc.ca`, `r.walker@standrewswesley.com`, `jenna@willoughbychurch.com`, `kevin@coasthillschurch.com`, `nick@surreyalliancechurch.org`, `daniel@redeemercity.ca`, `ron@richmondalliancechurch.com`, `ingridj@rside.ca` (Riverside — Home Church / women’s ministry).

**Removed (bad geography or no personal on domain):** Royal City Baptist (`royalcity.org` is Guelph ON, not New Westminster); North Shore Community Church / `nscc.live` (wrong congregation — Oyster Bay NY PCA, not North Van); Point Church (Mac Johnson, info@ only); Coastal Church Pitt Meadows campus row; Cloverdale Baptist, Crossridge, Surrey City Church (`admin@` only), duplicate Peace Portal (Ty Olson); Richmond Chinese Baptist `info@` only; Highlands UC and Lions Gate (`churchoffice@` / `info@` only for named lead pastor).

**Still generic with a named person (review before CASL send):** Doug Wiebe (`aac.mainoffice@aldergrovealliance.org`); Revive Richmond `Revive.info@cacweb.ca` (CAC web domain, not church-owned); Rodrigo Justino `moderator@nlcc.ca`.

## Data quality notes

- No row should be sent without opening **Source URL** once more before launch.
- Prefer role email over `info@` where both exist (Peace Portal Alliance: `justinl@peaceportalchurch.com`).
- LinkedIn-only contacts were **not** used; third-party pages only when church site failed to load (none in final merge).

## CRA T3010 revenue (BC open data, 13 Dec 2025)

Joined `financial_d_and_schedule_6_2025_updated.csv` to BC `ident_2025` (+ church **weburl** where available). Artifacts in this folder:

| File | Purpose |
|------|---------|
| `cra-bc-ident-2025.csv` | 11,594 BC charities (tombstone) |
| `cra-bc-financial-2025.csv` | BC rows only (~11,566 BNs) with **4700** total revenue |
| `cra-match-review.csv` | Match audit (method + confidence) |
| `enrich-cra-bc.py` | Re-run after editing list: `python enrich-cra-bc.py` |

**Master list** `metro-vancouver-churches.csv` now has: `CRA_BN`, `CRA_Legal_Name`, `CRA_City`, `CRA_FPE`, `CRA_Total_Revenue_4700`, `CRA_Total_Expenditures_4950`, `CRA_Match_Method`, `CRA_Match_Confidence`.

**Sort order:** Named contacts first by **CRA revenue descending**; **church/parish office** rows last (same revenue sort within that block). Applied in `enrich-cra-bc.py` (`python enrich-cra-bc.py --sort-only` to resort without re-joining CRA).

- **~65/67** rows linked to a BN; **~61 high** confidence after overrides + weburl + fuzzy sanity checks.
- **Manual CRA supplement (BN absent from local 2025 open-data file):** First Lutheran `118918390RR0001` — FPE **2025-12-31**, revenue **184,358**, expenses **175,609** from CRA Quick View in `MANUAL_CRA_SUPPLEMENT`.
- **Review:** RCAV parishes (diocesan BN), Cedar Park (CRA name *Refuge Church Ladner*), Dwelling Place / Riverside (Foursquare regional BNs). Church of God in Vancouver → BN `873217004RR0001` (override).
- Re-running `merge-partials.ps1` **drops** CRA columns; run `enrich-cra-bc.py` again after any merge.

Use **4700** as annual scale for prioritization only — not emailed to churches.

## LGBTQ public stance research

**File:** `lgbtq-stances.csv` (separate from mail-merge list).

| Pass | Scope | Status |
|------|--------|--------|
| **Mainline first pass** | 8 United Church of Canada, 2 Anglican (Diocese of New Westminster), 1 ELCIC | **11 rows** (14 Dec 2025) |
| **Obvious non-affirming pass** | 2 RCAV Catholic, 10 C&MA, 2 CRC, 4 MB, 1 PAOC, 1 Church of God, 1 ACOP | **22 rows** (14 Dec 2025) |
| **Denomination pass 3** | CBWC, FEBC/Fellowship Pacific, EFCC, PAOC (+ Forest City), Foursquare (2), Vineyard (2), Christ City plants (4) + hub refresh, MB (NLCC, Centre, Coast Hills, Northview), Willingdon, River Valley AG, South Delta explicit, Cap Church affirming, Langley Mennonite affirming, thin-evidence non-denoms (6) | **36 rows** (14 Dec 2026); **68/68** congregations on master list |

**Coding (mainline pass):**

- `Public_Stance`: `affirming` for this pass (national mainline policies treated as affirming where local signal is thin).
- `Local_Signal`: `affirming_ministry_certified` (Affirm United / Reconciling in Christ), `congregation_explicit`, or `denomination_policy` (UCC national; no local LGBTQ page).
- `Confidence`: `high` when congregation or certifying network publishes explicit policy; `medium` when only denomination-level + generic welcome.

**Obvious-no pass:** One national/archdiocesan source per family (`denomination_hierarchy`, all `non-affirming`, confidence `high`). RCAV note: 2023 Fiducia Supplicans allows limited pastoral blessings without recognizing same-sex marriage.

**Denomination pass 3:** Batch by family where possible (shared `Primary_Source_URL`). **Affirming outliers in this pass:** Cap Church (explicit LGBTQ inclusion/leadership), Langley Mennonite Fellowship (full LGBTQ+ participation). **Hub refresh:** Christ City hub row now uses published `christcitychurch.ca/beliefs` (man–woman marriage) with C&MA PDF as secondary. **Medium/low rows:** independent or non-denom churches with no marriage/LGBTQ page (The Bridge, Centre Point, Granville, Revolution, Living Hope, NS Christian Centre); Ladner/White Rock/Burnaby North/Vancouver Chinese where affiliation is inferred from network or geography.

**Coverage:** Every row in `metro-vancouver-churches.csv` has a matching `Church_Name` in `lgbtq-stances.csv` (68 rows). Tallies: **affirming 15**, **non-affirming 53** (includes UCC `medium` denomination-policy rows).

## Send priority (email batches)

`metro-vancouver-churches.csv` is sorted by **`Send_Wave`** then **`Send_Rank`**. New columns: `Send_Wave`, `Send_Rank`, `Geo_Bucket`, `Priority_Notes`.

| Wave | Who | Count |
|------|-----|------:|
| **1** | Affirming + named + Vancouver / North Van (meetable) | 7 |
| **2** | Named outreach-shaped Van / North Van (lower LGBTQ alignment) | 8 |
| **3** | West Vancouver | 5 |
| **4** | Remaining Van / North Van (office-only, CRA caveats) | 11 |
| **5** | Burnaby / Richmond / New Westminster | 12 |
| **6** | Outer metro (Surrey, Langley, Delta, Tri-Cities, etc.) | 25 |

CRA caveats called out in `Priority_Notes` for The Bridge and Northview. Start emailing Wave 1.

## Next: Phase 2

Use connection tools, relationship wins, drop-off points, and multi-campus coordination as survey themes (see `survey-questions.md` when drafted).