#!/usr/bin/env bash
set -e
mkdir -p assets/tessdata
for l in eng hin guj; do curl -fL "https://github.com/tesseract-ocr/tessdata_fast/raw/main/$l.traineddata" -o "assets/tessdata/$l.traineddata"; done
printf '{\n  "files": ["eng.traineddata", "hin.traineddata", "guj.traineddata"]\n}\n' > assets/tessdata_config.json
