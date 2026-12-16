# Phase 1: Church contact research (Metro Vancouver)

**Owner:** Stephen Rathjen / FIMBY outreach  
**Target:** 50± churches (minimum 40 verified) across Greater Metro Vancouver  
**Model:** Four geographic **work packages** run in the **parent agent** (WebSearch is not available to subagents). Parent merges partial CSVs and writes insights. Do not assign Phase 1 discovery to subagents unless WebSearch is confirmed for them.

## Non-negotiable methodology

### Do

1. **Discovery via targeted web search** — every row starts from search, not URL guessing.
   - Example queries: `Vancouver church outreach pastor staff`, `site:westsidechurch.org staff community`, `Surrey BC church small groups pastor email`, `Burnaby United Church minister contact`.
   - Use municipality + denomination diversity intentionally (evangelical, mainline, Catholic, Orthodox, multicultural congregations).
2. **Open the church’s own site** — confirm the congregation is in Metro Vancouver (address or campus list).
3. **Use the right page for the contact** (in order):
   - Staff / leadership / our-team / meet-the-team / about/staff
   - Ministries → community engagement / small groups / outreach (named leader)
   - **Only if no named leader:** church office on contact page (note “Church office” in Role; blank Email if form-only)
4. **Role priority** (pick highest available):
   - Outreach / community engagement / local missions / connections pastor
   - Small groups / life groups / community groups pastor or director
   - Associate or executive pastor with groups in title
   - Senior / lead pastor (last resort)
5. **Record provenance:** `Source URL` = exact page where name/role/email was taken. `Contact page URL` = page you’d send someone to write the church (may differ).
6. **CASL:** Skip churches whose site says no unsolicited email. Prefer role-specific published emails; do not harvest emails from PDFs or third-party directories.

### Do not

- **Do not** bulk-probe `https://<domain>/contact` (or `/contact-us`) from a hard-coded domain list.
- **Do not** use `fetch-church-contacts.ps1` or regex-scrape contact pages as primary research.
- **Do not** include aggregator-only data (Google Maps, Yelp, Church Finder) without verifying on the church site.
- **Do not** invent emails or guess staff names.

### If WebSearch is unavailable

Stop and report `BLOCKED: WebSearch unavailable` — do not substitute with domain guessing.

## Geographic shards (sequential passes in parent agent)

| Shard | Municipalities | Partial CSV | Rows |
|-------|----------------|-------------|------|
| A | City of Vancouver | `partial-vancouver.csv` | 12–15 |
| B | Burnaby, New Westminster, Delta | `partial-burnaby-nw-delta.csv` | 12–15 |
| C | Surrey, Langley, White Rock | `partial-surrey-langley.csv` | 12–15 |
| D | Richmond; N/W Vancouver; Coquitlam, Port Moody, Port Coquitlam | `partial-north-richmond-tri.csv` | 15–18 |

**Reference quality:** existing `partial-vancouver.csv` (search-derived staff pages) is the template. Re-verify or replace rows that only used `/contact`.

## CSV columns

```text
Church,Denomination,Municipality,Contact name,Role,Email,Contact page URL,Source URL,Community ministries,Personalization hook
```

- Quote fields that contain commas.
- `Personalization hook`: one sentence referencing something specific from their site (ministry name, program, neighborhood).
- Email blank only when the church publishes a form and no role-specific email on the Source URL.

## Parent merge (after all partials)

1. Concatenate partials → dedupe by normalized church name + primary domain.
2. Write `metro-vancouver-churches.csv` (final).
3. Write `research-insights.md` from patterns across **staff/leadership** pages (tools, groups language, gaps).
4. Spot-check 10 random rows: Source URL loads, Metro address, role fits priority rules.

## PAUSE 1

Stephen reviews final CSV + insights; decides province-wide expansion if &lt; 40 rows.