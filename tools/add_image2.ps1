param(
  [Parameter(Mandatory=$true)][string]$ImagePath,
  [string]$Scope = "main"
)

$ErrorActionPreference = 'Continue'
$env:BSK_AUTO_START = '0'

function Eval-Js([string]$js) {
  $s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
  if (-not $s.observation_id) { return $null }
  $o = bsk evaluate --scope $Scope --observation $s.observation_id --json -- $js 2>&1 | ConvertFrom-Json
  return $o
}

$ext = [System.IO.Path]::GetExtension($ImagePath).ToLower()
$mime = switch ($ext) { '.png' { 'image/png' } '.jpg' { 'image/jpeg' } '.jpeg' { 'image/jpeg' } '.webp' { 'image/webp' } default { 'image/png' } }
$name = [System.IO.Path]::GetFileName($ImagePath)
$b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($ImagePath))
Write-Output "image=$name ($($b64.Length) b64 chars)"

# stage base64 in the page
$null = Eval-Js "(function(){window.__imgB64='';window.__imgMime='$mime';window.__imgName='$name';return 'init';})()"
$size = 20000
for ($i = 0; $i -lt $b64.Length; $i += $size) {
  $part = $b64.Substring($i, [Math]::Min($size, $b64.Length - $i))
  $r = Eval-Js "(function(){window.__imgB64+='$part';return window.__imgB64.length;})()"
  if (-not $r -or -not $r.ok) { Write-Output "stage FAILED at $i"; exit 1 }
}

# open image menu -> click upload trigger -> set file -> save resize dialog
$menu = '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="画像を追加"){bs[i].click();return "menu";}}return "no-menu";})()'
$r = Eval-Js $menu; Write-Output "menu=$($r.value)"
Start-Sleep -Milliseconds 800

$trig = '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.indexOf("画像をアップロード")>=0){bs[i].click();return "trigger";}}return "no-trigger";})()'
$r = Eval-Js $trig; Write-Output "trigger=$($r.value)"
Start-Sleep -Milliseconds 1000

$inpc = '(function(){return document.querySelector("input[type=file]")?"input-ok":"no-input";})()'
$r = Eval-Js $inpc; Write-Output "input=$($r.value)"

$setJs = [System.IO.File]::ReadAllText('E:\noteaffi\tools\set_image.js', [System.Text.Encoding]::UTF8)
$r = Eval-Js $setJs; Write-Output "set=$($r.value)"
Start-Sleep -Seconds 6

$save = '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="保存"&&bs[i].closest("[role=dialog]")){bs[i].click();return "saved";}}var all=document.querySelectorAll("button");for(var j=0;j<all.length;j++){if(all[j].textContent.trim()==="保存"){all[j].click();return "saved-any";}}return "no-save";})()'
$r = Eval-Js $save; Write-Output "resize=$($r.value)"
Start-Sleep -Seconds 12

$chk = '(function(){var imgs=document.querySelectorAll("img");var n=0;for(var i=0;i<imgs.length;i++){var s=imgs[i].getAttribute("src")||"";if(s.indexOf("data:image")===0)n++;}return "images:"+n;})()'
$r = Eval-Js $chk; Write-Output "result=$($r.value)"
