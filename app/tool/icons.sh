#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

# Keep both adaptive layers on the original canvas, including the space around π.
rsvg-convert ../logo.svg -o assets/icon/icon.png
echo '#foreground { display: none !important }' | rsvg-convert -s /dev/stdin ../logo.svg -o assets/icon/background.png
echo '#background { display: none !important }' | rsvg-convert -s /dev/stdin ../logo.svg -o assets/icon/foreground.png
dart pub global run flutter_launcher_icons -f flutter_launcher_icons.yaml

# Fit π and its shadow within the central safe circle (80% of the icon width).
for size in 192 512; do
  magick assets/icon/background.png \( assets/icon/foreground.png -resize 84% \) \
    -gravity center -composite -resize "${size}x${size}" -strip "web/icons/Icon-maskable-$size.png"
done

rsvg-convert -w 512 ../logo.svg -o tool/screenshots/assets/logo.png
rsvg-convert -w 180 ../logo.svg -o ../website/public/images/icone.png
rsvg-convert -w 48 ../logo.svg -o ../website/public/favicon.png
