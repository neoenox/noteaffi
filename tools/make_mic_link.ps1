param(
  [Parameter(Mandatory=$true)][string]$Name,
  [Parameter(Mandatory=$true)][string]$MeId,
  [Parameter(Mandatory=$true)][string]$ItemId
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'
$Work = 'E:\noteaffi\tools\_miclink'
New-Item -ItemType Directory -Force -Path $Work | Out-Null

function SE($js) {
  $s = bsk sync --scope main --json 2>&1 | ConvertFrom-Json
  if (-not $s.observation_id) { return $null }
  $o = bsk evaluate --scope main --observation $s.observation_id --json -- $js 2>&1 | ConvertFrom-Json
  return $o
}

# close all sessions, then open one builder
$ids = bsk session list 2>&1 | Select-String -Pattern '^\s*([a-z]{4})\s' | ForEach-Object { $_.Matches[0].Groups[1].Value }
foreach ($id in $ids) { bsk close --session $id 2>&1 | Out-Null }
Start-Sleep -Seconds 2

$url = "https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=$MeId&item_id=$ItemId"
$null = bsk open $url --browser 133d3412 --scope main --focus --quiet 2>&1
Write-Output "$Name : opened"

# wait up to 180s for the product panel (observed 70s under weak network)
$rendered = $false
for ($i = 0; $i -lt 30; $i++) {
  Start-Sleep -Seconds 6
  $o = SE '(function(){return document.querySelectorAll("label.btn").length;})()'
  if ($o -and $null -ne $o.value -and [int]$o.value -gt 0) { $rendered = $true; break }
}
if (-not $rendered) { Write-Output "$Name : RENDER TIMEOUT"; exit 1 }
Write-Output "$Name : rendered after ~$(($i+1)*6)s"

# choose text-only
$o = SE '(function(){var ls=document.querySelectorAll("label.btn");for(var i=0;i<ls.length;i++){if(ls[i].textContent.trim()==="テキストのみ"){ls[i].click();return "clicked";}}return "none";})()'
Write-Output "$Name : type=$($o.value)"
Start-Sleep -Seconds 5

# read generated link
$getJs = [System.IO.File]::ReadAllText('E:\noteaffi\tools\getlink.js', [System.Text.Encoding]::UTF8)
$obj = $null
for ($i = 0; $i -lt 10; $i++) {
  $raw = SE $getJs
  if ($raw -and $raw.value) {
    try { $cand = $raw.value | ConvertFrom-Json } catch { $cand = $null }
    if ($cand -and $cand.url) { $obj = $cand; break }
  }
  Start-Sleep -Seconds 3
}

if ($obj) {
  $obj | ConvertTo-Json -Depth 3 | Set-Content "E:\noteaffi\data\mic_link_$Name.json" -Encoding utf8
  Write-Output "$Name : OK"
} else {
  Write-Output "$Name : LINK FAILED"
  exit 1
}
