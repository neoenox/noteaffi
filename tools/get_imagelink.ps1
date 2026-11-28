param(
  [Parameter(Mandatory=$true)][string]$Name,
  [Parameter(Mandatory=$true)][string]$MeId,
  [Parameter(Mandatory=$true)][string]$ItemId
)
$ErrorActionPreference='Continue'
$env:BSK_AUTO_START='0'
function SE($js){
 $s=bsk sync --scope main --json 2>&1|ConvertFrom-Json
 if(-not $s.observation_id){return $null}
 $o=bsk evaluate --scope main --observation $s.observation_id --json -- $js 2>&1|ConvertFrom-Json
 return $o
}
$ids=bsk session list 2>&1|Select-String -Pattern '^\s*([a-z]{4})\s'|ForEach-Object{$_.Matches[0].Groups[1].Value}
foreach($id in $ids){bsk close --session $id 2>&1|Out-Null}
Start-Sleep -Seconds 2
$url="https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=$MeId&item_id=$ItemId"
$null=bsk open $url --browser 133d3412 --scope main --focus --quiet 2>&1

$rendered=$false
for($i=0;$i -lt 25;$i++){
 Start-Sleep -Seconds 6
 $o=SE '(function(){return document.querySelectorAll("label.btn").length;})()'
 if($o -and $null -ne $o.value -and [int]$o.value -gt 0){$rendered=$true;break}
}
if(-not $rendered){"$Name RENDER FAIL";exit 1}

$getJs='(function(){var ts=document.querySelectorAll("textarea");for(var i=0;i<ts.length;i++){var v=ts[i].value||"";if(v.indexOf("hb.afl.rakuten.co.jp")>=0&&v.indexOf("<table")>=0)return v;}return "";})()'
$out=$null
for($i=0;$i -lt 10;$i++){
 $o=SE $getJs
 if($o -and $o.value -and "$($o.value)".Length -gt 500){$out="$($o.value)";break}
 Start-Sleep -Seconds 3
}
if($out){
  [System.IO.File]::WriteAllText("E:\noteaffi\data\mic_imagelink_$Name.html",$out,[System.Text.UTF8Encoding]::new($false))
  "$Name OK len=$($out.Length)"
}else{"$Name FAIL"}
