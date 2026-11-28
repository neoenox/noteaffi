param(
  [Parameter(Mandatory=$true)][string]$MeId,
  [Parameter(Mandatory=$true)][string]$ItemId,
  [Parameter(Mandatory=$true)][string]$Name,
  [Parameter(Mandatory=$true)][string]$OutJson
)

$ErrorActionPreference = 'Stop'
$env:BSK_AUTO_START = '0'
$S = 'main'
$getJs = Get-Content (Join-Path $PSScriptRoot 'getlink.js') -Raw

function Wait-Rendered([int]$maxTries = 25) {
  for ($i = 0; $i -lt $maxTries; $i++) {
    Start-Sleep -Seconds 4
    $raw = bsk sync --scope $S --json 2>&1
    try { $o = $raw | ConvertFrom-Json } catch { continue }
    if (-not $o.observation_id) { continue }
    $probe = '(function(){return document.querySelectorAll("label.btn").length+"|"+location.pathname;})()'
    $r = bsk evaluate --scope $S --observation $o.observation_id --session $o.session_id $probe 2>&1 | Select-Object -First 1
    if ($r -match '^[1-9]') { return $true }
  }
  return $false
}

$url = "https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=$MeId&item_id=$ItemId"
bsk open $url --browser 133d3412 --scope $S --focus --quiet 2>&1 | Out-Null

if (-not (Wait-Rendered)) {
  Write-Output "$Name : RENDER FAILED"
  exit 1
}

# select text-only
$s = bsk sync --scope $S --json 2>&1 | ConvertFrom-Json
$clickJs = '(function(){var ls=document.querySelectorAll("label.btn");for(var i=0;i<ls.length;i++){if(ls[i].textContent.trim()==="テキストのみ"){ls[i].click();return "clicked";}}return "none";})()'
bsk evaluate --scope $S --observation $s.observation_id --session $s.session_id $clickJs 2>&1 | Out-Null
Start-Sleep -Seconds 4

# read link
$obj = $null
for ($i = 0; $i -lt 10; $i++) {
  $s2 = bsk sync --scope $S --json 2>&1 | ConvertFrom-Json
  if (-not $s2.observation_id) { Start-Sleep -Seconds 3; continue }
  $raw = bsk evaluate --scope $S --observation $s2.observation_id --session $s2.session_id $getJs 2>&1 | Select-Object -First 1
  try { $cand = $raw | ConvertFrom-Json } catch { Start-Sleep -Seconds 3; continue }
  if ($cand.url) { $obj = $cand; break }
  Start-Sleep -Seconds 3
}

if ($obj) {
  $obj | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath $OutJson -Encoding utf8
  Write-Output "$Name : OK"
} else {
  Write-Output "$Name : LINK FAILED"
  exit 1
}
