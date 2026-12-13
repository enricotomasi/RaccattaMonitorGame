param([string]$FFmpeg="ffmpeg")
$ErrorActionPreference="Stop"
Push-Location "$PSScriptRoot/../.."
try {
    foreach ($shape in "wide","tall") {
        $landscape = $shape -eq "wide"
        $size = if ($landscape) {"1920:1080"} else {"1080:1620"}
        $cover = if ($landscape) {"1920x1080"} else {"800x1200"}
        if (!(Test-Path "tools451/frames/${shape}0449.jpg")) { throw "Incomplete recording" }
        $filter = "[0:v]scale=$size,setsar=1,format=yuv420p[a];[1:v]scale=${size}:flags=lanczos,setsar=1,format=yuv420p[b];[a][b]concat=n=2:v=1:a=0,fps=30[v]"
        & $FFmpeg -loglevel error -y -loop 1 -framerate 30 -t 0.4 -i "Media/cover-$cover.png" -framerate 30 -i "tools451/frames/${shape}%04d.jpg" -filter_complex $filter -map "[v]" -r 30 -frames:v 462 -c:v libx264 -preset veryfast -crf 18 -threads 4 -movflags +faststart -an "Media/preview-$shape-30fps.mp4"
        if ($LASTEXITCODE -ne 0) { throw "Encoding failed" }
    }
} finally {
    Pop-Location
}
