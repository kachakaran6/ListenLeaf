# Run from project root:  powershell -ExecutionPolicy Bypass -File scripts\fetch_tessdata.ps1
# tessdata_fast = smallest models (good for a mobile app). If Gujarati accuracy is poor in testing,
# swap to tessdata_best (larger) and record it in docs/DECISIONS.md.
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force assets\tessdata | Out-Null
foreach ($l in "eng","hin","guj") {
  Invoke-WebRequest "https://github.com/tesseract-ocr/tessdata_fast/raw/main/$l.traineddata" -OutFile "assets\tessdata\$l.traineddata"
}
@'
{
  "files": ["eng.traineddata", "hin.traineddata", "guj.traineddata"]
}
'@ | Set-Content assets\tessdata_config.json
Write-Host "Tessdata ready. Declare assets/tessdata/ and assets/tessdata_config.json in pubspec.yaml."
