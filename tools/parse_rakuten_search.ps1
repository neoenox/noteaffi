param(
  [Parameter(Mandatory=$true)][string]$HtmlPath,
  [string]$OutPath = ""
)

$ErrorActionPreference = 'Stop'
$h = [System.IO.File]::ReadAllText($HtmlPath, [System.Text.Encoding]::UTF8)

# Each result card starts with the searchresultitem class and carries data-track-itemid / data-shop-id / price.
$starts = [regex]::Matches($h, '<div class="[^"]*searchresultitem[^"]*"')
if ($starts.Count -eq 0) { throw "no searchresultitem cards found" }

$results = @()
for ($n = 0; $n -lt $starts.Count; $n++) {
  $begin = $starts[$n].Index
  $end = if ($n + 1 -lt $starts.Count) { $starts[$n + 1].Index } else { [Math]::Min($h.Length, $begin + 20000) }
  $block = $h.Substring($begin, $end - $begin)

  $itemId = $null; $shopId = $null; $price = $null
  $m = [regex]::Match($block, 'data-track-itemid="(\d+)/(\d+)"')
  if ($m.Success) { $shopId = $m.Groups[1].Value; $itemId = $m.Groups[2].Value }
  $m2 = [regex]::Match($block, 'data-track-price="(\d+)"')
  if ($m2.Success) { $price = [int]$m2.Groups[1].Value }

  # alt text carries the product title
  $alt = $null
  $ma = [regex]::Match($block, '<img src="[^"]*tshop\.r10s\.jp[^"]*"\s+alt="([^"]*)"')
  if ($ma.Success) { $alt = [System.Net.WebUtility]::HtmlDecode($ma.Groups[1].Value) }

  # product image
  $img = $null
  $mi = [regex]::Match($block, '<img src="(https://tshop\.r10s\.jp/[^"]+)"')
  if ($mi.Success) { $img = [System.Net.WebUtility]::HtmlDecode($mi.Groups[1].Value) }

  # real item URL (canonical form, not the ad redirector)
  $url = $null
  $mu = [regex]::Match($block, 'href="(https://item\.rakuten\.co\.jp/[^"]+)"')
  if ($mu.Success) { $url = [System.Net.WebUtility]::HtmlDecode($mu.Groups[1].Value) }

  # shop name
  $shop = $null
  $ms = [regex]::Match($block, 'class="content merchant[^"]*"[^>]*>.*?<a[^>]*>([^<]+)</a>')
  if ($ms.Success) { $shop = [System.Net.WebUtility]::HtmlDecode($ms.Groups[1].Value.Trim()) }
  if (-not $shop) {
    $ms2 = [regex]::Match($block, 'class="merchant[^"]*"[^>]*>\s*<a[^>]*>([^<]+)</a>')
    if ($ms2.Success) { $shop = [System.Net.WebUtility]::HtmlDecode($ms2.Groups[1].Value.Trim()) }
  }

  $results += [pscustomobject]@{
    n       = $n + 1
    itemId  = $itemId
    shopId  = $shopId
    price   = $price
    title   = $alt
    shop    = $shop
    url     = $url
    image   = $img
  }
}

if ($OutPath) {
  $results | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $OutPath -Encoding utf8
  Write-Output "wrote $($results.Count) rows to $OutPath"
} else {
  $results | Format-Table -AutoSize -Wrap n, price, shop, itemId, title
}
