# Church connection survey intro email

**Phase 2 locked copy (13 Dec 2025; plain-text send, Dec 2026).** Common body + per-lead hook from `metro-vancouver-churches.csv` column `Personalization hook`.

## Send identity

| Setting | Value |
|---------|--------|
| Format | **Plain text** Salesforce Email Template (no FIMBY HTML shell) |
| From | `stephen@strathconavineyard.com` (org-wide; display **Stephen Rathjen**) |
| Reply-To | Same |

## Subject line options (pick one for the Campaign)

1. **Neighbours, everyday life, and Sunday** *(Recommended — use on Campaign / org template)*
2. A question about your congregation and the block
3. How do your people and their neighbours share everyday life?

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

My name is Stephen Rathjen. I'm a part of the Strathcona Vineyard, a small church in the DTES. I also serve on its board. I've been in this neighbourhood a long time, and I know that community doesn't come easy. Our busy lives make it easy to stay in our own lanes, and for some there can be a real gap connecting with others outside of Sundays.

As we have wrestled with this, and hoped for more, I've been wondering how other congregations and the neighbours around them share everyday life outside Sundays: borrowing, lending, asking, offering, trusting one another. What do they see working? What gets in the way?

{!Lead.Personalization_Hook__c}

Would you be open to sharing your insights? If you have a few quiet minutes, I would be grateful. I put together a few questions, mostly checkboxes, with room for a line in your own words if something matters. No rush; here's the link:

{!Lead.Survey_URL__c}

If you have more to tell, you can ask at the end for a brief call, or for a summary of what other leaders shared.

If you'd rather not hear from me about this, you're welcome to unsubscribe: {!Lead.Survey_Unsubscribe_URL__c} (or reply "unsubscribe").

Thanks for your time, and for whatever you're willing to share. Glad we're in this together, moving the kingdom forward bit by bit.

Stephen Rathjen
DTES Vancouver · Strathcona Vineyard

PS: I've been building a neighbour-connecting tool called FIMBY (https://fimby.com), Family in My Backyard, to meet a need in our community. Your answers would help us discern whether FIMBY could be helpful to others, or stay close to home.

---

Strathcona Vineyard
499 E Pender Street
Vancouver, BC V6A 1V2

---

## CASL footer

Mailing address above satisfies CASL for Wave 1. Confirm From = `stephen@strathconavineyard.com`.

## Sending notes

- Send by **Send_Wave** (start Wave 1); monitor replies and bounces.
- Hook sits just before the ask ("Would you be open to sharing your insights?"). It is a free-form 1-2 sentence paragraph. Use a modest opener: "I've been hoping to learn from churches already doing this kind of work, and ..." for people directly doing neighbourhood/outreach work, and "I'm reaching out to a few church leaders for their perspective, and ..." for adjacent roles. Details must come from the church's own public pages, with nothing personal, no dollar figures, and no stance language.
- No CRA or LGBTQ stance data in the email.
- Do **not** use the Experience Cloud Welcome HTML shell for this invite.