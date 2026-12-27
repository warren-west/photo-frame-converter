@echo off
setlocal
title Convert photos for digital frame
set "SELF=%~f0"
set "ROOT=%~dp0"
powershell -NoProfile -Command "$t=[IO.File]::ReadAllText($env:SELF); Invoke-Expression $t.Substring($t.LastIndexOf('#PS'+'START#'))"
echo.
pause
exit /b

#PSSTART#
# ---- Settings you can change ----
$MaxSide = 1920            # longest side in pixels (never enlarges)
$Quality = 90              # JPEG quality, 1-100
$OutName = 'frame_photos'  # output folder, created next to this script
# ---------------------------------

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$sep  = [IO.Path]::DirectorySeparatorChar
$root = [IO.Path]::GetFullPath($env:ROOT).TrimEnd($sep) + $sep
$out  = [IO.Path]::Combine($root, $OutName) + $sep
$log  = [IO.Path]::Combine($root, $OutName + '_failed.txt')
if ([IO.File]::Exists($log)) { [IO.File]::Delete($log) }

$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$encParams = New-Object System.Drawing.Imaging.EncoderParameters 1
$encParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality, [long]$Quality)

# EXIF orientation value -> rotation needed
$turn = @{ 2='RotateNoneFlipX'; 3='Rotate180FlipNone'; 4='Rotate180FlipX'; 5='Rotate90FlipX'; 6='Rotate90FlipNone'; 7='Rotate270FlipX'; 8='Rotate270FlipNone' }

$done = 0; $skipped = 0; $failed = 0
Write-Host "Looking for .jpg files in $root"

Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Extension -eq '.jpg' -and -not $_.Name.StartsWith('._') -and
                 -not $_.FullName.StartsWith($out, [StringComparison]::OrdinalIgnoreCase) } |
  ForEach-Object {
    $src = $_.FullName
    $rel = $src.Substring($root.Length)
    $dst = [IO.Path]::Combine($out, $rel)
    $tmp = $dst + '.tmp'

    if ([IO.File]::Exists($dst) -and [IO.File]::GetLastWriteTimeUtc($dst) -ge $_.LastWriteTimeUtc) {
      $skipped++
      return
    }

    $img = $null; $bmp = $null; $g = $null
    try {
      $img = [System.Drawing.Image]::FromFile($src)
      if ($img.PropertyIdList -contains 0x0112) {
        $v = $img.GetPropertyItem(0x0112).Value
        $o = [int]$v[0] + [int]$v[1]   # value is 1-8, works in either byte order
        if ($turn.ContainsKey($o)) { $img.RotateFlip([System.Drawing.RotateFlipType]$turn[$o]) }
      }

      $scale = [Math]::Min(1.0, $MaxSide / [Math]::Max($img.Width, $img.Height))
      $w = [Math]::Max(1, [int]($img.Width * $scale))
      $h = [Math]::Max(1, [int]($img.Height * $scale))

      # Drawing onto a fresh RGB bitmap drops odd colour modes and metadata
      $bmp = New-Object System.Drawing.Bitmap ($w, $h, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
      $g = [System.Drawing.Graphics]::FromImage($bmp)
      $g.Clear([System.Drawing.Color]::White)
      $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
      $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
      $g.DrawImage($img, (New-Object System.Drawing.Rectangle (0, 0, $w, $h)))

      [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dst))
      $bmp.Save($tmp, $codec, $encParams)
      if ([IO.File]::Exists($dst)) { [IO.File]::Delete($dst) }
      [IO.File]::Move($tmp, $dst)
      $done++
      Write-Host "OK      $rel"
    }
    catch {
      $failed++
      Write-Host "FAILED  $rel" -ForegroundColor Red
      [IO.File]::AppendAllText($log, $rel + '  -  ' + $_.Exception.Message + [Environment]::NewLine)
      if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) }
    }
    finally {
      if ($g)   { $g.Dispose() }
      if ($bmp) { $bmp.Dispose() }
      if ($img) { $img.Dispose() }
    }
  }

Write-Host ''
Write-Host "Converted: $done   Already done: $skipped   Failed: $failed"
if ($done + $skipped -gt 0) { Write-Host "Your converted photos are in: $out" }
if ($failed -gt 0) { Write-Host "Files that could not be read are listed in: $log" -ForegroundColor Yellow }
