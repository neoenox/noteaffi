param(
  [Parameter(Mandatory=$true)][string]$Kind,
  [string]$Text = "",
  [string]$Scope = "main",
  [string]$Session = "rqql"
)

$ErrorActionPreference = 'Stop'
$env:BSK_AUTO_START = '0'

function Get-Coop {
  for ($i = 0; $i -lt 15; $i++) {
    $raw = bsk cooperate sync --scope $Scope --json 2>&1
    try { $o = $raw | ConvertFrom-Json } catch { Start-Sleep -Milliseconds 800; continue }
    if ($o.observation_id) { return $o }
    Start-Sleep -Milliseconds 800
  }
  throw 'cooperate sync failed'
}

function Eval-Js([string]$js) {
  $c = Get-Coop
  return (bsk evaluate --scope $Scope --context $c.context_id --observation $c.observation_id --session $Session $js 2>&1 | Select-Object -First 1)
}

# caret to end of document
$endJs = '(function(){var ed=document.querySelector("[contenteditable=true]");if(!ed)return "no-ed";ed.focus();var sel=getSelection();var rr=document.createRange();rr.selectNodeContents(ed);rr.collapse(false);sel.removeAllRanges();sel.addRange(rr);return "end";})()'
Eval-Js $endJs | Out-Null
Start-Sleep -Milliseconds 250

if ($Text -ne '') {
  $b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($Text))
  $pasteJs = "(function(){var t=decodeURIComponent(escape(atob('$b64')));var ed=document.querySelector('[contenteditable=true]');var dt=new DataTransfer();dt.setData('text/plain',t);ed.dispatchEvent(new ClipboardEvent('paste',{clipboardData:dt,bubbles:true,cancelable:true}));return 'pasted';})()"
  Eval-Js $pasteJs | Out-Null
  Start-Sleep -Milliseconds 500
}

$selectLast = '(function(){var ed=document.querySelector("[contenteditable=true]");var b=ed.querySelectorAll("p.paragraph, h2, h3");var l=b[b.length-1];if(!l)return "none";var sel=getSelection();var rr=document.createRange();rr.selectNodeContents(l);sel.removeAllRanges();sel.addRange(rr);return "sel:"+l.textContent.slice(0,15);})()'

switch ($Kind) {
  'h2' {
    Eval-Js $selectLast | Out-Null
    Start-Sleep -Milliseconds 350
    Eval-Js '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim().indexOf("見出し")===0){bs[i].click();return "open";}}return "none";})()' | Out-Null
    Start-Sleep -Milliseconds 450
    Eval-Js '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="大見出し"){bs[i].click();return "h2";}}return "none";})()' | Out-Null
    Start-Sleep -Milliseconds 450
  }
  'h3' {
    Eval-Js $selectLast | Out-Null
    Start-Sleep -Milliseconds 350
    Eval-Js '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim().indexOf("見出し")===0){bs[i].click();return "open";}}return "none";})()' | Out-Null
    Start-Sleep -Milliseconds 450
    Eval-Js '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="小見出し"){bs[i].click();return "h3";}}return "none";})()' | Out-Null
    Start-Sleep -Milliseconds 450
  }
  'divider' {
    Eval-Js '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="メニューを開く"){bs[i].click();return "open";}}return "none";})()' | Out-Null
    Start-Sleep -Milliseconds 600
    Eval-Js '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="区切り線"){bs[i].click();return "div";}}return "none";})()' | Out-Null
    Start-Sleep -Milliseconds 600
  }
}

Write-Output "$Kind ok"
