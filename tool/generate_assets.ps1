Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$img = Join-Path $root 'assets\images'
$ico = Join-Path $root 'assets\icons'
foreach ($d in @($img, $ico, "$ico\prefs", "$ico\auth", "$ico\nav", "$ico\services")) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

function Col([string]$hex) { [Drawing.ColorTranslator]::FromHtml($hex) }
$cGreen = Col '#6B9608'; $cDark = Col '#4F7005'; $cDeep = Col '#245501'
$cLight = Col '#A3C93A'; $cSoft = Col '#E2EDC4'; $cPale = Col '#F1F6E3'
$cWhite = Col '#FFFFFF'; $cGrey = Col '#71717A'; $cBlack = Col '#111111'

function P($c, [double]$w) {
    $p = New-Object Drawing.Pen($c, $w)
    $p.StartCap = 'Round'; $p.EndCap = 'Round'; $p.LineJoin = 'Round'
    return $p
}
function B($c) { return New-Object Drawing.SolidBrush($c) }
function Pts([double[]]$a) {
    $l = New-Object 'System.Collections.Generic.List[Drawing.PointF]'
    for ($i = 0; $i -lt $a.Count; $i += 2) { $l.Add((New-Object Drawing.PointF($a[$i], $a[$i + 1]))) }
    return , $l.ToArray()
}
function RR([double]$x, [double]$y, [double]$w, [double]$h, [double]$r) {
    $p = New-Object Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    if ($r -le 0) { $p.AddRectangle((New-Object Drawing.RectangleF($x, $y, $w, $h))); return $p }
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}
function FillP($g, $path, $c) { $b = B $c; $g.FillPath($b, $path); $b.Dispose() }
function StrokeP($g, $path, $c, $w) { $p = P $c $w; $g.DrawPath($p, $path); $p.Dispose() }
function Paint($g, $path, $filled, $c, $w) { if ($filled) { FillP $g $path $c } else { StrokeP $g $path $c $w } }
function Line($g, $c, $w, $x1, $y1, $x2, $y2) { $p = P $c $w; $g.DrawLine($p, $x1, $y1, $x2, $y2); $p.Dispose() }
function Arc($g, $c, $w, $x, $y, $ww, $hh, $s, $sw) { $p = P $c $w; $g.DrawArc($p, $x, $y, $ww, $hh, $s, $sw); $p.Dispose() }
function Circle($g, $c, $x, $y, $d) { $b = B $c; $g.FillEllipse($b, $x, $y, $d, $d); $b.Dispose() }
function Ring($g, $c, $w, $x, $y, $d) { $p = P $c $w; $g.DrawEllipse($p, $x, $y, $d, $d); $p.Dispose() }
function Poly($g, $pts, $c) { $b = B $c; $g.FillPolygon($b, $pts); $b.Dispose() }
function PolyLine($g, $pts, $c, $w) { $p = P $c $w; $g.DrawLines($p, $pts); $p.Dispose() }

