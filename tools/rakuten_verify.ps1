param(
  [Parameter(Mandatory=$true)][string]$ItemUrl
)

$ErrorActionPreference = 'Stop'
$env:BSK_AUTO_START = '0'

# Fresh navigation in the rs2 scope, then read only the price/stock region.
bsk open $ItemUrl --browser 133d3412 --scope rs2 --quiet 2>&1 | Out-Null
Start-Sleep -Milliseconds 1200

$json = bsk read --scope rs2 --selector "[class*=price], .itemRakutenPrice" `
  --fields-json '[{"key":"t","read":"text"}]' --max-nodes 3 --json 2>&1

try {
  $o = $json | ConvertFrom-Json
  $blob = ($o.items | ForEach-Object { $_.values.t }) -join ' | '
} catch {
  $blob = $json
}

[pscustomobject]@{
  url   = $ItemUrl
  price = $blob
} | ConvertTo-Json -Compress
