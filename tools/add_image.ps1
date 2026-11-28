param(
  [Parameter(Mandatory=$true)][string]$ImagePath,
  [string]$Scope = "main"
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'
$Work = 'E:\noteaffi\tools\_img'
New-Item -ItemType Directory -Force -Path $Work | Out-Null

function Do-Eval([string]$js) {
  $c = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
  if (-not $c.observation_id) { return $null }
  $tmp = Join-Path $Work 'eval.js'
  [System.IO.File]::WriteAllText($tmp, $js, [System.Text.UTF8Encoding]::new($false))
  $o = bsk evaluate --scope $Scope --observation $c.observation_id --json -- $js 2>&1 | ConvertFrom-Json
  return $o
}

$ext = [System.IO.Path]::GetExtension($ImagePath).ToLower()
$mime = switch ($ext) { '.png' { 'image/png' } '.jpg' { 'image/jpeg' } '.jpeg' { 'image/jpeg' } '.webp' { 'image/webp' } default { 'image/png' } }
$name = [System.IO.Path]::GetFileName($ImagePath)
$b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($ImagePath))
Write-Output "image=$name b64len=$($b64.Length)"

$init = "(function(){window.__imgB64='';window.__imgMime='$mime';window.__imgName='$name';return 'init';})()"
$o = Do-Eval $init
Write-Output "init=$($o.value)"

$size = 20000
for ($i = 0; $i -lt $b64.Length; $i += $size) {
  $part = $b64.Substring($i, [Math]::Min($size, $b64.Length - $i))
  $js = "(function(){window.__imgB64+='$part';return window.__imgB64.length;})()"
  $o = Do-Eval $js
  if ($null -eq $o -or -not $o.ok) { Write-Output "chunk failed at $i"; exit 1 }
  Write-Output "staged=$($o.value)"
}

$setJs = [System.IO.File]::ReadAllText('E:\noteaffi\tools\set_image.js', [System.Text.Encoding]::UTF8)
$o = Do-Eval $setJs
Write-Output "set=$($o.value)"

Start-Sleep -Seconds 12

$chk = '(function(){var imgs=document.querySelectorAll("img");var out=[];for(var i=0;i<imgs.length;i++){var s=imgs[i].getAttribute("src")||"";if(s.indexOf("data:")===0||s.indexOf("note.com")>=0||s.indexOf("st-note")>=0)out.push(s.slice(0,90));}return JSON.stringify({count:out.length,srcs:out.slice(0,5)});})()'
$o = Do-Eval $chk
Write-Output "check=$($o.value)"
