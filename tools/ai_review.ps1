param(
  [Parameter(Mandatory=$true)][string]$ArticlePath,
  [Parameter(Mandatory=$true)][string]$PromptPath,
  [Parameter(Mandatory=$true)][ValidateSet('chatgpt','google')][string]$Target,
  [Parameter(Mandatory=$true)][string]$OutPath,
  [string]$Scope = "main",
  [string]$Session = "rqql",
  [int]$WaitSec = 90
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'

function Get-Coop {
  for ($i = 0; $i -lt 20; $i++) {
    $raw = bsk cooperate sync --scope $Scope --json 2>&1
    try { $o = $raw | ConvertFrom-Json } catch { Start-Sleep -Milliseconds 800; continue }
    if ($o.observation_id) { return $o }
    Start-Sleep -Milliseconds 800
  }
  return $null
}
function Run-Js([string]$jsPath) {
  $c = Get-Coop
  if (-not $c) { return 'sync-fail' }
  $js = ([System.IO.File]::ReadAllText($jsPath, [System.Text.Encoding]::UTF8)).Trim()
  $o = bsk evaluate --scope $Scope --context $c.context_id --observation $c.observation_id --session $Session --json -- $js 2>&1
  try { $r = $o | ConvertFrom-Json } catch { return 'no-json' }
  if ($null -ne $r.value) { return [string]$r.value }
  return ([string]($o | Select-Object -First 1))
}

# compose the full prompt
$article = [System.IO.File]::ReadAllText($ArticlePath, [System.Text.Encoding]::UTF8)
$tpl = [System.IO.File]::ReadAllText($PromptPath, [System.Text.Encoding]::UTF8)
$prompt = $tpl.Replace('{{ARTICLE}}', $article)
$prompt = $prompt -replace "`r`n", "`n"
Write-Output "prompt chars=$($prompt.Length)"

# base64 chunk the prompt into the page, then insert it
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($prompt))
$chunkSize = 60000
$chunks = @()
for ($i = 0; $i -lt $b64.Length; $i += $chunkSize) {
  $chunks += $b64.Substring($i, [Math]::Min($chunkSize, $b64.Length - $i))
}
Write-Output "b64 chunks=$($chunks.Count)"

$initJs = "(function(){window.__dshReviewB64='';return 'init';})()"
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'tmp_rev_init.js') -Encoding utf8 -Value $initJs
Run-Js (Join-Path $PSScriptRoot 'tmp_rev_init.js') | Out-Null

$idx = 0
foreach ($ch in $chunks) {
  $idx++
  $js = "(function(){window.__dshReviewB64+='$ch';return window.__dshReviewB64.length;})()"
  Set-Content -LiteralPath (Join-Path $PSScriptRoot 'tmp_rev_chunk.js') -Encoding utf8 -Value $js
  $r = Run-Js (Join-Path $PSScriptRoot 'tmp_rev_chunk.js')
  Write-Output "chunk $idx/$($chunks.Count) -> $r"
}

# per-target insert strategy
if ($Target -eq 'chatgpt') {
  $insertJs = @'
(function () {
  var text = decodeURIComponent(escape(atob(window.__dshReviewB64 || '')));
  if (!text) return 'no-payload';
  var box = document.querySelector('#prompt-textarea') || document.querySelector('div[contenteditable="true"]') || document.querySelector('textarea');
  if (!box) return 'no-box';
  box.focus();
  if (box.tagName === 'TEXTAREA') {
    var setter = Object.getOwnPropertyDescriptor(window.HTMLTextAreaElement.prototype, 'value').set;
    setter.call(box, text);
    box.dispatchEvent(new Event('input', { bubbles: true }));
  } else {
    var dt = new DataTransfer();
    dt.setData('text/plain', text);
    box.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
  }
  return 'inserted:' + text.length;
})()
'@
  Set-Content -LiteralPath (Join-Path $PSScriptRoot 'tmp_rev_insert.js') -Encoding utf8 -Value $insertJs
  $res = Run-Js (Join-Path $PSScriptRoot 'tmp_rev_insert.js')
  Write-Output "insert: $res"
}

if ($Target -eq 'google') {
  $insertJs = @'
(function () {
  var text = decodeURIComponent(escape(atob(window.__dshReviewB64 || '')));
  if (!text) return 'no-payload';
  var box = document.querySelector('textarea') || document.querySelector('div[contenteditable="true"]');
  if (!box) return 'no-box';
  box.focus();
  if (box.tagName === 'TEXTAREA') {
    var setter = Object.getOwnPropertyDescriptor(window.HTMLTextAreaElement.prototype, 'value').set;
    setter.call(box, text);
    box.dispatchEvent(new Event('input', { bubbles: true }));
  } else {
    var dt = new DataTransfer();
    dt.setData('text/plain', text);
    box.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
  }
  return 'inserted:' + text.length;
})()
'@
  Set-Content -LiteralPath (Join-Path $PSScriptRoot 'tmp_rev_insert.js') -Encoding utf8 -Value $insertJs
  $res = Run-Js (Join-Path $PSScriptRoot 'tmp_rev_insert.js')
  Write-Output "insert: $res"
}

Write-Output "waiting $WaitSec s for the response..."
Start-Sleep -Seconds $WaitSec

# submit + read result
$readJs = @'
(function () {
  var out = {};
  out.url = location.href;
  var main = document.querySelector('main') || document.body;
  out.text = (main.innerText || '').slice(-20000);
  return JSON.stringify(out);
})()
'@
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'tmp_rev_read.js') -Encoding utf8 -Value $readJs
$c = Get-Coop
$js = ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'tmp_rev_read.js'), [System.Text.Encoding]::UTF8)).Trim()
$o = bsk evaluate --scope $Scope --context $c.context_id --observation $c.observation_id --session $Session --json -- $js 2>&1 | ConvertFrom-Json
$payload = $o.value | ConvertFrom-Json
$payload.text | Set-Content -LiteralPath $OutPath -Encoding utf8
Write-Output "saved: $OutPath ($($payload.text.Length) chars)"
