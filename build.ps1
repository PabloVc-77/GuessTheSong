# Genera release\GuessTheSong.zip
# Uso: powershell -ExecutionPolicy Bypass -File build.ps1

Set-Location $PSScriptRoot
$python = ".\venv\Scripts\python.exe"
$app = "release\app\GuessTheSong"
$zip = "release\GuessTheSong.zip"

foreach ($file in "ffmpeg\ffmpeg.exe", "ffmpeg\ffprobe.exe", "deno\deno.exe") {
    if (-not (Test-Path $file)) { throw "Falta $file" }
}

# YouTube cambia a menudo: cada build usa el yt-dlp mas reciente.
& $python -m pip install --quiet --upgrade "yt-dlp[default]"
if ($LASTEXITCODE -ne 0) { throw "No se pudo actualizar yt-dlp" }

# Los intermedios van a %TEMP% para que no quede un .exe que no funciona en build\
& $python -m PyInstaller --noconfirm --distpath release\app --workpath "$env:TEMP\GuessTheSong-build" GuessTheSong.spec
if ($LASTEXITCODE -ne 0) { throw "PyInstaller ha fallado" }

# Archivos que el .exe necesita a su lado
New-Item -ItemType Directory -Force "$app\ffmpeg", "$app\deno", "$app\data" | Out-Null
Copy-Item ffmpeg\ffmpeg.exe, ffmpeg\ffprobe.exe "$app\ffmpeg"
Copy-Item deno\deno.exe "$app\deno"
Get-ChildItem data\*.txt | Where-Object Name -ne "prueba.txt" | Copy-Item -Destination "$app\data"

# tar de Windows: crea el zip mucho mas rapido que Compress-Archive
if (Test-Path $zip) { Remove-Item $zip }
& "$env:SystemRoot\System32\tar.exe" -a -cf $zip -C release\app GuessTheSong
if ($LASTEXITCODE -ne 0) { throw "No se pudo crear el zip" }

Write-Host "Listo: $PSScriptRoot\$zip"
