$hooks = [ordered]@{
'lane@thecathedral.ca' = "I've been hoping to learn from churches already doing this kind of everyday care, and Maundy Café's weekday lunches, a friendly table with live piano for downtown neighbours, are one of the clearest examples I know."
'revcarlawilks@gmail.com' = "I've been hoping to learn from churches already doing this kind of work, and Mount Seymour stood out: counselling vouchers for North Shore neighbours through the Mental Health Ministry, and a thrift shop that supports frontline agencies."
'revnikkeyaberryhill@gmail.com' = "I've been hoping to learn from churches already doing this kind of work, and First Lutheran keeps making room for neighbours, from the Love Fund to sharing the building with Wesley Methodist and the East Vancouver Community Music School."
'kim@capchurch.ca' = "I've been hoping to learn from churches already doing this kind of work, and I was glad to find Cap's rhythm of All Church/Small Church, and the line on your site that you are the church wherever you are."
'andrea@capchurch.ca' = "Your Small Church gatherings in homes for meals and conversation are the kind of weekday community I've been hoping to understand better, and I'd value what you see from where you sit."
'clare@thecathedral.ca' = "I thought of your ministry of welcome in the nave, meeting the visitors and regulars who wander in on a weekday, and I'd value what you see there."
'kevin@thecathedral.ca' = "I've been hoping to learn from churches already doing this kind of work, and your diaconal ministry at the Cathedral and at St. Mary's, along with the Men's Breakfast, caught my eye."
'rev.jay.olson@gmail.com' = "I've been hoping to learn from churches already doing this kind of work, and Pacific Spirit pairing Sunday coffee and conversation with partnerships like Springhouse and First United made me curious how a church and its neighbourhood connect."
'r.walker@standrewswesley.com' = "I'm reaching out to a few church leaders for their perspective, and St. Andrew's-Wesley's community programs, from the Good News Café for seniors to the Stitching Circle, made me think you'd have a view on how a downtown congregation stays close to its neighbours."
'firstthirdministry@pacificspirituc.com' = "I'm reaching out to a few church leaders for their perspective, and your first-third ministry with children, youth, young adults, and families at Pacific Spirit made me want to hear from you."
'vicky@lynnvalleychurch.com' = "I'm asking a handful of church leaders for their view, and Lynn Valley United's family and community programs, from Eat Play Love to the seniors' lunch and learn, sit right where congregation and neighbourhood meet."
'rev.chambers@standrewswesley.com' = "I'm reaching out to a few church leaders, and your conviction that care of the soul and care of the world belong together is part of why I'm writing. I'd value how you see adult faith formation connecting people beyond Sunday."
'j.cunnings@standrewswesley.com' = "I'm reaching out to a few church leaders, and Parent and Tot, where community guests share local resources, stood out, along with your view of children and families as part of the church's present, not only its future."
'areeta@thecathedral.ca' = "I'm reaching out to a few church leaders for their perspective, and the Cathedral's lay pastoral care team and Sunday forums made me hope you'd share what you see as Vicar."
'claude@thecathedral.ca' = "I'm asking a few church leaders for their perspective, and the Cathedral's scripture reflection evenings and baptism ministry stood out as ways community carries past Sunday morning."
'karen@lynnvalleychurch.com' = "I'm reaching out to a few church leaders, and Lynn Valley's neighbour-focused work, from sharing Thanksgiving with First United to the seniors' Harvest Project, made me hope you'd share how a congregation and its neighbours share ordinary care."
'janine@capchurch.ca' = "I'm reaching out to a few church leaders, and CapKids and MomLife, with kids known in the life of the church and moms gathering in homes, sit close to the family and neighbour connections I'm asking about."
}

$dir = 'c:\Users\srathjen\FIMBY\outreach\church-survey'
$utf8 = New-Object System.Text.UTF8Encoding($false)

foreach ($f in @(@{p="$dir\salesforce-lead-import.csv"; h='Personalization_Hook__c'}, @{p="$dir\metro-vancouver-churches.csv"; h='Personalization hook'})) {
    $rows = Import-Csv $f.p -Encoding UTF8
    $n = 0
    foreach ($r in $rows) {
        if ($hooks.Contains($r.Email)) { $r.($f.h) = $hooks[$r.Email]; $n++ }
    }
    $csv = ($rows | ConvertTo-Csv -NoTypeInformation) -join "`r`n"
    [IO.File]::WriteAllText($f.p, $csv + "`r`n", $utf8)
    "$($f.p): updated $n"
}

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("Map<String,String> hooks = new Map<String,String>();")
foreach ($k in $hooks.Keys) {
    $v = $hooks[$k].Replace("\", "\\").Replace("'", "\'")
    [void]$sb.AppendLine("hooks.put('$k', '$v');")
}
[void]$sb.AppendLine(@"
List<Lead> leads = [SELECT Id, Email FROM Lead WHERE FIMBY_Lead_Type__c = 'Church_Outreach' AND Church_Send_Wave__c = 1 AND Email IN :hooks.keySet()];
for (Lead l : leads) { l.Personalization_Hook__c = hooks.get(l.Email.toLowerCase()); }
update leads;
System.debug('Updated ' + leads.size());
"@)
[IO.File]::WriteAllText("$dir\apex-update-wave1-hooks.apex", $sb.ToString(), $utf8)
