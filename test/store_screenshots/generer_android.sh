#!/usr/bin/env bash
# Régénère les visuels Google Play FR et EN, à partir du vrai rendu de
# l'app, dans l'arborescence fastlane supply :
#   android/fastlane/metadata/android/{fr-FR,en-US}/images/
#     phoneScreenshots/1_….png … 6_….png   1080×1920, RGB sans alpha
#     featureGraphic.png                    1024×500, RGB sans alpha
#     icon.png                              512×512, RGBA
set -euo pipefail
# SDK Flutter à utiliser (ex. FLUTTER=~/Developer/flutter-3.41.7/bin/flutter).
FLUTTER=${FLUTTER:-flutter}
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for langue in fr en; do
  "$FLUTTER" test test/store_screenshots/captures_store_test.dart \
    --dart-define=PLATEFORME_CAPTURES=android \
    --dart-define=LANGUE_CAPTURES=$langue --dart-define=SORTIE_CAPTURES="$tmp"
done
for paire in fr:fr-FR en:en-US; do
  langue=${paire%%:*}
  images=android/fastlane/metadata/android/${paire#*:}/images
  rm -f "$images"/phoneScreenshots/*.png "$images"/featureGraphic.png "$images"/icon.png
  python3 -I test/store_screenshots/rgba_vers_png.py "$tmp/android/$langue" "$images"
  python3 -I test/store_screenshots/rgba_vers_png.py "$tmp/android/$langue/phoneScreenshots" "$images/phoneScreenshots"
done
