param(
  [Parameter(Mandatory=$true)][string]$HtmlPath,
  [string]$Scope = "main",
  [string]$Session = "rqql",
  [int]$ChunkChars = 1800
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'

$html = [System.IO.File]::ReadAllText($HtmlPath, [System.Text.Encoding]::UTF8)

# split on top-level element boundaries so each chunk is well-formed html
$tokens = [regex]::Split($html, '(?=<(?:p|h2|h3|ul)[ >])') | Where-Object { $_.Trim() -ne '' }

$chunks = New-Object System.Collections.ArrayList
$cur = ''
foreach ($t in $tokens) {
  if (($cur.Length + $t.Length) -gt $ChunkChars -and $cur.Length -gt 0) {
    [void]$chunks.Add($cur)
    $cur = $t
  } else {
    $cur += $t
  }
}
if ($cur.Length -gt 0) { [void]$chunks.Add($cur) }
Write-Output "chunks=$($chunks.Count)"

# clear the document once
$clearJs = "(function(){var ed=document.querySelector('[contenteditable=true]');if(!ed)return 'no-ed';ed.focus();var sel=getSelection();var rr=document.createRange();rr.selectNodeContents(ed);sel.removeAllRanges();sel.addRange(rr);document.execCommand('delete');return 'cleared';})()"
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'clear_doc.js') -Encoding utf8 -Value $clearJs

$c = bsk cooperate sync --scope $Scope --json 2>&1 | ConvertFrom-Json
$js = ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'clear_doc.js'), [System.Text.Encoding]::UTF8)).Trim()
$null = bsk evaluate --scope $Scope --context $c.context_id --observation $c.observation_id --session $Session -- $js 2>&1
Start-Sleep -Milliseconds 800

$i = 0
foreach ($chunk in $chunks) {
  $i++
  $b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($chunk))
  $jsPath = Join-Path $PSScriptRoot 'paste_chunk.js'
  Set-Content -LiteralPath $jsPath -Encoding utf8 -Value "(function(){var h=decodeURIComponent(escape(atob('$b64')));var ed=document.querySelector('[contenteditable=true]');if(!ed)return 'no-ed';ed.focus();var sel=getSelection();var rr=document.createRange();rr.selectNodeContents(ed);rr.collapse(false);sel.removeAllRanges();sel.addRange(rr);var dt=new DataTransfer();dt.setData('text/html',h);dt.setData('text/plain','x');ed.dispatchEvent(new ClipboardEvent('paste',{clipboardData:dt,bubbles:true,cancelable:true}));return 'ok';})()"

  $done = $false
  for ($try = 0; $try -lt 4; $try++) {
    $c = bsk cooperate sync --scope $Scope --json 2>&1 | ConvertFrom-Json
    if (-not $c.observation_id) { Start-Sleep -Milliseconds 900; continue }
    $js = ([System.IO.File]::ReadAllText($jsPath, [System.Text.Encoding]::UTF8)).Trim()
    $r = ([string]((bsk evaluate --scope $Scope --context $c.context_id --observation $c.observation_id --session $Session -- $js 2>&1) | Select-Object -First 1)).Trim()
    if ($r -eq 'ok') { $done = $true; break }
    Start-Sleep -Milliseconds 900
  }
  Write-Output "chunk $i/$($chunks.Count) : $(if($done){'ok'}else{'FAILED'})"
  if (-not $done) { break }
  Start-Sleep -Milliseconds 700
}

# verify
$chk = '(function(){var ed=document.querySelector("[contenteditable=true]");return JSON.stringify({h2:ed?ed.querySelectorAll("h2").length:-1,h3:ed?ed.querySelectorAll("h3").length:-1,p:ed?ed.querySelectorAll("p").length:-1,strong:ed?ed.querySelectorAll("strong").length:-1,a:ed?ed.querySelectorAll("a").length:-1,len:ed?ed.innerText.length:-1});})()'
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'check_doc.js') -Encoding utf8 -Value $chk
$c2 = bsk cooperate sync --scope $Scope --json 2>&1 | ConvertFrom-Json
$js2 = ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'check_doc.js'), [System.Text.Encoding]::UTF8)).Trim()
$res = ([string]((bsk evaluate --scope $Scope --context $c2.context_id --observation $c2.observation_id --session $Session -- $js2 2>&1) | Select-Object -First 1)).Trim()
Write-Output "check: $res"
