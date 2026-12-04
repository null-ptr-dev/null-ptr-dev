# Generates the animated SVGs used by the profile README (green-on-black terminal theme).
# Self-hosted in this repo, so the profile never depends on a third-party image server.
# Run:  powershell -ExecutionPolicy Bypass -File .\scripts\build-assets.ps1
$ErrorActionPreference = 'Stop'
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Path $out | Out-Null }
$enc = New-Object System.Text.UTF8Encoding($false)
$rng = New-Object System.Random 1337            # fixed seed: rebuilding gives the same picture
$G = '#00ff41'; $G2 = '#00b82e'; $G3 = '#006b1b'; $BG = '#0d1117'
function Esc([string]$s) { $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;') }
function Save([string]$name, [string]$svg) { [IO.File]::WriteAllText((Join-Path $out $name), $svg, $enc); Write-Host "wrote assets\$name" }

# ------------------------------------------------------------------ header: matrix rain + glitch title
$W = 1200; $H = 300
$glyphs = '01<>/{}[]#$%&*+=;:アイウエオカキクケコサシスセソタチツテトナニヌネノ'.ToCharArray()
$cols = New-Object System.Text.StringBuilder
for ($x = 10; $x -lt $W; $x += 22) {
    $n = $rng.Next(8, 16); $dur = [Math]::Round(4 + $rng.NextDouble() * 6, 2); $delay = [Math]::Round(-$rng.NextDouble() * 10, 2)
    $op = [Math]::Round(0.25 + $rng.NextDouble() * 0.55, 2)
    [void]$cols.Append("<g class=`"col`" style=`"animation-duration:${dur}s;animation-delay:${delay}s;opacity:$op`">")
    for ($i = 0; $i -lt $n; $i++) {
        $ch = Esc ([string]$glyphs[$rng.Next($glyphs.Length)])
        $fill = $(if ($i -eq $n - 1) { '#d7ffe0' } elseif ($i -gt $n - 4) { $G } else { $G3 })
        [void]$cols.Append("<text x=`"$x`" y=`"$($i * 20)`" fill=`"$fill`">$ch</text>")
    }
    [void]$cols.Append('</g>')
}
Save 'header.svg' @"
<svg xmlns="http://www.w3.org/2000/svg" width="$W" height="$H" viewBox="0 0 $W $H">
<style>
  .col{animation-name:fall;animation-timing-function:linear;animation-iteration-count:infinite;font:16px 'Courier New',monospace}
  @keyframes fall{from{transform:translateY(-340px)}to{transform:translateY(${H}px)}}
  .title{font:700 64px 'Courier New',monospace;letter-spacing:4px}
  .g1{animation:g1 3.2s infinite steps(1)} .g2{animation:g2 2.7s infinite steps(1)}
  @keyframes g1{0%,86%,100%{transform:translate(0,0);opacity:0}88%{transform:translate(-4px,1px);opacity:.8}92%{transform:translate(3px,-2px);opacity:.8}}
  @keyframes g2{0%,80%,100%{transform:translate(0,0);opacity:0}82%{transform:translate(4px,2px);opacity:.7}85%{transform:translate(-3px,-1px);opacity:.7}}
  .sub{font:20px 'Courier New',monospace;fill:$G}
  .cur{animation:blink 1s infinite steps(1)} @keyframes blink{50%{opacity:0}}
  .scan{animation:scan 6s linear infinite} @keyframes scan{from{transform:translateY(-20px)}to{transform:translateY(${H}px)}}
</style>
<defs>
  <filter id="glow" x="-20%" y="-50%" width="140%" height="200%"><feGaussianBlur stdDeviation="4" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  <linearGradient id="fade" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="$BG" stop-opacity=".2"/><stop offset=".5" stop-color="$BG" stop-opacity=".75"/><stop offset="1" stop-color="$BG" stop-opacity=".2"/></linearGradient>
  <linearGradient id="beam" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="$G" stop-opacity="0"/><stop offset="1" stop-color="$G" stop-opacity=".18"/></linearGradient>
</defs>
<rect width="$W" height="$H" fill="$BG"/>
$($cols.ToString())
<rect width="$W" height="$H" fill="url(#fade)"/>
<rect class="scan" width="$W" height="20" fill="url(#beam)"/>
<g text-anchor="middle">
  <text class="title g1" x="600" y="160" fill="#ff0055">null-ptr-dev</text>
  <text class="title g2" x="600" y="160" fill="#00e5ff">null-ptr-dev</text>
  <text class="title" x="600" y="160" fill="$G" filter="url(#glow)">null-ptr-dev</text>
  <text class="sub" x="600" y="210">&gt; developer · security-minded · builder<tspan class="cur">_</tspan></text>
</g>
<rect x="1" y="1" width="$($W-2)" height="$($H-2)" fill="none" stroke="$G3" stroke-width="2" rx="10"/>
</svg>
"@

# ------------------------------------------------------------------ terminal: lines type out one by one
$lines = @(
    @{ t = '┌──(null-ptr-dev@github)-[~]'; c = $G2; type = $false }
    @{ t = '└─$ whoami'; c = $G; type = $true }
    @{ t = '   developer · security enthusiast · builder'; c = '#c9d1d9'; type = $false }
    @{ t = '└─$ cat focus.txt'; c = $G; type = $true }
    @{ t = '   secure systems · automation · low-level code · tooling'; c = '#c9d1d9'; type = $false }
    @{ t = '└─$ ls ./stack'; c = $G; type = $true }
    @{ t = '   c++  rust  python  javascript  powershell  linux'; c = '#c9d1d9'; type = $false }
    @{ t = '└─$ ./scan --target skills --mode deep'; c = $G; type = $true }
    @{ t = '   [+] curiosity ........ OK   [+] patience ......... OK'; c = $G2; type = $false }
    @{ t = '   [+] consistency ...... OK   [!] sleep ...... DEPRECATED'; c = $G2; type = $false }
    @{ t = '└─$ echo $MOTTO'; c = $G; type = $true }
    @{ t = '   "building, brick by brick."'; c = '#d7ffe0'; type = $false }
)
$TW = 900; $lh = 26; $top = 62; $TH = $top + $lines.Count * $lh + 46
$body = New-Object System.Text.StringBuilder; $clips = New-Object System.Text.StringBuilder
$t = 0.6
for ($i = 0; $i -lt $lines.Count; $i++) {
    $l = $lines[$i]; $y = $top + $i * $lh
    $len = $l.t.Length * 10.8 + 12
    $dur = $(if ($l.type) { [Math]::Round([Math]::Max(0.5, $l.t.Length * 0.05), 2) } else { 0.15 })
    [void]$clips.Append("<clipPath id=`"c$i`"><rect x=`"24`" y=`"$($y-20)`" height=`"$lh`" width=`"0`"><animate attributeName=`"width`" from=`"0`" to=`"$len`" begin=`"${t}s`" dur=`"${dur}s`" fill=`"freeze`"/></rect></clipPath>")
    [void]$body.Append("<text x=`"28`" y=`"$y`" fill=`"$($l.c)`" clip-path=`"url(#c$i)`" xml:space=`"preserve`">$(Esc $l.t)</text>")
    $t += $dur + $(if ($l.type) { 0.25 } else { 0.35 })
}
$cy = $top + $lines.Count * $lh
Save 'terminal.svg' @"
<svg xmlns="http://www.w3.org/2000/svg" width="$TW" height="$TH" viewBox="0 0 $TW $TH">
<style>
  text{font:17px 'Courier New',monospace}
  .cur{opacity:0;animation:on 0s ${t}s forwards,blink 1s ${t}s infinite steps(1)}
  @keyframes on{to{opacity:1}} @keyframes blink{50%{opacity:0}}
</style>
<defs>$($clips.ToString())</defs>
<rect width="$TW" height="$TH" rx="12" fill="$BG" stroke="$G3" stroke-width="2"/>
<rect width="$TW" height="38" rx="12" fill="#161b22"/><rect y="26" width="$TW" height="12" fill="#161b22"/>
<circle cx="24" cy="19" r="7" fill="#ff5f56"/><circle cx="46" cy="19" r="7" fill="#ffbd2e"/><circle cx="68" cy="19" r="7" fill="#27c93f"/>
<text x="$($TW/2)" y="25" fill="#8b949e" text-anchor="middle" style="font-size:14px">null-ptr-dev@github: ~</text>
$($body.ToString())
<text x="28" y="$cy" fill="$G">└─$ <tspan class="cur">█</tspan></text>
</svg>
"@

# ------------------------------------------------------------------ brick wall: built brick by brick, on a loop
$WallW = 900; $rows = 6; $brickW = 70; $brickH = 26; $gap = 4; $wallTop = 24
$cycle = 11
$bricks = New-Object System.Text.StringBuilder
$idx = 0
for ($r = $rows - 1; $r -ge 0; $r--) {          # bottom row first, like a real wall
    $offset = $(if ($r % 2) { -($brickW + $gap) / 2 } else { 0 })
    $y = $wallTop + $r * ($brickH + $gap)
    for ($x = 40 + $offset; $x -lt $WallW - 40; $x += $brickW + $gap) {
        $x0 = [Math]::Max(40, $x); $bwid = [Math]::Min($x + $brickW, $WallW - 40) - $x0
        if ($bwid -lt 12) { continue }
        if ($x0 + $bwid + $gap + 12 -gt $WallW - 40) { $bwid = $WallW - 40 - $x0 }   # last brick in a row: end flush with the wall
        $shade = @($G, $G2, $G3, $G2)[$rng.Next(4)]
        $d = [Math]::Round($idx * 0.085, 3)
        [void]$bricks.Append("<rect class=`"b`" style=`"animation-delay:${d}s`" x=`"$x0`" y=`"$y`" width=`"$bwid`" height=`"$brickH`" rx=`"3`" fill=`"$shade`"/>")
        $idx++
    }
}
$doneAt = [Math]::Round($idx * 0.085 / $cycle * 100, 1)
$capY = $wallTop + $rows * ($brickH + $gap) + 44
Save 'brick-by-brick.svg' @"
<svg xmlns="http://www.w3.org/2000/svg" width="$WallW" height="$($capY + 24)" viewBox="0 0 $WallW $($capY + 24)">
<style>
  .b{opacity:0;animation:drop ${cycle}s infinite cubic-bezier(.3,1.4,.5,1)}
  @keyframes drop{0%{opacity:0;transform:translateY(-60px)}5%{opacity:1;transform:translateY(0)}78%{opacity:1;transform:translateY(0)}86%,100%{opacity:0;transform:translateY(0)}}
  .cap{font:700 24px 'Courier New',monospace;letter-spacing:3px;opacity:0;animation:cap ${cycle}s infinite}
  @keyframes cap{0%,$([Math]::Min(70, $doneAt))%{opacity:0}$([Math]::Min(74, $doneAt + 4))%,80%{opacity:1}88%,100%{opacity:0}}
</style>
<defs><filter id="glow"><feGaussianBlur stdDeviation="3" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter></defs>
<rect width="100%" height="100%" rx="12" fill="$BG"/>
<line x1="30" x2="$($WallW-30)" y1="$($wallTop + $rows * ($brickH + $gap))" y2="$($wallTop + $rows * ($brickH + $gap))" stroke="$G3" stroke-width="2"/>
$($bricks.ToString())
<text class="cap" x="$($WallW/2)" y="$capY" fill="$G" text-anchor="middle" filter="url(#glow)">// BUILDING, BRICK BY BRICK.</text>
</svg>
"@
Write-Host "bricks: $idx, cycle ${cycle}s"
