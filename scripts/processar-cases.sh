#!/usr/bin/env bash
# =============================================================================
# Youse Cosmetics · v2 — cases reais da marca (fotos e vídeo de clientes)
#
#   bash scripts/processar-cases.sh          # chamado também pelo processar-midia.sh
#
# Origem: ../midia-extra/extra (originais, nunca alterados aqui).
# Gera:
#   - assets/img/cases/<produto>-900.webp, -600.webp e <produto>.jpg (fallback)
#   - assets/video/case-btx.mp4 (H.264 720x1280, crf 30, sem recompressão de tamanho do original)
#   - assets/video/case-btx-poster.jpg e .webp (quadro com o cabelo liso)
# =============================================================================
set -u
cd "$(dirname "$0")/.."
ORIG="../midia-extra/extra"
A="assets"
FF="ffmpeg -v error -y"
mkdir -p "$A/img/cases" "$A/video"

# produto → arquivo original (fotos de clientes)
declare -A FOTO=(
  [quiabo]="470728108_18362497402191971_1667797774229306338_n.jpg.jpeg"
  [hydraspecial]="476440142_18369482059191971_4152106586222545867_n.jpg.jpeg"
  [sos]="486413445_18051638669241423_3222110442736825852_n.jpg.jpeg"
  [glamour]="486474119_18051638681241423_4620776985553985736_n.jpg.jpeg"
)
for n in "${!FOTO[@]}"; do
  src="$ORIG/${FOTO[$n]}"
  $FF -i "$src" -vf "scale=900:-2:flags=lanczos" -c:v libwebp -quality 74 "$A/img/cases/$n-900.webp"
  $FF -i "$src" -vf "scale=600:-2:flags=lanczos" -c:v libwebp -quality 74 "$A/img/cases/$n-600.webp"
  $FF -i "$src" -vf "scale=900:-2:flags=lanczos" -q:v 4 "$A/img/cases/$n.jpg"
  echo "   foto: $n"
done

# vídeo do BTX Quiabo (cliente): cabelo ondulado → liso
V="$ORIG/AQMrpcJW639kbWkmfYIMs5ahwcE00vWHVy4mX5l9BySU5ieOoEkI3FaFf6iOzmYjxj66pqFdwLJQUzc1DjB3KxNf6o32u4LP0A7ybvI (1).mp4"
$FF -i "$V" -vf "scale=720:1280:flags=lanczos" -c:v libx264 -preset slow -crf 33 -maxrate 1200k -bufsize 2400k -pix_fmt yuv420p -movflags +faststart -c:a aac -b:a 96k "$A/video/case-btx.mp4"
$FF -ss 36 -i "$V" -frames:v 1 -vf "scale=540:960:flags=lanczos" -q:v 4 "$A/video/case-btx-poster.jpg"
$FF -ss 36 -i "$V" -frames:v 1 -vf "scale=540:960:flags=lanczos" -c:v libwebp -quality 74 "$A/video/case-btx-poster.webp"
echo "   vídeo: case-btx.mp4"
