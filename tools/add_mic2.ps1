param(
  [Parameter(Mandatory=$true)][string]$ImagePath,
  [Parameter(Mandatory=$true)][string]$Name
)

$ErrorActionPreference='Continue'
$env:BSK_AUTO_START='0'
$S='main'
function SE($js){
  $s=bsk sync --scope $S --json 2>&1|ConvertFrom-Json
  if(-not $s.observation_id){return $null}
  $o=bsk evaluate --scope $S --observation $s.observation_id --json -- $js 2>&1|ConvertFrom-Json
  return $o
}
function Figs{
  $o=SE '(function(){var n=0;document.querySelectorAll("figure img").forEach(function(){n++;});return n;})()'
  if($o -and $null -ne $o.value){return [int]$o.value}
  return -1
}

$before=Figs
$mime=if($ImagePath -match '\.png$'){'image/png'}else{'image/jpeg'}
$fname=[System.IO.Path]::GetFileName($ImagePath)
$b64=[Convert]::ToBase64String([System.IO.File]::ReadAllBytes($ImagePath))

$null=SE "(function(){window.__imgB64='';window.__imgMime='$mime';window.__imgName='$fname';return 1;})()"
$sz=20000
for($i=0;$i -lt $b64.Length;$i+=$sz){
  $part=$b64.Substring($i,[Math]::Min($sz,$b64.Length-$i))
  $o=SE "(function(){window.__imgB64+='$part';return window.__imgB64.length;})()"
  if(-not $o -or -not $o.ok){"$Name stage FAIL";exit 1}
}

$null=SE '(function(){var ed=document.querySelector("[contenteditable=true]");ed.focus();var s=getSelection();var r=document.createRange();r.selectNodeContents(ed);r.collapse(false);s.removeAllRanges();s.addRange(r);return 1;})()'
Start-Sleep -Milliseconds 600

# open block menu, retry until 画像 appears
$imgRef=$null
for($t=0;$t -lt 8;$t++){
  $s=bsk sync --scope $S --json 2>&1|ConvertFrom-Json
  $m=[regex]::Match(($s.vom -split "`n"|Select-String 'button "メニューを開く"'|Select-Object -First 1).ToString(),'@(e\d+)').Groups[1].Value
  if($m){$null=bsk step --action click --params ('{"ref":"@'+$m+'"}') --scope $S --observation $s.observation_id 2>&1}
  Start-Sleep -Seconds 2
  $s2=bsk sync --scope $S --json 2>&1|ConvertFrom-Json
  $imgRef=[regex]::Match(($s2.vom -split "`n"|Select-String 'button "画像" \[unselected\]'|Select-Object -First 1).ToString(),'@(e\d+)').Groups[1].Value
  if($imgRef){break}
}
if(-not $imgRef){"$Name no-image-button";exit 1}
$null=bsk step --action click --params ('{"ref":"@'+$imgRef+'"}') --scope $S --observation $s2.observation_id 2>&1
Start-Sleep -Seconds 2

$setjs='(function(){try{var b64=window.__imgB64;var bin=atob(b64);var arr=new Uint8Array(bin.length);for(var i=0;i<bin.length;i++)arr[i]=bin.charCodeAt(i);var file=new File([new Blob([arr],{type:window.__imgMime})],window.__imgName,{type:window.__imgMime});var dt=new DataTransfer();dt.items.add(file);var inp=document.querySelector("input[type=file]");if(!inp)return "no-input";var set=Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype,"files").set;set.call(inp,dt.files);inp.dispatchEvent(new Event("change",{bubbles:true}));return "set:"+file.size;}catch(e){return "ERR:"+e.message;}})()'
$o=SE $setjs
"$Name set=$($o.value)"
if("$($o.value)" -notlike 'set:*'){exit 1}
Start-Sleep -Seconds 12

$s3=bsk sync --scope $S --json 2>&1|ConvertFrom-Json
$sv=[regex]::Match(($s3.vom -split "`n"|Select-String 'button "保存"'|Select-Object -First 1).ToString(),'@(e\d+)').Groups[1].Value
if($sv){$null=bsk step --action click --params ('{"ref":"@'+$sv+'"}') --scope $S --observation $s3.observation_id 2>&1;Start-Sleep -Seconds 8}
$after=Figs
"$Name figures=$after (before=$before)"
