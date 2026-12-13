param([string]$Godot = "godot", [string]$FFmpeg = "../tools451/package/ffmpeg.exe", [switch]$PackageOnly)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $out = New-Item -ItemType Directory -Force ../CrazyGames
    if (!$PackageOnly) {
        & $Godot --headless --log-file ../tools451/build.log --export-release CrazyGames "$out/index.html"
        if ($LASTEXITCODE -ne 0) { throw "Godot export failed" }
        Copy-Item crazygames.js $out.FullName
        node pack-web.cjs $out.FullName
        if ($LASTEXITCODE -ne 0) { throw "Engine compression failed" }
        Move-Item -LiteralPath "$out/index.wasm" -Destination ../tools451/unpacked.wasm -Force
        & $FFmpeg -loglevel error -y -i audio/RaccattaMonitorSong.mp3 -map 0:a:0 -codec:a libmp3lame -b:a 96k -ar 44100 -map_metadata -1 "$out/music.mp3"
        if ($LASTEXITCODE -ne 0) { throw "Music encoding failed" }
    }
    $names = 'index.html','index.js','index.png','index.pck','index.bin','index.audio.worklet.js','index.audio.position.worklet.js','crazygames.js','music.mp3'
    $files = $names | ForEach-Object { Get-Item -LiteralPath (Join-Path $out $_) }
    $pack = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes("$out/index.pck"))
    # Godot keeps the original song path in its UID cache even when the audio is external.
    if ($pack.Contains('RaccattaMonitorSong.mp3.import') -or $pack.Contains('imported/RaccattaMonitorSong.mp3-')) { throw "Music still embedded" }
    if ($files.Length -ne $names.Length -or ($files | Where-Object Length -eq 0)) { throw "Missing or empty file" }
    if (!(Select-String -Quiet -SimpleMatch 'DecompressionStream' "$out/index.js")) { throw "Missing compression loader" }
    foreach ($asset in 'game.gdc','art.gdc','shift.gdc','portal.gdc','TT.png.import','sanpresenzio.png.import','Azonix.otf.import','intro.mp3.import','burst.mp3.import') {
        if (!$pack.Contains($asset)) { throw "Missing $asset" }
    }
    if (!(Select-String -Quiet -SimpleMatch 'crazygames.js' "$out/index.html")) { throw "Missing SDK bridge" }
    $bytes = ($files | Measure-Object Length -Sum).Sum
    $initial = $bytes - (Get-Item "$out/music.mp3").Length
    if ($initial -ge 15000000) { throw "Initial payload at least 15 MB" }
    Write-Output "Initial files at most $initial bytes"
    Compress-Archive -LiteralPath $files.FullName -DestinationPath ../RaccattaMonitor-CrazyGames.zip -Force
    Write-Output "Bundle verified ($bytes bytes)"
} finally {
    Pop-Location
}
