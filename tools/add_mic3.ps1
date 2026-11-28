param([Parameter(Mandatory=$true)][string]$ImagePath,[Parameter(Mandatory=$true)][string]$Name)
$ErrorActionPreference='Continue'
$env:BSK_AUTO_START='0'
function SE($js){
 $s=bsk sync --scope main --json 2>&1|ConvertFrom-Json
 if(-not $s.observation_id){return $null}
 $o=bsk evaluate --scope main --observation $s.observation_id --json -- $js 2>&1|ConvertFrom-Json
 return $o
}
function FG{
 $o=SE '(function(){var n=0;document.querySelectorAll("figure img").forEach(function(){n++;});return n;})()'
 if($o -and $null -ne $o.value){return [int]$o.value};return -1
}
$b=[Convert]::ToBase64String([System.IO.File]::ReadAllBytes($ImagePath))
$null=SE "(function(){window.__imgB64='';return 1;})()"
for($i=0;$i -lt $b.Length;$i+=20000){$p=$b.Substring($i,[Math]::Min(20000,$b.Length-$i));$o=SE "(function(){window.__imgB64+='$p';return 1;})()";if(-not $o -or -not $o.ok){"$Name stageFail";exit 1}}
$null=SE '(function(){var ed=document.querySelector("[contenteditable=true]");ed.focus();var s=getSelection();var r=document.createRange();r.selectNodeContents(ed);r.collapse(false);s.removeAllRanges();s.addRange(r);return 1;})()'
Start-Sleep -Milliseconds 600
# try opening block menu until 画像 button appears
$found=$false
for($t=0;$t -lt 6;$t++){
 $null=SE '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="メニューを開く"){bs[i].click();return 1;}}return 0;})()'
 Start-Sleep -Seconds 2
 $o=SE '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="画像")return 1;}return 0;})()'
 if($o -and $o.value -eq 1){$found=$true;break}
}
if(-not $found){"$Name no-menu";exit 1}
$null=SE '(function(){var bs=document.querySelectorAll("button");for(var i=0;i<bs.length;i++){if(bs[i].textContent.trim()==="画像"){bs[i].click();return 1;}}return 0;})()'
Start-Sleep -Seconds 2
$mime=if($ImagePath -match '\.png$'){'image/png'}else{'image/jpeg'}
$fname=[System.IO.Path]::GetFileName($ImagePath)
$set="(function(){try{var b=atob(window.__imgB64);var a=new Uint8Array(b.length);for(var i=0;i<b.length;i++)a[i]=b.charCodeAt(i);var f=new File([new Blob([a],{type:'$mime'})],'$fname',{type:'$mime'});var d=new DataTransfer();d.items.add(f);var inp=document.querySelector('input[type=file]');if(!inp)return 'no-input';Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype,'files').set.call(inp,d.files);inp.dispatchEvent(new Event('change',{bubbles:true}));return 'set:'+f.size;}catch(e){return 'ERR:'+e.message;}})()"
$o=SE $set
"$Name set=$($o.value)"
if("$($o.value)" -notlike 'set:*'){exit 1}
Start-Sleep -Seconds 14
"$Name figures=$(FG)"
