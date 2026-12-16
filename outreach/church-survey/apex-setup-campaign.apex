// Create Church Connection Survey 2026 campaign + member statuses used by Apex.
Campaign existing = null;
List<Campaign> found = [
    SELECT Id, Name FROM Campaign WHERE Name = 'Church Connection Survey 2026' LIMIT 1
];
if (!found.isEmpty()) {
    existing = found[0];
} else {
    existing = new Campaign(
        Name = 'Church Connection Survey 2026',
        IsActive = true,
        Status = 'In Progress',
        Type = 'Other',
        Description = 'Metro Vancouver church connection survey outreach (Wave 1–6).'
    );
    insert existing;
}
System.debug('CampaignId=' + existing.Id);

Set<String> needed = new Set<String>{
    'Planned',
    'Sent',
    'Responded',
    'Wants Call',
    'Curious About FIMBY',
    'Unsubscribed'
};

Map<String, CampaignMemberStatus> byLabel = new Map<String, CampaignMemberStatus>();
for (CampaignMemberStatus cms : [
    SELECT Id, Label, HasResponded, IsDefault, SortOrder
    FROM CampaignMemberStatus
    WHERE CampaignId = :existing.Id
]) {
    byLabel.put(cms.Label, cms);
}

Integer nextSort = 1;
for (CampaignMemberStatus cms : byLabel.values()) {
    if (cms.SortOrder != null && cms.SortOrder >= nextSort) {
        nextSort = cms.SortOrder + 1;
    }
}

List<CampaignMemberStatus> toInsert = new List<CampaignMemberStatus>();
for (String label : needed) {
    if (byLabel.containsKey(label)) {
        continue;
    }
    Boolean hasResponded = label == 'Responded'
        || label == 'Wants Call'
        || label == 'Curious About FIMBY';
    Boolean isDefault = label == 'Planned';
    toInsert.add(new CampaignMemberStatus(
        CampaignId = existing.Id,
        Label = label,
        HasResponded = hasResponded,
        IsDefault = isDefault,
        SortOrder = nextSort
    ));
    nextSort++;
}
if (!toInsert.isEmpty()) {
    insert toInsert;
}
System.debug('InsertedStatuses=' + toInsert.size());
