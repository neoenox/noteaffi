param(
  [Parameter(Mandatory=$true)][string]$MdPath
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'
$SC = 'main'
$SE = 'rqql'

$md = [System.IO.File]::ReadAllText($MdPath, [System.Text.Encoding]::UTF8)
$lines = $md -split "`r?`n"

$parts = New-Object System.Collections.ArrayList
$rows  = New-Object System.Collections.ArrayList
$inTable = $false

function Enc([string]$t) { return [System.Net.WebUtility]::HtmlEncode($t) }

function Inline([string]$t) {
  $t = Enc $t
  $t = [regex]::Replace($t, '\*\*(.+?)\*\*', '<strong>$1</strong>')
  $t = [regex]::Replace($t, '\[([^\]]+)\]\((https?://[^\)]+)\)', '<a href="$2" rel="nofollow">$1</a>')
  return $t
}

function Flush-Table {
  if ($script:rows.Count -gt 0) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('<ul>')
    foreach ($row in $script:rows) {
      [void]$sb.Append('<li>' + (($row | ForEach-Object { Inline $_ }) -join ' ｜ ') + '</li>')
    }
    [void]$sb.Append('</ul>')
    [void]$script:parts.Add(@{ k = 'html'; v = $sb.ToString() })
    $script:rows = New-Object System.Collections.ArrayList
  }
}

foreach ($line in $lines) {
  $t = $line.TrimEnd()
  if ($t -match '^\s*$') { continue }

  if ($t -match '^\|') {
    $cells = ($t.Trim('|') -split '\|') | ForEach-Object { $_.Trim() }
    if (($cells -join '') -match '^[-:]+$') { continue }
    [void]$rows.Add($cells)
    $inTable = $true
    continue
  }
  if ($inTable) { Flush-Table; $inTable = $false }

  if ($t -match '^#\s+') { continue }
  if ($t -match '^###\s+(.*)$') { [void]$parts.Add(@{ k = 'h3'; v = $Matches[1].Trim() }); continue }
  if ($t -match '^##\s+(.*)$')  { [void]$parts.Add(@{ k = 'h2'; v = $Matches[1].Trim() }); continue }
  if ($t -match '^---+$')       { [void]$parts.Add(@{ k = 'div'; v = '' }); continue }
  if ($t -match '^[-*]\s+(.*)$'){ [void]$parts.Add(@{ k = 'li'; v = $Matches[1].Trim() }); continue }
  [void]$parts.Add(@{ k = 'p'; v = $t })
}

if ($inTable) { Flush-Table }

# build note-flavoured html; one block per line preserves line breaks when pasted
$blocks = New-Object System.Collections.ArrayList
foreach ($p in $parts) {
  switch ($p.k) {
    'h2'  { [void]$blocks.Add('<h2 class="heading">' + (Inline $p.v) + '</h2>') }
    'h3'  { [void]$blocks.Add('<h3 class="heading3">' + (Inline $p.v) + '</h3>') }
    'p'   { [void]$blocks.Add('<p>' + (Inline $p.v) + '</p>') }
    'li'  { [void]$blocks.Add('<p>' + (Inline $p.v) + '</p>') }
    'div' { [void]$blocks.Add('<p>----DIVIDER----</p>') }
    'html'{ [void]$blocks.Add($p.v) }
  }
}
$html = $blocks -join "`n"

Write-Output "parts=$($parts.Count) html=$($html.Length)"
$html | Set-Content -LiteralPath 'E:\noteaffi\draft\article_note.html' -Encoding utf8
Write-Output 'saved html'
