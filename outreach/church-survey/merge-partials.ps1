# Merge partial-*.csv into metro-vancouver-churches.csv (dedupe by Church + Email domain)
$dir = 'c:\Users\srathjen\FIMBY\outreach\church-survey'
$partials = Get-ChildItem $dir -Filter 'partial-*.csv' | Sort-Object Name
$header = $null
$rows = [System.Collections.Generic.List[string]]::new()
$seen = @{}

foreach ($f in $partials) {
    $lines = Get-Content -LiteralPath $f.FullName -Encoding UTF8
    if ($lines.Count -lt 2) { continue }
    if (-not $header) { $header = $lines[0] }
    foreach ($line in $lines[1..($lines.Count - 1)]) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $church = ($line -split ',')[0].Trim('"').ToLower()
        $key = $church
        if ($seen[$key]) { continue }
        $seen[$key] = $true
        $rows.Add($line)
    }
}

function Test-LowerPriorityOfficeRow {
    param($Row)
    $cn = $Row.'Contact name'
    $role = $Row.Role
    $email = $Row.Email
    if ($cn -match '^(?i)(Church office|Parish office)$') { return $true }
    if ($role -match '(?i)(Church office|Parish office)') { return $true }
    if ([string]::IsNullOrWhiteSpace($cn) -and $email -match '(?i)^(info|office|admin|hello|churchoffice)@') { return $true }
    if ([string]::IsNullOrWhiteSpace($cn) -and [string]::IsNullOrWhiteSpace($role) -and -not [string]::IsNullOrWhiteSpace($email)) { return $true }
    return $false
}

$out = Join-Path $dir 'metro-vancouver-churches.csv'
$temp = Join-Path $dir '_merge-temp.csv'
@($header) + $rows | Set-Content -LiteralPath $temp -Encoding UTF8

$indexed = [System.Collections.Generic.List[object]]::new()
$i = 0
Import-Csv -LiteralPath $temp -Encoding UTF8 | ForEach-Object {
    $indexed.Add([PSCustomObject]@{ Order = $i; Row = $_; Office = (Test-LowerPriorityOfficeRow $_) })
    $i++
}
Remove-Item -LiteralPath $temp -Force

# Office rows last; preserve partial order within each tier. Run enrich-cra-bc.py (or --sort-only) for CRA revenue sort.
$sorted = $indexed | Sort-Object Office, Order | ForEach-Object { $_.Row }
$officeCount = @($indexed | Where-Object Office).Count
$sorted | Export-Csv -LiteralPath $out -NoTypeInformation -Encoding UTF8
Write-Host "Wrote $($rows.Count) rows to $out ($officeCount office contacts at bottom; revenue sort via enrich-cra-bc.py)"