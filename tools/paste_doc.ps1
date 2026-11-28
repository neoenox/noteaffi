param(
  [Parameter(Mandatory=$true)][string]$HtmlPath,
  [string]$Scope = "main",
  [string]$Session = "rqql"
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'

$html = [System.IO.File]::ReadAllText($HtmlPath, [System.Text.Encoding]::UTF8)
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($html))
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'paste_doc.js') -Encoding utf8 -Value "(function(){var h=decodeURIComponent(escape(atob('$b64')));var ed=document.querySelector('[contenteditable=true]');if(!ed)return 'no-ed';ed.focus();var sel=getSelection();var rr=document.createRange();rr.selectNodeContents(ed);sel.removeAllRanges();sel.addRange(rr);document.execCommand('delete');ed.focus();sel=getSelection();rr=document.createRange();rr.selectNodeContents(ed);rr.collapse(false);sel.removeAllRanges();sel.addRange(rr);var dt=new DataTransfer();dt.setData('text/html',h);dt.setData('text/plain','article');ed.dispatchEvent(new ClipboardEvent('paste',{clipboardData:dt,bubbles:true,cancelable:true}));return 'pasted:'+h.length;})()"

$js = ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'paste_doc.js'), [System.Text.Encoding]::UTF8)).Trim()
$c = bsk cooperate sync --scope $Scope --json 2>&1 | ConvertFrom-Json
if (-not $c.observation_id) { Start-Sleep -Seconds 2; $c = bsk cooperate sync --scope $Scope --json 2>&1 | ConvertFrom-Json }
$r = (bsk evaluate --scope $Scope --context $c.context_id --observation $c.observation_id --session $Session -- $js 2>&1 | Select-Object -First 1)
Write-Output "paste: $r"
Start-Sleep -Seconds 3

$chk = '(function(){var ed=document.querySelector("[contenteditable=true]");return JSON.stringify({h2:ed.querySelectorAll("h2").length,h3:ed.querySelectorAll("h3").length,p:ed.querySelectorAll("p").length,li:ed.querySelectorAll("li").length,strong:ed.querySelectorAll("strong").length,a:ed.querySelectorAll("a").length,len:ed.innerText.length});})()'
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'check_doc.js') -Encoding utf8 -Value $chk
$c2 = bsk cooperate sync --scope $Scope --json 2>&1 | ConvertFrom-Json
$js2 = ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'check_doc.js'), [System.Text.Encoding]::UTF8)).Trim()
$res = (bsk evaluate --scope $Scope --context $c2.context_id --observation $c2.observation_id --session $Session -- $js2 2>&1 | Select-Object -First 1)
Write-Output "check: $res"
