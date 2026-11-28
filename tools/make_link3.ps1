param(
  [Parameter(Mandatory=$true)][string]$ItemUrl,
  [Parameter(Mandatory=$true)][string]$OutJson
)

$ErrorActionPreference = 'Stop'
$env:BSK_AUTO_START = '0'
$S = 'main'

# Step 1: go to the affiliate top page and use the header URL->link form.
bsk open "https://affiliate.rakuten.co.jp/" --browser 133d3412 --scope $S --quiet 2>&1 | Out-Null
Start-Sleep -Seconds 6
$s = bsk sync --scope $S --json 2>&1 | ConvertFrom-Json

# Fill the URL box (placeholder "URLを入力してリンクを作成") and submit its sibling button.
$submitJs = @"
(function () {
  var target = '$ItemUrl';
  var boxes = document.querySelectorAll('input[placeholder]');
  for (var i = 0; i < boxes.length; i++) {
    var ph = boxes[i].getAttribute('placeholder') || '';
    if (ph.indexOf('URL') === 0) {
      var input = boxes[i];
      var setter = Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, 'value').set;
      setter.call(input, target);
      input.dispatchEvent(new Event('input', { bubbles: true }));
      input.dispatchEvent(new Event('change', { bubbles: true }));
      var form = input.closest('form');
      if (form) {
        var btn = form.querySelector('button');
        if (btn) { btn.click(); return 'submitted-via-button'; }
        form.submit();
        return 'submitted-via-form';
      }
      return 'no-form';
    }
  }
  return 'no-url-box';
})()
"@
$r1 = bsk evaluate --scope $S --observation $s.observation_id --session $s.session_id $submitJs 2>&1 | Select-Object -First 1
Write-Output "submit: $r1"
Start-Sleep -Seconds 10

# Step 2: choose the text-only link type on the builder page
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
Write-Output "type: $r2"
Start-Sleep -Seconds 3

# Step 3: read the generated link
$s3 = bsk sync --scope $S --json 2>&1 | ConvertFrom-Json
$getJs = Get-Content (Join-Path $PSScriptRoot 'getlink.js') -Raw
$raw = bsk evaluate --scope $S --observation $s3.observation_id --session $s3.session_id $getJs 2>&1 | Select-Object -First 1
$obj = $raw | ConvertFrom-Json

$obj | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath $OutJson -Encoding utf8
Write-Output "$ItemUrl -> $(if($obj.url){'OK'}else{'FAILED:' + $obj.error})"
