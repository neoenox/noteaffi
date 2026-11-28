param(
  [Parameter(Mandatory=$true)][string]$ImagePath,
  [string]$Scope = "main"
)
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'

function Do-Eval([string]$js) {
  $s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
  if (-not $s.observation_id) { return $null }
  $o = bsk evaluate --scope $Scope --observation $s.observation_id --json -- $js 2>&1 | ConvertFrom-Json
  return $o
}
function Count-Images {
  $js = '(function(){var n=0;document.querySelectorAll("img").forEach(function(i){var s=i.getAttribute("src")||"";if(s.indexOf("assets.st-note.com")>=0||s.indexOf("data:image")===0)n++;});return n;})()'
  $o = Do-Eval $js
  if ($o -and $null -ne $o.value) { return [int]$o.value }
  return -1
}

$before = Count-Images
Write-Output "images before=$before"

$ext = [System.IO.Path]::GetExtension($ImagePath).ToLower()
$mime = switch ($ext) { '.png' { 'image/png' } '.jpg' { 'image/jpeg' } '.jpeg' { 'image/jpeg' } '.webp' { 'image/webp' } default { 'image/png' } }
$name = [System.IO.Path]::GetFileName($ImagePath)
$b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($ImagePath))
Write-Output "image=$name ($($b64.Length) chars)"

# stage base64
$null = Do-Eval "(function(){window.__imgB64='';window.__imgMime='$mime';window.__imgName='$name';return 1;})()"
$size = 20000
for ($i = 0; $i -lt $b64.Length; $i += $size) {
  $part = $b64.Substring($i, [Math]::Min($size, $b64.Length - $i))
  $o = Do-Eval "(function(){window.__imgB64+='$part';return window.__imgB64.length;})()"
  if (-not $o -or -not $o.ok) { Write-Output "stage FAIL at $i"; exit 1 }
}
Write-Output "staged"

# open menu with ref
$s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
$ref = [regex]::Match(($s.vom -split "`n" | Select-String 'button "画像を追加"' | Select-Object -First 1).ToString(), '@(e\d+)').Groups[1].Value
if (-not $ref) { Write-Output "no menu ref"; exit 1 }
$null = bsk step --action click --params ('{"ref":"@'+$ref+'"}') --scope $Scope --observation $s.observation_id 2>&1
Start-Sleep -Milliseconds 900

# click upload trigger with ref
$s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
$ref2 = [regex]::Match(($s.vom -split "`n" | Select-String 'button "画像をアップロード' | Select-Object -First 1).ToString(), '@(e\d+)').Groups[1].Value
if (-not $ref2) { Write-Output "no upload ref"; exit 1 }
$null = bsk step --action click --params ('{"ref":"@'+$ref2+'"}') --scope $Scope --observation $s.observation_id 2>&1
Start-Sleep -Milliseconds 1200

# set file
$setJs = [System.IO.File]::ReadAllText('E:\noteaffi\tools\set_image.js', [System.Text.Encoding]::UTF8)
$o = Do-Eval $setJs
Write-Output "set=$($o.value)"
if ("$($o.value)" -notlike 'set:*') { Write-Output "set FAILED"; exit 1 }

# wait for resize dialog, then click 保存 with ref
Start-Sleep -Seconds 6
$s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
$saveRef = [regex]::Match(($s.vom -split "`n" | Select-String 'button "保存"' | Select-Object -First 1).ToString(), '@(e\d+)').Groups[1].Value
if ($saveRef) {
  $null = bsk step --action click --params ('{"ref":"@'+$saveRef+'"}') --scope $Scope --observation $s.observation_id 2>&1
  Write-Output "resize saved"
} else {
  Write-Output "no resize dialog (maybe uploaded directly)"
}
Start-Sleep -Seconds 15

$after = Count-Images
Write-Output "images after=$after"
if ($after -le $before) { Write-Output "WARNING: image count did not increase" }
