# דחיסת סרטון לשיתוף (H.264, ‏1080p לכל היותר)
# שימוש:  .\_tools\compress.ps1 "07_edited\my video.mp4" [-Crf 28]
param(
    [Parameter(Mandatory = $true)][string]$Video,
    [int]$Crf = 28
)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$in   = (Resolve-Path $Video).Path
$name = [IO.Path]::GetFileNameWithoutExtension($in)
$out  = Join-Path $root "08_exports\$name - דחוס.mp4"
ffmpeg -hide_banner -y -i $in -vf "scale='min(1920,iw)':-2" -c:v libx264 -crf $Crf -preset slow `
    -c:a aac -b:a 128k -movflags +faststart $out
Write-Host "Done: $out"
