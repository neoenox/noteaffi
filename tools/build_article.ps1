param(
  [Parameter(Mandatory=$true)][string]$MdPath,
  [string]$Scope = "main",
  [string]$Session = "rqql"
)

$ErrorActionPreference = 'Stop'
$env:BSK_AUTO_START = '0'

function Get-Coop {
  for ($i = 0; $i -lt 20; $i++) {
    $raw = bsk cooperate sync --scope $Scope --json 2>&1
    try { $o = $raw | ConvertFrom-Json } catch { Start-Sleep -Milliseconds 800; continue }
    if ($o.observation_id) { return $o }
    Start-Sleep -Milliseconds 800
  }
  throw 'cooperate sync failed'
}

function Eval-Js([string]$js) {
  $c = Get-Coop
  $out = bsk evaluate --scope $Scope --context $c.context_id --observation $c.observation_id --session $Session $js 2>&1 | Select-Object -First 1
  return $out
}

# ---------- markdown -> simple html blocks ----------
$md = [System.IO.File]::ReadAllText($MdPath, [System.Text.Encoding]::UTF8)
$lines = $md -split "`r?`n"

$blocks = New-Object System.Collections.ArrayList
$tableRows = New-Object System.Collections.ArrayList
$inTable = $false

function Fix-Inline([string]$t) {
  $t = [System.Net.WebUtility]::HtmlEncode($t)
  # bold **x**
  $t = [regex]::Replace($t, '\*\*(.+?)\*\*', '<strong>$1</strong>')
  # links [text](url)
  $t = [regex]::Replace($t, '\[([^\]]+)\]\((https?://[^\)]+)\)', '<a href="$2">$1</a>')
  return $t
}

foreach ($line in $lines) {
  $t = $line.TrimEnd()

  if ($t -match '^\s*$') { continue }

  if ($t -match '^\|') {
    $cells = ($t.Trim('|') -split '\|') | ForEach-Object { $_.Trim() }
    if ($cells -join '' -match '^-+$|^:?-+:?$') { continue }
    [void]$tableRows.Add($cells)
    $inTable = $true
    continue
  } elseif ($inTable) {
    [void]$blocks.Add(@{ kind = 'table'; rows = $tableRows.ToArray() })
    $tableRows = New-Object System.Collections.ArrayList
    $inTable = $false
  }

  if ($t -match '^###\s+(.*)$') { [void]$blocks.Add(@{ kind = 'h3'; text = $Matches[1] }); continue }
  if ($t -match '^##\s+(.*)$')  { [void]$blocks.Add(@{ kind = 'h2'; text = $Matches[1] }); continue }
  if ($t -match '^#\s+(.*)$')   { continue }   # title handled separately
  if ($t -match '^---+$')       { [void]$blocks.Add(@{ kind = 'divider' }); continue }
  if ($t -match '^[-*]\s+(.*)$'){ [void]$blocks.Add(@{ kind = 'li'; text = $Matches[1] }); continue }
  [void]$blocks.Add(@{ kind = 'p'; text = $t })
}
if ($inTable) { [void]$blocks.Add(@{ kind = 'table'; rows = $tableRows.ToArray() }) }

Write-Output "blocks=$($blocks.Count)"

# ---------- build html ----------
$sb = New-Object System.Text.StringBuilder
foreach ($b in $blocks) {
  switch ($b.kind) {
    'h2'      { [void]$sb.Append('<p>' + (Fix-Inline $b.text) + '</p>') }
    'h3'      { [void]$sb.Append('<p>' + (Fix-Inline $b.text) + '</p>') }
    'p'       { [void]$sb.Append('<p>' + (Fix-Inline $b.text) + '</p>') }
    'li'      { [void]$sb.Append('<p>' + (Fix-Inline $b.text) + '</p>') }
    'divider' { [void]$sb.Append('<p>----DIVIDER----</p>') }
    'table'   {
      [void]$sb.Append('<table>')
      foreach ($row in $b.rows) {
        [void]$sb.Append('<tr>')
        foreach ($c in $row) { [void]$sb.Append('<td>' + (Fix-Inline $c) + '</td>') }
        [void]$sb.Append('</tr>')
      }
      [void]$sb.Append('</table>')
    }
  }
}
$html = $sb.ToString()
Write-Output "html=$($html.Length)"

# ---------- paste whole document ----------
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($html))
$pasteJs = "(function(){var h=decodeURIComponent(escape(atob('$b64')));var ed=document.querySelector('[contenteditable=true]');if(!ed)return 'no-ed';ed.focus();var sel=getSelection();var rr=document.createRange();rr.selectNodeContents(ed);sel.removeAllRanges();sel.addRange(rr);document.execCommand('delete');ed.focus();sel=getSelection();rr=document.createRange();rr.selectNodeContents(ed);rr.collapse(false);sel.removeAllRanges();sel.addRange(rr);var dt=new DataTransfer();dt.setData('text/html',h);dt.setData('text/plain',h.replace(/<[^>]+>/g,''));ed.dispatchEvent(new ClipboardEvent('paste',{clipboardData:dt,bubbles:true,cancelable:true}));return 'pasted';})()"
$pr = Eval-Js $pasteJs
Write-Output "paste: $pr"
Start-Sleep -Seconds 3

$chk = '(function(){var ed=document.querySelector("[contenteditable=true]");return JSON.stringify({p:ed.querySelectorAll("p").length,table:ed.querySelectorAll("table").length,strong:ed.querySelectorAll("strong").length,a:ed.querySelectorAll("a").length});})()'
$res = Eval-Js $chk
Write-Output "after-paste: $res"
