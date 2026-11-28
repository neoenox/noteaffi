param([string]$HtmlPath='E:\noteaffi\draft\article_note.html')
$ErrorActionPreference='Continue'
$env:BSK_AUTO_START='0'
function SE($js){
 $s=bsk sync --scope main --json 2>&1|ConvertFrom-Json
 if(-not $s.observation_id){return $null}
 $o=bsk evaluate --scope main --observation $s.observation_id --json -- $js 2>&1|ConvertFrom-Json
 return $o
}
# clear only non-figure children, keep the first figure
$js='(function(){var ed=document.querySelector("[contenteditable=true]");if(!ed)return "no-ed";var nodes=[];for(var i=0;i<ed.children.length;i++)nodes.push(ed.children[i]);var kept=0;for(var j=0;j<nodes.length;j++){var n=nodes[j];if(n.tagName==="FIGURE"&&kept===0){kept++;continue;}n.parentNode.removeChild(n);}return "cleared:"+ed.children.length;})()'
$o=SE $js;"clear=$($o.value)"
Start-Sleep -Milliseconds 800

$html=[System.IO.File]::ReadAllText($HtmlPath,[System.Text.Encoding]::UTF8)
$tokens=[regex]::Split($html,'(?=<(?:p|h2|h3|ul)[ >])')|Where-Object{$_.Trim() -ne ''}
$chunks=New-Object System.Collections.ArrayList
$cur=''
foreach($t in $tokens){if(($cur.Length+$t.Length)-gt 1800 -and $cur.Length -gt 0){[void]$chunks.Add($cur);$cur=$t}else{$cur+=$t}}
if($cur.Length -gt 0){[void]$chunks.Add($cur)}
"chunks=$($chunks.Count)"
foreach($chunk in $chunks){
 $b64=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($chunk))
 $js="(function(){var h=decodeURIComponent(escape(atob('$b64')));var ed=document.querySelector('[contenteditable=true]');if(!ed)return 'no-ed';ed.focus();var sel=getSelection();var nodes=ed.children;var last=nodes[nodes.length-1];var r=document.createRange();if(last&&last.tagName!=='FIGURE'){r.selectNodeContents(last);r.collapse(false);}else{r.selectNodeContents(ed);r.collapse(false);}sel.removeAllRanges();sel.addRange(r);var dt=new DataTransfer();dt.setData('text/html',h);dt.setData('text/plain','x');ed.dispatchEvent(new ClipboardEvent('paste',{clipboardData:dt,bubbles:true,cancelable:true}));return 'ok';})()"
 $done=$false
 for($t=0;$t -lt 5;$t++){$o=SE $js;if($o -and $o.value -eq 'ok'){$done=$true;break};Start-Sleep -Milliseconds 700}
 if(-not $done){"chunk FAIL";break}
 Start-Sleep -Milliseconds 600
}
$chk='(function(){var ed=document.querySelector("[contenteditable=true]");return JSON.stringify({len:ed.innerText.length,h2:ed.querySelectorAll("h2").length,a:ed.querySelectorAll("a").length,fig:ed.querySelectorAll("figure").length});})()'
$o=SE $chk;"result=$($o.value)"