function Make([string]$path, [int]$w, [int]$h, [double]$units, [scriptblock]$draw) {
    $bmp = New-Object Drawing.Bitmap($w, $h, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.PixelOffsetMode = 'HighQuality'
    $g.Clear([Drawing.Color]::Transparent)
    $s = $w / $units
    $g.ScaleTransform($s, $s)
    & $draw $g
    $bmp.Save($path, [Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    Write-Host "  + $path"
}

# ───────────────────────── LOGOS ─────────────────────────
function DrawMark($g, $x, $y, $s, $inverted) {
    $tile = RR $x $y $s $s ($s * 0.28)
    if ($inverted) { FillP $g $tile $cWhite }
    else {
        $rect = New-Object Drawing.RectangleF($x, $y, $s, $s)
        $br = New-Object Drawing.Drawing2D.LinearGradientBrush($rect, (Col '#9BC52B'), (Col '#4F7005'), 45)
        $g.FillPath($br, $tile); $br.Dispose()
    }
    $m = if ($inverted) { $cGreen } else { $cWhite }
    $pts = Pts @(($x + $s * 0.40), ($y + $s * 0.22), ($x + $s * 0.80), ($y + $s * 0.50), ($x + $s * 0.40), ($y + $s * 0.78), ($x + $s * 0.40), ($y + $s * 0.60), ($x + $s * 0.54), ($y + $s * 0.50), ($x + $s * 0.40), ($y + $s * 0.40))
    Poly $g $pts $m
    foreach ($ly in 0.38, 0.50, 0.62) {
        $x2 = if ($ly -eq 0.50) { 0.30 } else { 0.30 }
        $x1 = if ($ly -eq 0.50) { 0.22 } else { 0.16 }
        Line $g $m ($s * 0.065) ($x + $s * $x1) ($y + $s * $ly) ($x + $s * $x2) ($y + $s * $ly)
    }
}
function DrawWordmark($g, $x, $y, $size, $c) {
    $font = New-Object Drawing.Font('Arial Black', $size, ([Drawing.FontStyle]::Italic), [Drawing.GraphicsUnit]::Pixel)
    $b = B $c
    $g.DrawString('rush', $font, $b, $x, $y)
    $b.Dispose(); $font.Dispose()
}
Write-Host 'Logos'
Make "$img\logo_mark.png" 512 512 512 { param($g) DrawMark $g 0 0 512 $false }
Make "$img\logo_mark_white.png" 512 512 512 { param($g) DrawMark $g 0 0 512 $true }
Make "$img\logo.png" 1024 360 1024 { param($g)
    DrawMark $g 40 60 240 $false
    DrawWordmark $g 300 50 210 $cGreen
}
Make "$img\logo_white.png" 1024 360 1024 { param($g)
    DrawMark $g 40 60 240 $true
    DrawWordmark $g 300 50 210 $cWhite
}

# Splash skyline + waves (transparent, 1080x640)
Make "$img\splash_skyline.png" 1080 640 1080 { param($g)
    $rnd = New-Object Random 7
    $layers = @(
        @{ c = '#E6F0CC'; minH = 160; maxH = 340; y = 520 },
        @{ c = '#CFE2A0'; minH = 110; maxH = 260; y = 540 },
        @{ c = '#A9C95A'; minH = 70;  maxH = 190; y = 560 }
    )
    foreach ($l in $layers) {
        $x = -10
        while ($x -lt 1090) {
            $bw = $rnd.Next(50, 110); $bh = $rnd.Next($l.minH, $l.maxH)
            $path = RR $x ($l.y - $bh) $bw ($bh + 120) 6
            FillP $g $path (Col $l.c)
            if ($bw -gt 70) {
                $wc = [Drawing.Color]::FromArgb(110, 255, 255, 255)
                for ($wy = $l.y - $bh + 20; $wy -lt $l.y - 20; $wy += 34) {
                    for ($wx = $x + 12; $wx -lt $x + $bw - 18; $wx += 24) {
                        $r = RR $wx $wy 10 16 2; FillP $g $r $wc
                    }
                }
            }
            $x += $bw + $rnd.Next(4, 16)
        }
    }
    # waves
    $w1 = New-Object Drawing.Drawing2D.GraphicsPath
    $w1.AddBezier(0, 560, 270, 500, 540, 620, 1080, 540)
    $w1.AddLine(1080, 540, 1080, 640); $w1.AddLine(1080, 640, 0, 640); $w1.CloseFigure()
    FillP $g $w1 (Col '#84AB1E')
    $w2 = New-Object Drawing.Drawing2D.GraphicsPath
    $w2.AddBezier(0, 600, 360, 560, 700, 650, 1080, 590)
    $w2.AddLine(1080, 590, 1080, 640); $w2.AddLine(1080, 640, 0, 640); $w2.CloseFigure()
    FillP $g $w2 $cGreen
}

# ───────────────────────── SERVICE / VEHICLE / SPEED ICONS ─────────────────────────
Write-Host 'Service icons'
function DrawBox($g) {
    $body = RR 16 40 68 44 6
    FillP $g $body $cSoft; StrokeP $g $body $cGreen 5
    Line $g $cGreen 5 16 54 84 54
    $tape = RR 43 40 14 14 0; FillP $g $tape $cGreen
}
Make "$ico\services\send_package.png" 256 256 100 { param($g)
    DrawBox $g
    Line $g $cDark 6 58 30 84 10
    PolyLine $g (Pts @(66, 10, 84, 10, 84, 28)) $cDark 6
}
Make "$ico\services\receive_package.png" 256 256 100 { param($g)
    $body = RR 16 52 68 36 6
    FillP $g $body $cSoft; StrokeP $g $body $cGreen 5
    Line $g $cGreen 5 16 64 84 64
    $tape = RR 43 52 14 12 0; FillP $g $tape $cGreen
    Line $g $cDark 6 50 6 50 38
    PolyLine $g (Pts @(38, 27, 50, 39, 62, 27)) $cDark 6
}
Make "$ico\services\personal_shopping.png" 256 256 100 { param($g)
    Arc $g $cDark 6 34 12 32 40 180 180
    $bag = RR 20 34 60 54 8
    FillP $g $bag $cGreen
    Circle $g $cWhite 36 46 7
    Circle $g $cWhite 57 46 7
    Arc $g $cWhite 5 36 54 28 18 20 140
}
Make "$ico\services\request_delivery.png" 256 256 100 { param($g)
    # dashed route
    $p = P $cLight 5; $p.DashStyle = 'Dash'
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddBezier(50, 56, 50, 78, 20, 66, 18, 86)
    $path.AddBezier(18, 86, 22, 92, 60, 92, 74, 80)
    $g.DrawPath($p, $path); $p.Dispose()
    # pin
    $pin = New-Object Drawing.Drawing2D.GraphicsPath
    $pin.AddArc(26, 6, 48, 48, 150, 240)
    $pin.AddLine(66, 46, 50, 66)
    $pin.AddLine(50, 66, 34, 46)
    $pin.CloseFigure()
    FillP $g $pin $cGreen
    Circle $g $cWhite 40 20 20
    # destination box
    $bx = RR 66 66 26 24 4; FillP $g $bx $cDark
    Line $g $cWhite 3 66 74 92 74
}
Make "$ico\services\motorcycle.png" 256 256 100 { param($g)
    Ring $g $cGreen 7 8 52 30
    Ring $g $cGreen 7 62 52 30
    Circle $g $cLight 17 61 12
    Circle $g $cLight 71 61 12
    $body = New-Object Drawing.Drawing2D.GraphicsPath
    $body.AddBezier(34, 67, 34, 54, 40, 46, 52, 46)
    $body.AddLine(52, 46, 64, 46)
    $body.AddBezier(64, 46, 72, 48, 72, 60, 66, 67)
    $body.CloseFigure()
    FillP $g $body $cGreen
    PolyLine $g (Pts @(64, 46, 68, 30, 80, 30)) $cDark 6
    Line $g $cDark 6 68 32 77 67
    $seat = RR 26 40 24 8 4; FillP $g $seat $cDark
    Line $g $cLight 4 23 67 36 67
    Line $g $cLight 4 2 34 14 34
}
Make "$ico\services\car.png" 256 256 100 { param($g)
    $cab = Pts @(22, 50, 32, 28, 68, 28, 80, 50)
    Poly $g $cab $cLight
    Poly $g (Pts @(31, 47, 37, 33, 48, 33, 48, 47)) $cWhite
    Poly $g (Pts @(53, 47, 53, 33, 65, 33, 72, 47)) $cWhite
    $body = RR 8 46 84 28 9; FillP $g $body $cGreen
    Circle $g $cWhite 80 52 8
    Circle $g $cDeep 18 62 26
    Circle $g $cWhite 26 70 10
    Circle $g $cDeep 58 62 26
    Circle $g $cWhite 66 70 10
}
Make "$ico\services\rush_speed.png" 256 256 100 { param($g)
    Poly $g (Pts @(58, 4, 22, 54, 46, 54, 38, 96, 80, 42, 54, 42)) $cGreen
    Line $g $cLight 5 6 34 20 34
    Line $g $cLight 5 2 50 14 50
    Line $g $cLight 5 8 66 22 66
}
Make "$ico\services\standard_speed.png" 256 256 100 { param($g)
    Circle $g $cPale 10 10 80
    Ring $g $cGreen 6 10 10 80
    Line $g $cDark 6 50 28 50 52
    Line $g $cDark 6 50 52 68 62
    Circle $g $cGreen 46 48 8
}

# ───────────────────────── DELIVERY PREFERENCE ICONS ─────────────────────────
Write-Host 'Preference icons'
Make "$ico\prefs\dont_knock.png" 192 192 100 { param($g)
    $door = RR 26 10 48 80 6
    FillP $g $door $cPale; StrokeP $g $door $cGreen 6
    Circle $g $cGreen 60 48 8
    $inner = RR 34 20 32 26 3; StrokeP $g $inner $cSoft 4
    Line $g $cDark 7 10 90 90 10
}
Make "$ico\prefs\ring_bell.png" 192 192 100 { param($g)
    $bell = New-Object Drawing.Drawing2D.GraphicsPath
    $bell.AddArc(30, 18, 40, 44, 180, 180)
    $bell.AddBezier(70, 40, 70, 55, 78, 62, 84, 72)
    $bell.AddLine(84, 72, 16, 72)
    $bell.AddBezier(16, 72, 22, 62, 30, 55, 30, 40)
    $bell.CloseFigure()
    FillP $g $bell $cGreen
    Circle $g $cDark 45 6 10
    Circle $g $cDark 41 76 18
    Arc $g $cLight 4 14 24 14 28 120 120
    Arc $g $cLight 4 86 24 14 28 300 120
}
Make "$ico\prefs\reception.png" 192 192 100 { param($g)
    # reception bell on a desk
    $b = B $cGreen
    $g.FillPie($b, 28, 26, 44, 56, 180, 180); $b.Dispose()
    $base = RR 18 52 64 10 5; FillP $g $base $cGreen
    $knob = RR 44 16 12 10 3; FillP $g $knob $cDark
    Line $g $cLight 4 36 40 36 48
    $desk = RR 8 70 84 20 5; FillP $g $desk $cDark
    Line $g $cLight 3 18 80 82 80
}
Make "$ico\prefs\call_arrival.png" 192 192 100 { param($g)
    $ph = RR 10 8 38 84 8
    FillP $g $ph $cPale; StrokeP $g $ph $cGreen 6
    Line $g $cGreen 4 22 18 36 18
    Circle $g $cGreen 24 76 10
    Arc $g $cGreen 5 44 38 24 24 -50 100
    Arc $g $cLight 5 32 26 48 48 -50 100
    Arc $g $cLight 5 20 14 72 72 -45 90
}

# ───────────────────────── AUTH ICONS ─────────────────────────
Write-Host 'Auth icons'
Make "$ico\auth\google.png" 192 192 100 { param($g)
    $r = 18; $x = 14; $d = 72
    $blue = Col '#4285F4'; $red = Col '#EA4335'; $yel = Col '#FBBC05'; $grn = Col '#34A853'
    $rect = New-Object Drawing.RectangleF($x, $x, $d, $d)
    foreach ($seg in @(@($red, 205, 105), @($yel, 145, 60), @($grn, 45, 100), @($blue, 315, 90))) {
        $p = New-Object Drawing.Pen($seg[0], $r); $p.StartCap = 'Flat'; $p.EndCap = 'Flat'
        $g.DrawArc($p, $x, $x, $d, $d, $seg[1], $seg[2]); $p.Dispose()
    }
    $bb = B $blue; $g.FillRectangle($bb, 49, 41, 40, 17); $bb.Dispose()
}
Make "$ico\auth\apple.png" 192 192 100 { param($g)
    $b = B $cBlack
    $g.FillEllipse($b, 18, 30, 38, 56)
    $g.FillEllipse($b, 44, 30, 38, 56)
    $g.FillEllipse($b, 30, 70, 40, 24)
    $leaf = New-Object Drawing.Drawing2D.GraphicsPath
    $leaf.AddBezier(50, 30, 48, 14, 58, 6, 68, 6)
    $leaf.AddBezier(68, 6, 70, 18, 62, 28, 50, 30)
    $g.FillPath($b, $leaf)
    $b.Dispose()
    # bite
    $g.CompositingMode = 'SourceCopy'
    $tb = B ([Drawing.Color]::Transparent)
    $g.FillEllipse($tb, 72, 38, 22, 26)
    $tb.Dispose()
    $g.CompositingMode = 'SourceOver'
}
Make "$ico\auth\phone.png" 192 192 100 { param($g)
    $g.TranslateTransform(50, 52)
    $g.RotateTransform(-135)
    $g.TranslateTransform(-50, -50)
    $p = P $cGreen 13
    $g.DrawArc($p, 14, 26, 72, 58, 205, 130)
    $p.Dispose()
    $e1 = RR 8 44 24 30 8; FillP $g $e1 $cGreen
    $e2 = RR 68 44 24 30 8; FillP $g $e2 $cGreen
}

# ───────────────────────── NAV ICONS ─────────────────────────
Write-Host 'Nav icons'
function NavHome($g, $filled, $c) {
    $roof = New-Object Drawing.Drawing2D.GraphicsPath
    $roof.AddPolygon((Pts @(50, 14, 88, 46, 80, 46, 80, 84, 20, 84, 20, 46, 12, 46)))
    Paint $g $roof $filled $c 6
    if ($filled) { $d = RR 42 56 16 28 3; FillP $g $d $cWhite } else { $d = RR 42 56 16 28 3; StrokeP $g $d $c 5 }
}
function NavOrders($g, $filled, $c) {
    $r = RR 20 12 60 76 10
    Paint $g $r $filled $c 6
    $lc = if ($filled) { $cWhite } else { $c }
    Line $g $lc 5 34 36 66 36
    Line $g $lc 5 34 52 66 52
    Line $g $lc 5 34 68 52 68
}
function NavSupport($g, $filled, $c) {
    $bub = New-Object Drawing.Drawing2D.GraphicsPath
    $bub.AddPath((RR 12 14 76 56 16), $false)
    Paint $g $bub $filled $c 6
    $tail = New-Object Drawing.Drawing2D.GraphicsPath
    $tail.AddPolygon((Pts @(28, 66, 28, 90, 52, 68)))
    Paint $g $tail $filled $c 6
    $dc = if ($filled) { $cWhite } else { $c }
    Circle $g $dc 28 38 9; Circle $g $dc 45.5 38 9; Circle $g $dc 63 38 9
}
function NavProfile($g, $filled, $c) {
    $head = New-Object Drawing.Drawing2D.GraphicsPath
    $head.AddEllipse(32, 10, 36, 36)
    Paint $g $head $filled $c 6
    $body = New-Object Drawing.Drawing2D.GraphicsPath
    $body.AddArc(14, 54, 72, 72, 180, 180)
    $body.CloseFigure()
    $clip = New-Object Drawing.Region (New-Object Drawing.RectangleF(0, 0, 100, 90))
    $g.SetClip($clip, 'Replace')
    Paint $g $body $filled $c 6
    $g.ResetClip()
}
$grey = Col '#8A8F98'
foreach ($n in 'Home', 'Orders', 'Support', 'Profile') {
    $fn = "Nav$n"; $name = $n.ToLower()
    Make "$ico\nav\${name}.png" 192 192 100 ([scriptblock]::Create("param(`$g) $fn `$g `$false `$grey"))
    Make "$ico\nav\${name}_filled.png" 192 192 100 ([scriptblock]::Create("param(`$g) $fn `$g `$true `$cGreen"))
}

# ───────────────────────── UI ICONS (replace pixelated Figma crops) ─────────────────────────
Write-Host 'UI icons'
$ui = Join-Path $ico 'ui'
New-Item -ItemType Directory -Force -Path $ui | Out-Null

Make "$ui\copy.png" 192 192 100 { param($g)
    $back = RR 28 18 44 58 8; StrokeP $g $back $cGreen 6
    $front = RR 40 34 44 58 8; FillP $g $front $cPale; StrokeP $g $front $cGreen 6
}
Make "$ui\download.png" 192 192 100 { param($g)
    Line $g $cGreen 8 50 18 50 62
    PolyLine $g (Pts @(32, 48, 50, 68, 68, 48)) $cGreen 8
    Line $g $cGreen 8 22 78 78 78
}
Make "$ui\info_circle.png" 192 192 100 { param($g)
    Ring $g $cGreen 7 14 14 72
    Circle $g $cGreen 46 28 10
    Line $g $cGreen 8 50 46 50 72
}
Make "$ui\pickup_dot.png" 192 192 100 { param($g)
    Circle $g $cPale 10 10 80
    Circle $g $cGreen 28 28 44
    Circle $g $cWhite 42 42 16
}
Make "$ui\dropoff_dot.png" 192 192 100 { param($g)
    Circle $g $cPale 10 10 80
    Circle $g $cDark 28 28 44
    Circle $g $cWhite 42 42 16
}
Make "$ui\promo.png" 192 192 100 { param($g)
    $tag = New-Object Drawing.Drawing2D.GraphicsPath
    $tag.AddPolygon((Pts @(18, 30, 62, 14, 86, 38, 70, 82, 26, 66)))
    FillP $g $tag $cGreen
    Circle $g $cWhite 34 34 14
    Circle $g $cGreen 38 38 6
}
Make "$ui\loyalty_gift.png" 192 192 100 { param($g)
    $lid = RR 18 34 64 14 4; FillP $g $lid $cGreen
    $box = RR 22 48 56 36 4; FillP $g $box $cLight
    Line $g $cDeep 6 50 34 50 84
    Line $g $cDeep 6 22 56 78 56
    Arc $g $cGreen 5 34 16 20 24 200 140
    Arc $g $cGreen 5 46 16 20 24 200 140
}
Make "$ui\tip_driver.png" 192 192 100 { param($g)
    Circle $g $cPale 12 12 76
    Ring $g $cGreen 6 12 12 76
    $font = New-Object Drawing.Font('Arial Black', 36, [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Pixel)
    $b = B $cGreen
    $g.DrawString('%', $font, $b, 28, 28)
    $b.Dispose(); $font.Dispose()
}
Make "$ui\offers_header.png" 192 192 100 { param($g)
    $tag = New-Object Drawing.Drawing2D.GraphicsPath
    $tag.AddPolygon((Pts @(14, 28, 70, 14, 86, 50, 70, 86, 14, 72)))
    FillP $g $tag $cGreen
    Circle $g $cWhite 28 42 16
}
Make "$ui\order_box.png" 192 192 100 { param($g)
    $body = RR 18 34 64 50 8
    FillP $g $body $cSoft; StrokeP $g $body $cGreen 6
    Line $g $cGreen 5 18 52 82 52
    $tape = RR 44 34 12 14 0; FillP $g $tape $cGreen
    Line $g $cDark 5 50 18 50 34
}
Make "$ui\payment_card.png" 192 192 100 { param($g)
    $card = RR 12 28 76 48 8
    FillP $g $card $cPale; StrokeP $g $card $cGreen 6
    $stripe = RR 12 40 76 12 0; FillP $g $stripe $cGreen
    Line $g $cDark 5 24 66 52 66
}
Make "$ui\payment_calendar.png" 192 192 100 { param($g)
    $cal = RR 18 24 64 60 8
    FillP $g $cal $cPale; StrokeP $g $cal $cGreen 6
    $head = RR 18 24 64 16 0; FillP $g $head $cGreen
    Line $g $cDark 5 34 16 34 34
    Line $g $cDark 5 66 16 66 34
    Circle $g $cGreen 34 56 8
    Circle $g $cGreen 50 56 8
    Circle $g $cGreen 66 56 8
}
Make "$ui\payment_receipt.png" 192 192 100 { param($g)
    $r = RR 24 10 52 80 6
    FillP $g $r $cPale; StrokeP $g $r $cGreen 6
    Line $g $cGreen 4 36 28 64 28
    Line $g $cGreen 4 36 42 64 42
    Line $g $cGreen 4 36 56 56 56
    Line $g $cDark 4 36 72 64 72
}

Write-Host 'Done.'

