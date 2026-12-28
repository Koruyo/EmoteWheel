#!/usr/bin/env bash
# Build the scalable hexagonal button skins with ImageMagick.
set -euo pipefail
for state in Button Selected Glow; do
    case $state in
        Button) base='#170122'; light='#36134b'; edge='#8453b4' ;;
        Selected) base='#51077c'; light='#8424ac'; edge='#dbc6ff' ;;
        Glow) base='#0d0014'; light='#641385'; edge='#b261ff' ;;
    esac
    magick -size 512x128 xc:none -stroke '#170122' -strokewidth 5 -fill '#351653' \
        -draw 'polygon 5,64 45,4 467,4 507,64 467,123 45,123' \
        -stroke "$edge" -strokewidth 4 -fill "$base" \
        -draw 'polygon 10,64 47,8 465,8 502,64 465,119 47,119' \
        -stroke '#7f4aa0' -strokewidth 2 -fill "$light" \
        -draw 'polygon 23,64 53,18 459,18 489,64 459,109 53,109' \
        -stroke none -fill "$base" -draw 'polygon 25,64 487,64 457,107 55,107' \
        -stroke '#c0a5ff' -strokewidth 2 -draw 'line 130,119 382,119' \
        -resize 256x64! -orient TopLeft -depth 8 "Media/Onyxia/$state.tga"
done
