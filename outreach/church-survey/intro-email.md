# Church connection survey intro email

**Phase 2 locked copy (13 Dec 2025; plain-text send, Dec 2026).** Common body + per-lead hook from `metro-vancouver-churches.csv` column `Personalization hook`.

## Send identity

| Setting | Value |
|---------|--------|
| Format | **Plain text** Salesforce Email Template (no FIMBY HTML shell) |
| From | `stephen@strathconavineyard.com` (org-wide; display **Stephen Rathjen**) |
| Reply-To | Same |

## Subject line options (pick one for the Campaign)

1. **Hoping to learn from you, Stephen (Strathcona Vineyard)** *(Recommended)*
2. Neighbours, everyday life, and Sunday
3. A short question about your congregation and your block

## Merge fields (Salesforce Lead)

| Token | Source |
|-------|--------|
| `{!Lead.FirstName}` | Lead first name (or salutation) |
| `{!Lead.Personalization_Hook__c}` | Import from CSV hook column |
| `{!Lead.Survey_URL__c}` | Formula: `https://our.fimby.com/neighbour-survey?t=` + token |
| `{!Lead.Survey_Unsubscribe_URL__c}` | Same base + `?t=` + token + `&unsub=1` |

## Email body (plain text for SF template)

---

Hi {!Lead.FirstName},

{!Lead.Personalization_Hook__c}

My name is Stephen Rathjen. I'm a part of the Strathcona Vineyard, a small church in the DTES. I also serve on its board. I've been in this neighbourhood a long time, and I know that community doesn't come easy. Our busy lives make it easy to stay in our own lanes, and for some there can be a real gap connecting with others outside of Sundays.

As we have wrestled with this, and hoped for more, I've been wondering how other congregations and the neighbours around them share everyday life outside Sundays: borrowing, lending, asking, offering, trusting one another. What do they see working? What gets in the way?

Would you be open to sharing your insights? If you have a few quiet minutes, I would be grateful. I put together a few questions, mostly checkboxes, with room for a line in your own words if something matters. No rush; here's the link:

{!Lead.Survey_URL__c}

If you have more to tell, you can ask at the end for a brief call, or for a summary of what other leaders shared.

If you'd rather not hear from me about this, you're welcome to unsubscribe: {!Lead.Survey_Unsubscribe_URL__c} (or reply "unsubscribe").

Thanks for your time, and for whatever you're willing to share. Glad we're in this together, moving the kingdom forward bit by bit.

Stephen Rathjen
DTES Vancouver · Strathcona Vineyard

PS: I've been building a neighbour-connecting tool called FIMBY (https://fimby.com), Family in My Backyard, to meet a need in our community. Your answers would help us discern whether FIMBY could be helpful to others, or stay close to home.

---

FIMBY / Stephen Rathjen
[CASL: add street address before Wave 1]
[City, Province, Postal code]

---

## CASL footer

Replace the bracketed address lines above with the real mailing address before send. Confirm From = `stephen@strathconavineyard.com`.

## Optional hook bridge

After the hook, if needed:

That's exactly the kind of connection I'm trying to understand better, in the congregation and on the block.

## Sending notes

- Send by **Send_Wave** (start Wave 1); monitor replies and bounces.
- Hook stays **one sentence**; proofread each row before import.
- No CRA or LGBTQ stance data in the email.
- Do **not** use the Experience Cloud Welcome HTML shell for this invite.