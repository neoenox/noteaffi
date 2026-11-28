param(
  [Parameter(Mandatory=$true)][string]$HtmlPath,
  [string]$Scope = "main",
  [int]$ChunkChars = 1800
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'
$Work = 'E:\noteaffi\tools\_paste'
New-Item -ItemType Directory -Force -Path $Work | Out-Null

function Do-Eval([string]$js) {
  $s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
  if (-not $s.observation_id) { return $null }
  $o = bsk evaluate --scope $Scope --observation $s.observation_id --json -- $js 2>&1 | ConvertFrom-Json
  return $o
}

$html = [System.IO.File]::ReadAllText($HtmlPath, [System.Text.Encoding]::UTF8)
$tokens = [regex]::Split($html, '(?=<(?:p|h2|h3|ul)[ >])') | Where-Object { $_.Trim() -ne '' }
$chunks = New-Object System.Collections.ArrayList
$cur = ''
foreach ($t in $tokens) {
  if (($cur.Length + $t.Length) -gt $ChunkChars -and $cur.Length -gt 0) {
    [void]$chunks.Add($cur); $cur = $t
  } else { $cur += $t }
}
if ($cur.Length -gt 0) { [void]$chunks.Add($cur) }
Write-Output "chunks=$($chunks.Count)"

$idx = 0
foreach ($chunk in $chunks) {
  $idx++
  $b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($chunk))
  $js = "(function(){var h=decodeURIComponent(escape(atob('$b64')));var ed=document.querySelector('[contenteditable=true]');if(!ed)return 'no-ed';ed.focus();var s=getSelection();var r=document.createRange();r.selectNodeContents(ed);r.collapse(false);s.removeAllRanges();s.addRange(r);var dt=new DataTransfer();dt.setData('text/html',h);dt.setData('text/plain','x');ed.dispatchEvent(new ClipboardEvent('paste',{clipboardData:dt,bubbles:true,cancelable:true}));return 'ok';})()"

  $done = $false
  for ($try = 0; $try -lt 5; $try++) {
    $o = Do-Eval $js
    if ($o -and $o.value -eq 'ok') { $done = $true; break }
    Start-Sleep -Milliseconds 900
  }
  Write-Output "chunk $idx/$($chunks.Count) : $(if($done){'ok'}else{'FAILED'})"
  if (-not $done) { break }
  Start-Sleep -Milliseconds 700
}

$chk = '(function(){var ed=document.querySelector("[contenteditable=true]");return JSON.stringify({h2:ed.querySelectorAll("h2").length,h3:ed.querySelectorAll("h3").length,p:ed.querySelectorAll("p").length,strong:ed.querySelectorAll("strong").length,a:ed.querySelectorAll("a").length,len:ed.innerText.length});})()'
$o = Do-Eval $chk
Write-Output "result=$($o.value)"
