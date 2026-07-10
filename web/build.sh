#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
MACHIN="${MACHIN:-machin}"
[ -f ml/models/quad.json ] || { echo "ml/models/quad.json missing — run examples/train.src first" >&2; exit 1; }
mkdir -p docs
cat src/quad.src ml/vendor/tinybrain.src ml/vendor/evolve.src web/quad_wasm.src | "$MACHIN" encode /dev/stdin > /tmp/quad_wasm.mfl
"$MACHIN" build /tmp/quad_wasm.mfl --target wasm -o docs/quad.wasm
cp web/index.html docs/index.html
cp ml/models/quad.json docs/quad.json
ls -la docs/
echo "built docs/ — serve: python3 -m http.server -d docs 8343"
