# Renders the final-review narration with AJ's local Piper voice and pushes the audio on this branch.
# Run from the repo root (branch narration-audio): powershell -ExecutionPolicy Bypass -File narration-audio\render.ps1
$ErrorActionPreference = 'Stop'
$voice = Join-Path $env:USERPROFILE '.legimancer\voice'
$piper = Join-Path $voice 'venv\Scripts\piper.exe'
$model = Join-Path $voice 'en_US-lessac-high.onnx'
$data  = Get-Content -Raw -Encoding UTF8 'narration-audio\narration.json' | ConvertFrom-Json
$tmp   = Join-Path $env:TEMP 'duet-narration-wav'
New-Item -ItemType Directory -Force $tmp | Out-Null
$count = 0
foreach ($video in $data.PSObject.Properties) {
  $slug = $video.Name
  $dir = Join-Path 'narration-audio' $slug
  New-Item -ItemType Directory -Force $dir | Out-Null
  foreach ($pair in $video.Value) {
    $id = $pair[0]; $text = $pair[1]
    $wav = Join-Path $tmp "$slug-$id.wav"
    $text | & $piper -m $model --length-scale 1.22 --sentence-silence 0.4 -f $wav
    if ($LASTEXITCODE -ne 0) { throw "piper failed on $slug $id" }
    & ffmpeg -hide_banner -loglevel error -y -i $wav -c:a libopus -b:a 64k (Join-Path $dir "$id.opus")
    if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed on $slug $id" }
    $count++
  }
}
Write-Host "Rendered $count clips"
& ffprobe -v error -show_entries format=duration -of csv=p=0 'narration-audio\segment-addition\01.opus'
& ffprobe -v error -show_entries format=duration -of csv=p=0 'narration-audio\hinge-theorem\08.opus'
$env:GIT_TERMINAL_PROMPT = '0'
git add narration-audio
git commit -m "Narration audio for final review videos"
git push origin narration-audio
