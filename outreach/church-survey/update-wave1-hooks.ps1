$hooks = [ordered]@{
'lane@thecathedral.ca' = "I've been looking for kindred spirits in the local church community, and Maundy Café's weekday lunches, a friendly table for downtown neighbours, are one of the clearest pictures I know of a church sharing ordinary care."
'revcarlawilks@gmail.com' = "As I've looked for kindred spirits in the local church community, Mount Seymour stood out: quietly funding counselling for North Shore neighbours, with a thrift shop and outreach team facing outward."
'revnikkeyaberryhill@gmail.com' = "I've been looking for kindred spirits in the local church community, and First Lutheran on Wales Street keeps making room for neighbours, from the Love Fund to sharing the building with other congregations and the music school."
'kim@capchurch.ca' = "Looking for kindred spirits in the local church community, I was glad to find Cap's rhythm of All Church and home-based Small Church, gathering around meals and ordinary life across the North Shore."
'andrea@capchurch.ca' = "I've been looking for kindred spirits in the local church community, and Small Church at Cap, gathering in North Shore homes for meals and conversation, is the kind of weekday community I hope to understand better."
'clare@thecathedral.ca' = "In looking for kindred spirits in the local church community, I thought of your ministry of welcome in the nave, meeting the visitors and regulars who wander in on a weekday."
'kevin@thecathedral.ca' = "I've been looking for kindred spirits in the local church community, and your diaconal ministry bridging Sunday at the Cathedral with weekday life, from the Men's Breakfast to serving monthly at St. Mary's in Sapperton, caught my eye."
'rev.jay.olson@gmail.com' = "I've been looking for kindred spirits in the local church community, and Pacific Spirit's life in Dunbar, from conversations after worship to partnerships beyond the congregation, made me curious how a west-side church and its neighbourhood connect."
'r.walker@standrewswesley.com' = "I'm reaching out to a few church leaders for their perspective, and your move into the Lead Minister role at St. Andrew's-Wesley, after years in young-adult and outreach ministry, made me hope you'd have a view on how a downtown congregation stays close to its neighbours."
'firstthirdministry@pacificspirituc.com' = "I've been hoping to learn from church leaders who think carefully about connection, and your first-third ministry with children, youth, young adults, and families at Pacific Spirit, along with the better questions you like to ask, made me want to hear from you."
'vicky@lynnvalleychurch.com' = "I'm asking a handful of church leaders for their view, and your work with children, youth, families, and spiritual practices at Lynn Valley United sits right where congregation and neighbourhood meet."
'rev.chambers@standrewswesley.com' = "I've been hoping to hear from church leaders who think about formation, and your conviction that care of the soul and care of the world belong together is part of why I'm writing. I'd value how you see adult faith formation connecting people beyond Sunday."
'j.cunnings@standrewswesley.com' = "I'm reaching out to a few church leaders, and Parent and Tot and Camp Spirit stood out, along with your view of children and families as part of the church's present, not only its future."
'areeta@thecathedral.ca' = "I've been hoping to hear from people who care for others in church life, and your pastoral care and formation work at the Cathedral, including spaces to be honest about faith and belonging, made me hope you'd share what you see."
'claude@thecathedral.ca' = "I'm asking a few church leaders for their perspective, and I was struck by how the Thursday scripture gathering and baptism ministry carry community past Sunday morning at the Cathedral."
'karen@lynnvalleychurch.com' = "I'm reaching out to a few church leaders, and after walking Lynn Valley United through its transition as Lead Minister, you may have a clear view of how a congregation and its neighbours share ordinary care."
'janine@capchurch.ca' = "I've been hoping to hear from people close to family life in the church, and CapKids and MomLife, with kids known in the life of the church and moms gathering in homes, sit close to the family and neighbour connections I'm asking about."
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
