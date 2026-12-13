# תמלול עברית עם מודל ivrit.ai
# שימוש:  .\_tools\transcribe.ps1 "01_raw\my video.mp4"
# תוצאה:  02_audio\<name>.wav + 03_subtitles\<name>.srt (+ .vtt, .json עם חותמות זמן למילים)
param(
    [Parameter(Mandatory = $true)][string]$Video,
    [string]$Formats = "srt,vtt,json"
)
$ErrorActionPreference = "Stop"
$root  = Split-Path $PSScriptRoot -Parent
$model = Join-Path $PSScriptRoot "models\ivrit-whisper-large-v3-turbo-ct2"
$in    = Resolve-Path $Video
$name  = [IO.Path]::GetFileNameWithoutExtension($in)
$wav   = Join-Path $root "02_audio\$name.wav"
$out   = Join-Path $root "03_subtitles"

# 1. חילוץ אודיו (מונו 16kHz + נרמול עוצמה)
ffmpeg -hide_banner -loglevel error -y -i $in -vn -ac 1 -ar 16000 -af loudnorm $wav

# 2. תמלול (CPU, int8)
foreach ($f in $Formats.Split(",")) {
    whisper-ctranslate2 $wav --model_directory $model --language he `
        --device cpu --compute_type int8 --threads 8 `
        --word_timestamps True --output_format $f --output_dir $out
}
Write-Host "Done: $out\$name.*"
