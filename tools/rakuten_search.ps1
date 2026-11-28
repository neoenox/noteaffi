param(
  [Parameter(Mandatory=$true)][string]$SearchUrl,
  [string]$OutHtml = "",
  [string]$OutJson = ""
)

$ErrorActionPreference = 'Stop'
$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36"

$r = Invoke-WebRequest -Uri $SearchUrl -UserAgent $ua -TimeoutSec 30 -UseBasicParsing
$h = $r.Content
if ($OutHtml) { [System.IO.File]::WriteAllText($OutHtml, $h, [System.Text.UTF8Encoding]::new($false)) }

$starts = [regex]::Matches($h, '<div class="[^"]*searchresultitem[^"]*"')
$results = @()
for ($n = 0; $n -lt $starts.Count; $n++) {
  $begin = $starts[$n].Index
  $end = if ($n + 1 -lt $starts.Count) { $starts[$n + 1].Index } else { [Math]::Min($h.Length, $begin + 20000) }
  $block = $h.Substring($begin, $end - $begin)

  $price = $null; $itemId = $null; $shopId = $null
  $m = [regex]::Match($block, 'data-track-itemid="(\d+)/(\d+)"')
  if ($m.Success) { $shopId = $m.Groups[1].Value; $itemId = $m.Groups[2].Value }
  $m2 = [regex]::Match($block, 'data-track-price="(\d+)"')
  if ($m2.Success) { $price = [int]$m2.Groups[1].Value }

  $title = $null
  $ma = [regex]::Match($block, '<img src="[^"]*tshop\.r10s\.jp[^"]*"\s+alt="([^"]*)"')
  if ($ma.Success) { $title = [System.Net.WebUtility]::HtmlDecode($ma.Groups[1].Value) }

  $img = $null
  $mi = [regex]::Match($block, '<img src="(https://tshop\.r10s\.jp/[^"]+)"')
  if ($mi.Success) { $img = [System.Net.WebUtility]::HtmlDecode($mi.Groups[1].Value) }

  $url = $null
  $mu = [regex]::Match($block, 'href="(https://item\.rakuten\.co\.jp/[^"?]+)')
  if ($mu.Success) { $url = [System.Net.WebUtility]::HtmlDecode($mu.Groups[1].Value) }

  $shop = $null
  $ms = [regex]::Match($block, 'class="content merchant[^"]*"[^>]*>.*?<a[^>]*>([^<]+)</a>')
  if (-not $ms.Success) { $ms = [regex]::Match($block, 'class="merchant[^"]*"[^>]*>\s*<a[^>]*>([^<]+)</a>') }
  if ($ms.Success) { $shop = [System.Net.WebUtility]::HtmlDecode($ms.Groups[1].Value.Trim()) }

  $results += [pscustomobject]@{
    n = $n + 1; price = $price; shop = $shop; itemId = $itemId; shopId = $shopId
    title = $title; url = $url; image = $img
  }
}

if ($OutJson) {
  $results | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $OutJson -Encoding utf8
  Write-Output "rows=$($results.Count) -> $OutJson"
} else {
  $results | Select-Object n, price, shop, url, title | Format-Table -AutoSize -Wrap
}
