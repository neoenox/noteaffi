param(
  [Parameter(Mandatory=$true)][string]$Text,
  [string]$Scope = "main"
)

$ErrorActionPreference = 'Stop'
$env:BSK_AUTO_START = '0'

# Paste one paragraph and press Enter, leaving the caret on a fresh empty paragraph.
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($Text))
$js = @"
(function () {
  var text = decodeURIComponent(escape(atob('$b64')));
  var ed = document.querySelector('[contenteditable=true]');
  if (!ed) return 'no-ed';
  ed.focus();
  var sel = getSelection();
  var r = document.createRange();
  r.selectNodeContents(ed);
  r.collapse(false);
  sel.removeAllRanges();
  sel.addRange(r);
  var dt = new DataTransfer();
  dt.setData('text/plain', text);
  ed.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
  return 'pasted';
})()
"@

$s = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
bsk evaluate --scope $Scope --observation $s.observation_id --session $s.session_id $js 2>&1 | Select-Object -First 1
Start-Sleep -Milliseconds 600
$s2 = bsk sync --scope $Scope --json 2>&1 | ConvertFrom-Json
bsk press --scope $Scope --observation $s2.observation_id "Enter" 2>&1 | Select-Object -First 1
Start-Sleep -Milliseconds 400
Write-Output "ok"
