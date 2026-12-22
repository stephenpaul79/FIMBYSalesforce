# Church Connection Survey — questions & fields

**Locked 13 Dec 2026** (see plan). Product-agnostic on the form; FIMBY named only in email + opt-ins.

## Framing

- Neighbour journey before Sunday (knowing → everyday share → trust → maybe invitation → belonging).
- Mutual ask *and* offer — no one-way “reach/serve” verbs aimed at neighbours.
- Multi-select where more than one answer can be true.
- Every multi/single question offers **Other** with free text (UI reveals box only when Other is ticked).
- Exclusive options clear sibling selections: *Not sure / We don't really know / Not yet* (and Q1 “Honestly, we're not sure”).

## Questions

### 1. Neighbour familiarity — single choice → `Neighbour_Familiarity__c`

How well do you think most of your people know the neighbours on their street or in their building?

| Value API / label |
|---|
| By name and by story |
| Well enough to wave and chat |
| Barely, mostly in passing |
| It varies a lot |
| Honestly, we're not sure |

Optional note when “It varies a lot”: `Neighbour_Familiarity_Note__c` Text(255).

### 2. How word reaches you — multi → `How_Word_Reaches__c`

When one of your people and a neighbour share something (a meal, a ride, a borrowed tool), how does word of it usually reach you?

- Stories shared in a small group or gathering
- Mentioned in conversation with a pastor or staff
- Shared in a prayer request or praise
- Posted online or in a group chat
- We celebrate it publicly (announcements, testimonies)
- It mostly happens out of sight
- Other → `How_Word_Reaches_Other__c`

### 3. Everyday-life barriers — multi → `Everyday_Life_Barriers__c`

What gets in the way of your people and their neighbours sharing everyday life more often (borrowing, lending, asking, offering)?

- Not knowing neighbours well enough to ask or offer
- Feeling awkward about asking for anything
- Not wanting to seem pushy or like they have an agenda
- Busy lives, with little time at home
- Not knowing what neighbours might need or have to share
- Safety or privacy concerns
- Apartment or condo living makes it harder to meet
- Not sure, we haven't talked about it *(exclusive)* (semicolon avoided — multi-select delimiter)
- Other → `Everyday_Life_Barriers_Other__c`

### 4. How people find their way in — multi → `How_People_Find_Way_In__c`

When people outside your church find their way in, what usually starts it?

- A friend or neighbour invited them
- A neighbour from our church was there for them in a hard season
- Their lives regularly crossed paths with someone from our church
- An event, program, or community meal
- They found us online
- A life change (move, new baby, loss, crisis)
- They walked in on their own
- We don't really know *(exclusive)*
- Other → `How_People_Find_Way_In_Other__c`

### 5. Staying barriers — multi → `Staying_Barriers__c`

Once someone starts coming, what most often makes it hard for them to stay?

- No clear next step after Sunday
- Follow-up depends on who notices, so it's uneven
- Hard to find a group that fits
- They want a low-pressure way to belong first
- Time, childcare, or distance
- Friendships don't form beyond the gathering
- We don't really know *(exclusive)*
- Other → `Staying_Barriers_Other__c`

### 6a. Approaches tried — multi → `Approaches_Tried__c`

Have you tried anything to encourage relationships between your people and their neighbours?

- Block parties or street gatherings
- A neighbourhood-focused campaign or teaching series (e.g. The Art of Neighboring)
- Small groups organized by neighbourhood
- Facebook, WhatsApp, or Nextdoor groups
- Meal trains or sign-up sheets
- A tool or lending library
- Community meals open to neighbours
- Not yet *(exclusive)*
- Other → `Approaches_Tried_Other__c`

### 6b. Outcome — `Approaches_Outcome__c` Long Text (UI ~500 chars)

How did it go? What worked, and what didn't? *(optional)*

### 7. Looking for new ways — single → `Looking_For_New_Ways__c`

Are you looking for new ways to encourage relationships between your people and their neighbours?

- Yes, actively
- Open to ideas
- Not right now
- Other → `Looking_For_New_Ways_Other__c`

### 8. Kingdom hope — `Kingdom_Hope_Notice__c` Long Text (UI ~500 chars)

If your neighbourhood looked a little more like the kingdom of God, what's one thing you'd notice? *(optional)*

### Opt-ins (checkboxes)

| Label | Field |
|-------|--------|
| Open to a quick 15-minute call | `Wants_Call__c` |
| Curious about FIMBY | `Wants_FIMBY_Info__c` |
| Send me what other churches shared | `Wants_Results__c` |

**Call intent:** listen first (Other / 6b); share patterns; FIMBY only if Curious ticked.

## Object

Responses store on `Church_Survey_Response__c` (lookup Lead optional, lookup Campaign, `Submitted_At__c`).

### Follow-up contact (final page)

When any opt-in is ticked, the final page shows the invited Lead's email masked (`r***@church.org`) with a **Change** button; anonymous respondents get name + email fields directly. Saved as `Contact_Name__c` / `Contact_Email__c`.

If the email differs from the invited Lead's, a **new Lead** is created first (`LeadSource = Survey Respondent`, Company copied from the invited Lead or `[Not provided]`, no `FIMBY_Lead_Type__c` so it stays out of outreach waves), reused on matching email, and linked via `Respondent_Lead__c`. `Lead__c` always remains the invited Lead.
