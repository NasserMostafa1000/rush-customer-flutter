Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$files = @(Get-ChildItem "$root\assets\icons" -Recurse -Filter *.png)
[int]$nc = 8; [int]$sz = 140
[int]$nr = [math]::Ceiling($files.Count / $nc)
$bmp = New-Object Drawing.Bitmap(($nc * $sz), ($nr * $sz + 300))
$g = [Drawing.Graphics]::FromImage($bmp)
$g.Clear([Drawing.Color]::White)
$g.InterpolationMode = 'HighQualityBicubic'
$i = 0
foreach ($f in $files) {
    $im = [Drawing.Image]::FromFile($f.FullName)
    $g.DrawImage($im, (($i % $nc) * $sz + 10), ([math]::Floor($i / $nc) * $sz + 10), 120, 120)
    $im.Dispose(); $i++
}
$lg = [Drawing.Image]::FromFile("$root\assets\images\logo.png")
$g.DrawImage($lg, 0, ($nr * $sz), 400, 140)
$sk = [Drawing.Image]::FromFile("$root\assets\images\splash_skyline.png")
$g.DrawImage($sk, 420, ($nr * $sz), 540, 300)
$bmp.Save("$root\tool\_sheet.png")
