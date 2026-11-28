param(
  [Parameter(Mandatory=$true)][string]$Text,
  [Parameter(Mandatory=$true)][ValidateSet('para','h2','h3','divider','bullet','bold')][string]$Kind,
  [string]$Scope = "main"
)

$ErrorActionPreference = 'Stop'
$env:BSK_AUTO_START = '0'

function Get-Sync([string]$sc) {
  for ($i = 0; $i -lt 15; $i++) {
    $raw = bsk sync --scope $sc --json 2>&1
    try { $o = $raw | ConvertFrom-Json } catch { Start-Sleep -Milliseconds 700; continue }
    if ($o.observation_id) { return $o }
    Start-Sleep -Milliseconds 700
  }
  throw "sync failed"
}

# Move caret to the end of the editor
$endJs = @'
(function () {
  var ed = document.querySelector('[contenteditable=true]');
  if (!ed) return 'no-ed';
  ed.focus();
  var sel = getSelection();
  var r = document.createRange();
  r.selectNodeContents(ed);
  r.collapse(false);
  sel.removeAllRanges();
  sel.addRange(r);
  return 'caret-end';
})()
'@

$s = Get-Sync $Scope
bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id $endJs 2>&1 | Out-Null
Start-Sleep -Milliseconds 300

# Paste the text (empty string => just ensure a paragraph exists)
if ($Text -ne '') {
  $b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($Text))
  $pasteJs = @"
(function () {
  var text = decodeURIComponent(escape(atob('$b64')));
  var ed = document.querySelector('[contenteditable=true]');
  var dt = new DataTransfer();
  dt.setData('text/plain', text);
  ed.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
  return 'pasted';
})()
"@
  $s = Get-Sync $Scope
  bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id $pasteJs 2>&1 | Out-Null
  Start-Sleep -Milliseconds 600
}

# Apply formatting to the block that now holds the caret
switch ($Kind) {
  'h2' {
    $js = @'
(function () {
  var ed = document.querySelector('[contenteditable=true]');
  var blocks = ed.querySelectorAll('p.paragraph, h2, h3');
  var last = blocks[blocks.length - 1];
  if (!last) return 'no-block';
  var sel = getSelection();
  var r = document.createRange();
  r.selectNodeContents(last);
  sel.removeAllRanges();
  sel.addRange(r);
  return 'selected';
})()
'@
    $s = Get-Sync $Scope
    bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id $js 2>&1 | Out-Null
    Start-Sleep -Milliseconds 400
    $s = Get-Sync $Scope
    bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim().indexOf("見出し")===0){bs[i].click();return "open";}}return "none";})()' 2>&1 | Out-Null
    Start-Sleep -Milliseconds 500
    $s = Get-Sync $Scope
    bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="大見出し"){bs[i].click();return "h2";}}return "none";})()' 2>&1 | Out-Null
    Start-Sleep -Milliseconds 500
  }
  'h3' {
    $js = @'
(function () {
  var ed = document.querySelector('[contenteditable=true]');
  var blocks = ed.querySelectorAll('p.paragraph, h2, h3');
  var last = blocks[blocks.length - 1];
  if (!last) return 'no-block';
  var sel = getSelection();
  var r = document.createRange();
  r.selectNodeContents(last);
  sel.removeAllRanges();
  sel.addRange(r);
  return 'selected';
})()
'@
    $s = Get-Sync $Scope
    bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id $js 2>&1 | Out-Null
    Start-Sleep -Milliseconds 400
    $s = Get-Sync $Scope
    bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim().indexOf("見出し")===0){bs[i].click();return "open";}}return "none";})()' 2>&1 | Out-Null
    Start-Sleep -Milliseconds 500
    $s = Get-Sync $Scope
    bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="小見出し"){bs[i].click();return "h3";}}return "none";})()' 2>&1 | Out-Null
    Start-Sleep -Milliseconds 500
  }
  'divider' {
    $s = Get-Sync $Scope
    bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="メニューを開く"){bs[i].click();return "open";}}return "none";})()' 2>&1 | Out-Null
    Start-Sleep -Milliseconds 700
    $s = Get-Sync $Scope
    bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="区切り線"){bs[i].click();return "divider";}}return "none";})()' 2>&1 | Out-Null
    Start-Sleep -Milliseconds 700
  }
}

Write-Output "$Kind done"
