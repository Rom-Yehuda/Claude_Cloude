# צריבת כתוביות עברית לתוך הסרטון
# שימוש:  .\_tools\burn-subs.ps1 "07_edited\my video.mp4" "03_subtitles\my video.srt"
# תוצאה:  08_exports\<name> - subs.mp4
param(
    [Parameter(Mandatory = $true)][string]$Video,
    [Parameter(Mandatory = $true)][string]$Srt,
    [string]$Font = "Arial",
    [int]$Size = 24
)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$in   = (Resolve-Path $Video).Path
$name = [IO.Path]::GetFileNameWithoutExtension($in)
$out  = Join-Path $root "08_exports\$name - subs.mp4"

# ffmpeg filter needs a simple path: copy the srt to a temp ascii name
$tmp = Join-Path $env:TEMP "subs_tmp.srt"
Copy-Item (Resolve-Path $Srt) $tmp -Force
$filterPath = ($tmp -replace '\\', '/') -replace ':', '\:'
$style = "FontName=$Font,FontSize=$Size,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=2,Alignment=2"

ffmpeg -hide_banner -y -i $in -vf "subtitles='$filterPath':force_style='$style'" `
    -c:v libx264 -crf 20 -preset medium -c:a copy $out
Write-Host "Done: $out"
