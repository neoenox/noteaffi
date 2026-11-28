param(
  [Parameter(Mandatory=$true)][string]$MdPath,
  [int]$Max = 45
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'
$SC = 'main'
$SE = 'rqql'

$md = [System.IO.File]::ReadAllText($MdPath, [System.Text.Encoding]::UTF8)
$h2 = @(); $h3 = @()
foreach ($line in ($md -split "`r?`n")) {
  if ($line -match '^###\s+(.*)$') { $h3 += ($Matches[1].Trim()) }
  elseif ($line -match '^##\s+(.*)$') { $h2 += ($Matches[1].Trim()) }
}
Write-Output "h2=$($h2.Count) h3=$($h3.Count)"

$h2b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($h2 | ConvertTo-Json -Compress)))
$h3b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($h3 | ConvertTo-Json -Compress)))
$setupPath = Join-Path $PSScriptRoot 'setup_headings.js'
Set-Content -LiteralPath $setupPath -Encoding utf8 -Value "(function(){window.__dshH2=JSON.parse(decodeURIComponent(escape(atob('$h2b64'))));window.__dshH3=JSON.parse(decodeURIComponent(escape(atob('$h3b64'))));return 'setup:'+window.__dshH2.length+'/'+window.__dshH3.length;})()"

$selJs  = ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'sel_heading.js'), [System.Text.Encoding]::UTF8)).Trim()
$openJs = ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'open_menu.js'), [System.Text.Encoding]::UTF8)).Trim()
$pickJs = ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'pick_heading.js'), [System.Text.Encoding]::UTF8)).Trim()
$setupJs = ([System.IO.File]::ReadAllText($setupPath, [System.Text.Encoding]::UTF8)).Trim()

$applied = 0
for ($n = 0; $n -lt $Max; $n++) {

  $c = bsk cooperate sync --scope $SC --json 2>&1 | ConvertFrom-Json
  if (-not $c.observation_id) { Start-Sleep -Milliseconds 900; continue }
  $res = ([string]((bsk evaluate --scope $SC --context $c.context_id --observation $c.observation_id --session $SE -- $selJs 2>&1) | Select-Object -First 1)).Trim()

  if ($res -eq 'done') { Write-Output "finished"; break }
  if (-not $res.StartsWith('sel:')) { Write-Output "stop($n): $res"; break }

  Start-Sleep -Milliseconds 300

  $c = bsk cooperate sync --scope $SC --json 2>&1 | ConvertFrom-Json
  $null = bsk evaluate --scope $SC --context $c.context_id --observation $c.observation_id --session $SE -- $openJs 2>&1
  Start-Sleep -Milliseconds 350

  $c = bsk cooperate sync --scope $SC --json 2>&1 | ConvertFrom-Json
  $p = ([string]((bsk evaluate --scope $SC --context $c.context_id --observation $c.observation_id --session $SE -- $pickJs 2>&1) | Select-Object -First 1)).Trim()

  Write-Output "$res => $p"
  if ($p -like 'picked*') { $applied++ }
  Start-Sleep -Milliseconds 400
}
Write-Output "applied=$applied"
