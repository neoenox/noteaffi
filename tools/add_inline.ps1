param(
  [Parameter(Mandatory=$true)][string]$ImagePath,
  [string]$Scope = "main"
)

[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'

function SE($js) {
  $s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
  if (-not $s.observation_id) { return $null }
  $o = bsk evaluate --scope $Scope --observation $s.observation_id --json -- $js 2>&1 | ConvertFrom-Json
  return $o
}
function FigCount {
  $js = '(function(){var n=0;document.querySelectorAll("figure img").forEach(function(i){var s=i.getAttribute("src")||"";if(s.indexOf("assets.st-note.com")>=0)n++;});return n;})()'
  $o = SE $js
  if ($o -and $null -ne $o.value) { return [int]$o.value }
  return -1
}

$before = FigCount
$ext = [System.IO.Path]::GetExtension($ImagePath).ToLower()
$mime = switch ($ext) { '.png' { 'image/png' } '.jpg' { 'image/jpeg' } '.jpeg' { 'image/jpeg' } '.webp' { 'image/webp' } default { 'image/png' } }
$name = [System.IO.Path]::GetFileName($ImagePath)
$b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($ImagePath))
Write-Output "$name : start (figures=$before)"

$null = SE "(function(){window.__imgB64='';window.__imgMime='$mime';window.__imgName='$name';return 1;})()"
$size = 20000
for ($i = 0; $i -lt $b64.Length; $i += $size) {
  $part = $b64.Substring($i, [Math]::Min($size, $b64.Length - $i))
  $o = SE "(function(){window.__imgB64+='$part';return window.__imgB64.length;})()"
  if (-not $o -or -not $o.ok) { Write-Output "  stage FAIL"; exit 1 }
}
Write-Output "  staged"

# caret to end, open block menu, click 画像
$null = SE '(function(){var ed=document.querySelector("[contenteditable=true]");ed.focus();var s=getSelection();var r=document.createRange();r.selectNodeContents(ed);r.collapse(false);s.removeAllRanges();s.addRange(r);return 1;})()'
Start-Sleep -Milliseconds 500
$s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
if ($s.vom -match 'button "メニューを閉じる"') { $mref = [regex]::Match(($s.vom -split "`n" | Select-String 'button "メニューを閉じる"' | Select-Object -First 1).ToString(), '@(e\d+)').Groups[1].Value } else { $mref = [regex]::Match(($s.vom -split "`n" | Select-String 'button "メニューを開く"' | Select-Object -First 1).ToString(), '@(e\d+)').Groups[1].Value }
if (-not $mref) { Write-Output "  no block menu"; exit 1 }
$null = bsk step --action click --params ('{"ref":"@'+$mref+'"}') --scope $Scope --observation $s.observation_id 2>&1
Start-Sleep -Seconds 2

$s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
$iref = [regex]::Match(($s.vom -split "`n" | Select-String 'button "画像" \[unselected\]' | Select-Object -First 1).ToString(), '@(e\d+)').Groups[1].Value
if (-not $iref) { Write-Output "  no image button"; exit 1 }
$null = bsk step --action click --params ('{"ref":"@'+$iref+'"}') --scope $Scope --observation $s.observation_id 2>&1
Start-Sleep -Milliseconds 1200

$inp = SE '(function(){return document.querySelector("input[type=file]")?1:0;})()'
if (-not $inp -or $inp.value -ne 1) { Write-Output "  no file input"; exit 1 }

$setJs = [System.IO.File]::ReadAllText('E:\noteaffi\tools\set_image.js', [System.Text.Encoding]::UTF8)
$o = SE $setJs
Write-Output "  set=$($o.value)"
if ("$($o.value)" -notlike 'set:*') { exit 1 }

# resize dialog may appear; click 保存 if present
Start-Sleep -Seconds 6
$s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
$sv = [regex]::Match(($s.vom -split "`n" | Select-String 'button "保存"' | Select-Object -First 1).ToString(), '@(e\d+)').Groups[1].Value
if ($sv) {
  $null = bsk step --action click --params ('{"ref":"@'+$sv+'"}') --scope $Scope --observation $s.observation_id 2>&1
  Start-Sleep -Seconds 8
}
$after = FigCount
Write-Output "  figures=$after (before=$before)"
if ($after -le $before) { Write-Output "  WARNING no increase" }
