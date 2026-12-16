# Pause 3 — Stephen checklist (Church Connection Survey)

Do this after schema, Apex/LWC, email template, and Lead import are in the org.

## Experience Builder

1. Create a public page route **`/church-survey`** on the FIMBY Experience Cloud site.
2. Add **`fimbyChurchSurvey`** to the content region.
3. Publish the site (or wait for the post-LWC publish already queued).

## Guest profile (manual — do not deploy Profiles)

1. Apex class access: **`FimbyChurchSurveyController`**
2. Object permissions on **`Church_Survey_Response__c`**: create (+ read if needed for guest)
3. Confirm guest can load the LWC on `/church-survey`

## Org-wide email

1. Add **`stephen@strathconavineyard.com`** as Org-Wide Email Address (display **Stephen Rathjen**).
2. Confirm SPF/DKIM for `strathconavineyard.com`.
3. Fill **CASL street address** in the Invite email template footer before Wave 1.

## Campaign

1. Create Campaign e.g. **Church Connection Survey 2026**.
2. Member statuses: Planned, Sent, Responded, Wants Call, Curious About FIMBY, Unsubscribed (match Apex status strings where used).
3. Add imported Church_Outreach Leads as members.

## QA

- [ ] Wave 1 Lead `Survey_URL__c` opens survey with correct greeting
- [ ] Anonymous `/church-survey` (no `t`) submits
- [ ] Unsubscribe link (`&unsub=1`) shows confirmation and sets `HasOptedOutOfEmail`
- [ ] Desktop + 393×851

## Send Wave 1

- List view: `FIMBY_Lead_Type__c = Church_Outreach` AND `Church_Send_Wave__c = 1` AND not opted out
- Template: **Church Connection Survey Invite** (plain text)
- From: **stephen@strathconavineyard.com**
- Mark Campaign Members **Sent**
