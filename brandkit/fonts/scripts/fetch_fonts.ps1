# Windows version. Run from brandkit\fonts\scripts :  powershell -ExecutionPolicy Bypass -File .\fetch_fonts.ps1
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$B = "https://github.com/google/fonts/raw/main/ofl"
New-Item -ItemType Directory -Force NotoSansDevanagari,NotoSansGujarati,AtkinsonHyperlegible | Out-Null
Invoke-WebRequest "$B/notosansdevanagari/NotoSansDevanagari%5Bwdth%2Cwght%5D.ttf" -OutFile "NotoSansDevanagari\NotoSansDevanagari-Variable.ttf"
Invoke-WebRequest "$B/notosansgujarati/NotoSansGujarati%5Bwdth%2Cwght%5D.ttf" -OutFile "NotoSansGujarati\NotoSansGujarati-Variable.ttf"
Invoke-WebRequest "$B/atkinsonhyperlegible/AtkinsonHyperlegible-Regular.ttf" -OutFile "AtkinsonHyperlegible\AtkinsonHyperlegible-Regular.ttf"
Invoke-WebRequest "$B/atkinsonhyperlegible/AtkinsonHyperlegible-Bold.ttf" -OutFile "AtkinsonHyperlegible\AtkinsonHyperlegible-Bold.ttf"
Write-Host "Done. If a URL 404s, download the family from fonts.google.com and save under the SAME file name."
