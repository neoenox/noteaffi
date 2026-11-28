param(
  [Parameter(Mandatory=$true)][string]$ItemUrl,
  [Parameter(Mandatory=$true)][string]$OutJson
)

$ErrorActionPreference = 'Stop'
$env:BSK_AUTO_START = '0'
$S = 'main'

# Step 1: open the product page
bsk open $ItemUrl --browser 133d3412 --scope $S --quiet 2>&1 | Out-Null
Start-Sleep -Seconds 5
$s = bsk sync --scope $S --json 2>&1 | ConvertFrom-Json

# Step 2: click the page's own "アフィリエイトリンクを取得" control.
# It navigates to the official builder with the correct me_id/item_id pair.
$clickJs = @'
(function () {
  var all = document.querySelectorAll('div,span,a,button,label');
  var hits = [];
  for (var i = 0; i < all.length; i++) {
    if (all[i].children.length === 0) {
      var t = (all[i].textContent || '').trim();
      if (t === 'アフィリエイトリンクを取得') hits.push(all[i]);
    }
  }
  if (!hits.length) return 'not-found';
  var el = hits[hits.length - 1];
  var target = el.closest('a,button,label') || el;
  target.click();
  return 'clicked';
})()
'@
$r1 = bsk evaluate --scope $S --observation $s.observation_id --session $s.session_id $clickJs 2>&1 | Select-Object -First 1
Write-Output "click1: $r1"
Start-Sleep -Seconds 9

# Step 3: on the builder, choose the text-only link type
$s2 = bsk sync --scope $S --json 2>&1 | ConvertFrom-Json
$typeJs = @'
(function () {
  var labels = document.querySelectorAll('label.btn');
  for (var i = 0; i < labels.length; i++) {
    if (labels[i].textContent.trim() === 'テキストのみ') { labels[i].click(); return 'clicked'; }
  }
  return 'not-found:' + location.pathname;
})()
'@
$r2 = bsk evaluate --scope $S --observation $s2.observation_id --session $s2.session_id $typeJs 2>&1 | Select-Object -First 1
Write-Output "click2: $r2"
Start-Sleep -Seconds 3

# Step 4: read the generated link
$s3 = bsk sync --scope $S --json 2>&1 | ConvertFrom-Json
$getJs = Get-Content (Join-Path $PSScriptRoot 'getlink.js') -Raw
$raw = bsk evaluate --scope $S --observation $s3.observation_id --session $s3.session_id $getJs 2>&1 | Select-Object -First 1
$obj = $raw | ConvertFrom-Json

$obj | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath $OutJson -Encoding utf8
Write-Output "$ItemUrl -> $(if($obj.url){'OK'}else{'FAILED'})"
