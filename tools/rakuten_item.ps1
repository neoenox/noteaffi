param(
  [Parameter(Mandatory=$true)][string]$ItemUrl
)

$ErrorActionPreference = 'Stop'
$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36"

try {
  $r = Invoke-WebRequest -Uri $ItemUrl -UserAgent $ua -TimeoutSec 30 -UseBasicParsing
} catch {
  [pscustomobject]@{ url = $ItemUrl; ok = $false; error = $_.Exception.Message } | ConvertTo-Json
  exit 0
}

$bytes = $r.RawContentStream.ToArray()
$probe = [System.Text.Encoding]::ASCII.GetString($bytes, 0, [Math]::Min(4000, $bytes.Length))
$encName = 'utf-8'
$mEnc = [regex]::Match($probe, 'charset=["'']?([A-Za-z0-9_\-]+)')
if ($mEnc.Success) { $encName = $mEnc.Groups[1].Value.ToLower() }
try { $enc = [System.Text.Encoding]::GetEncoding($encName) } catch { $enc = [System.Text.Encoding]::UTF8 }
$c = $enc.GetString($bytes)

# Strip <style> and <script> blocks first: cart/stock keywords appear inside CSS rules.
$clean = [regex]::Replace($c, '(?is)<style[^>]*>.*?</style>', ' ')
$clean = [regex]::Replace($clean, '(?is)<script[^>]*>.*?</script>', ' ')
# Strip tags to get visible text only
$text = [regex]::Replace($clean, '(?s)<[^>]+>', ' ')
$text = [System.Net.WebUtility]::HtmlDecode($text)
$text = [regex]::Replace($text, '[ \t]+', ' ')

function S([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

function Get-FirstMatch([string]$hay, [string]$pattern, [int]$group = 1) {
  $m = [regex]::Match($hay, $pattern)
  if ($m.Success) { return [System.Net.WebUtility]::HtmlDecode($m.Groups[$group].Value.Trim()) }
  return $null
}

$price = Get-FirstMatch $c 'itemprop="price"[^>]*content="([^"]+)"'
if (-not $price) { $price = Get-FirstMatch $c '"price"\s*:\s*"?([\d]+)"?' }
$title = Get-FirstMatch $c '<title>([^<]+)</title>'

$cartKw = @( (S @(0x30AB,0x30FC,0x30C8,0x306B,0x5165,0x308C,0x308B)), (S @(0x8CB7,0x3044,0x7269,0x304B,0x3054,0x306B,0x5165,0x308C,0x308B)) )
$soldKw = @( (S @(0x58F2,0x308A,0x5207,0x308C,0x307E,0x3057,0x305F)), (S @(0x5728,0x5EAB,0x5207,0x308C)), (S @(0x54C1,0x5207,0x308C)), (S @(0x8CA9,0x58F2,0x3092,0x7D42,0x4E86)) )

$cartVisible = $false
foreach ($k in $cartKw) { if ($text.Contains($k)) { $cartVisible = $true; break } }
$soldVisible = $false
foreach ($k in $soldKw) { if ($text.Contains($k)) { $soldVisible = $true; break } }

# Availability text near the price block
$avail = Get-FirstMatch $c 'class="[^"]*(?:availability|stock|inventory)[^"]*"[^>]*>([^<]{1,40})<'

[pscustomobject]@{
  url         = $ItemUrl
  ok          = $true
  encoding    = $encName
  title       = $title
  price       = $price
  cartVisible = $cartVisible
  soldVisible = $soldVisible
  availability= $avail
} | ConvertTo-Json -Depth 3
