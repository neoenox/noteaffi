param(
  [Parameter(Mandatory=$true)][ValidateSet('chatgpt','google')][string]$Target,
  [Parameter(Mandatory=$true)][string]$Session,
  [Parameter(Mandatory=$true)][string]$OutPath,
  [string]$ArticlePath = "E:\noteaffi\draft\published_text.txt",
  [string]$PromptPath  = "E:\noteaffi\review\prompt.md",
  [string]$Scope = "main",
  [int]$GenTimeout = 240
)


[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$OutputEncoding = [Console]::OutputEncoding
$env:BSK_AUTO_START = '0'

$Work = 'E:\noteaffi\tools\_rev'
New-Item -ItemType Directory -Force -Path $Work | Out-Null

function Sync-Scope {
  for ($i = 0; $i -lt 20; $i++) {
    $raw = bsk sync --scope $Scope --session $Session --json 2>&1
    try { $o = $raw | ConvertFrom-Json } catch { Start-Sleep -Milliseconds 800; continue }
    if ($o.observation_id) { return $o }
    Start-Sleep -Milliseconds 800
  }
  return $null
}

function Eval-File([string]$path) {
  $s = Sync-Scope
  if (-not $s) { return $null }
  $js = ([System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)).Trim()
  $o = bsk evaluate --scope $Scope --session $Session --context $s.context_id --observation $s.observation_id --json -- $js 2>&1
  try { return ($o | ConvertFrom-Json) } catch { return $null }
}

# ---- compose prompt ----
$article = [System.IO.File]::ReadAllText($ArticlePath, [System.Text.Encoding]::UTF8)
$tpl = [System.IO.File]::ReadAllText($PromptPath, [System.Text.Encoding]::UTF8)
$prompt = ($tpl.Replace('{{ARTICLE}}', $article)) -replace "`r`n", "`n"
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($prompt))
Write-Output "prompt=$($prompt.Length) chars, b64=$($b64.Length)"

# ---- staging the payload on the page ----
Set-Content -LiteralPath "$Work\init.js" -Encoding utf8 -Value "(function(){window.__revB64='';return 'init';})()"
$initJs = ([System.IO.File]::ReadAllText("$Work\init.js", [System.Text.Encoding]::UTF8)).Trim()
$s0 = Sync-Scope
$null = bsk evaluate --scope $Scope --session $Session --context $s0.context_id --observation $s0.observation_id --json -- $initJs 2>&1

$size = 50000
for ($i = 0; $i -lt $b64.Length; $i += $size) {
  $part = $b64.Substring($i, [Math]::Min($size, $b64.Length - $i))
  $js = "(function(){window.__revB64+='$part';return window.__revB64.length;})()"
  Set-Content -LiteralPath "$Work\chunk.js" -Encoding utf8 -Value $js
  $r = Eval-File "$Work\chunk.js"
  Write-Output "  staged: $($r.value)"
}

# ---- insert into the composer ----
$insertJs = @'
(function () {
  var text = decodeURIComponent(escape(atob(window.__revB64 || '')));
  if (!text) return 'no-payload';
  var box = document.querySelector('#prompt-textarea')
         || document.querySelector('rich-textarea div[contenteditable="true"]')
         || document.querySelector('div[contenteditable="true"]')
         || document.querySelector('textarea');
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
Set-Content -LiteralPath "$Work\insert.js" -Encoding utf8 -Value $insertJs
$ins = Eval-File "$Work\insert.js"
Write-Output "insert: $($ins.value)"
if ("$($ins.value)" -notlike 'inserted*') { Write-Output 'STOP: insert failed'; exit 1 }

Start-Sleep -Seconds 2

# ---- find and click the send button via the snapshot ----
$s = Sync-Scope
$vom = $s.vom
$sendRef = $null
if ($Target -eq 'chatgpt') {
  $m = [regex]::Match($vom, '@(e\d+) button "送信"')
  if (-not $m.Success) { $m = [regex]::Match($vom, '@(e\d+) button "[^"]*[Ss]end[^"]*"') }
  if ($m.Success) { $sendRef = $m.Groups[1].Value }
} else {
  $m = [regex]::Match($vom, '@(e\d+) button "[^"]*(送信|Send|実行)[^"]*"')
  if ($m.Success) { $sendRef = $m.Groups[1].Value }
}
Write-Output "sendRef=$sendRef"

$sent = $false
if ($sendRef) {
  $s2 = Sync-Scope
  $out = bsk step --action click --params ('{"ref":"@' + $sendRef + '"}') --scope $Scope --session $Session --context $s2.context_id --observation $s2.observation_id 2>&1
  if ($out -match '"ok": true') { $sent = $true }
}
if (-not $sent) {
  # fallback: press Enter with the composer focused
  $s3 = Sync-Scope
  $out = bsk press --scope $Scope --session $Session --context $s3.context_id --observation $s3.observation_id "Enter" 2>&1
  if ($out -match 'press ok') { $sent = $true }
}
Write-Output "sent=$sent"
if (-not $sent) { Write-Output 'STOP: could not submit'; exit 1 }

# ---- wait until generation finishes ----
$waited = 0
while ($waited -lt $GenTimeout) {
  Start-Sleep -Seconds 10
  $waited += 10
  $s = Sync-Scope
  $t = ($s.vom -join "`n")
  $busy = ($t -match 'button "停止"') -or ($t -match 'button "Stop"') -or ($t -match 'button "[^"]*生成を停止')
  Write-Output "  t=${waited}s busy=$busy"
  if (-not $busy) { break }
}

# ---- collect the answer ----
if ($Target -eq 'chatgpt') {
  $readJs = @'
(function () {
  var ms = document.querySelectorAll('[data-message-author-role=assistant]');
  if (!ms.length) return '';
  return ms[ms.length - 1].innerText || '';
})()
'@
} else {
  $readJs = @'
(function () {
  var main = document.querySelector('main') || document.body;
  return (main.innerText || '').slice(-16000);
})()
'@
}
Set-Content -LiteralPath "$Work\read.js" -Encoding utf8 -Value $readJs
$ans = Eval-File "$Work\read.js"
$text = "$($ans.value)"

if ($text.Length -lt 200) {
  Write-Output "STOP: answer too short ($($text.Length))"
  exit 1
}
$text | Set-Content -LiteralPath $OutPath -Encoding utf8
Write-Output "saved $OutPath ($($text.Length) chars)"
