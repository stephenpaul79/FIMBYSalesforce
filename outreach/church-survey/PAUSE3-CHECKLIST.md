# Pause 3 — Stephen checklist (Church Connection Survey)

Do this after schema, Apex/LWC, email template, and Lead import are in the org.

## Experience Builder

1. Public page route **`/neighbour-survey`** is live on the FIMBY Experience Cloud site.
2. Add **`fimbyChurchSurvey`** to the content region.
3. Publish the site (or wait for the post-LWC publish already queued).

## Guest profile / permission set (manual — do not deploy Profiles)

1. Assign permission set **`FIMBY_Church_Survey`** to the Experience Cloud guest user (covers Apex class + `Church_Survey_Response__c` + Lead survey FLS), **or** grant the same manually on the guest profile.
2. Confirm guest can load the LWC on `/neighbour-survey` and submit anonymously.

## Org-wide email

1. Add **`stephen@strathconavineyard.com`** as Org-Wide Email Address (display **Stephen Rathjen**).
2. Confirm SPF/DKIM for `strathconavineyard.com`.
3. Fill **CASL street address** in the Invite email template footer before Wave 1.

## Campaign

1. ~~Create Campaign e.g. **Church Connection Survey 2026**.~~ Done (`701OL000012bCGjYAM`).
2. ~~Member statuses: Planned, Sent, Responded, Wants Call, Curious About FIMBY, Unsubscribed.~~ Done.
3. ~~Add imported Church_Outreach Leads as members.~~ Done (68 Planned).

## QA

- [ ] Wave 1 Lead `Survey_URL__c` opens survey with correct greeting
- [ ] Anonymous `/neighbour-survey` (no `t`) submits
- [ ] Unsubscribe link (`&unsub=1`) shows confirmation and sets `HasOptedOutOfEmail`
- [ ] Desktop + 393×851

## Send Wave 1

- List view: `FIMBY_Lead_Type__c = Church_Outreach` AND `Church_Send_Wave__c = 1` AND not opted out
- Template: **Church Connection Survey Invite** (plain text)
- From: **stephen@strathconavineyard.com**
- Mark Campaign Members **Sent**
