Campaign camp = [
    SELECT Id FROM Campaign WHERE Name = 'Church Connection Survey 2026' LIMIT 1
];

List<Lead> leads = [
    SELECT Id
    FROM Lead
    WHERE FIMBY_Lead_Type__c = 'Church_Outreach'
      AND Email != null
];

Set<Id> already = new Set<Id>();
for (CampaignMember cm : [
    SELECT LeadId FROM CampaignMember WHERE CampaignId = :camp.Id AND LeadId != null
]) {
    already.add(cm.LeadId);
}

List<CampaignMember> toInsert = new List<CampaignMember>();
for (Lead l : leads) {
    if (already.contains(l.Id)) {
        continue;
    }
    toInsert.add(new CampaignMember(
        CampaignId = camp.Id,
        LeadId = l.Id,
        Status = 'Planned'
    ));
}
insert toInsert;
System.debug('CampaignId=' + camp.Id);
System.debug('MembersAdded=' + toInsert.size());
System.debug('LeadCount=' + leads.size());
