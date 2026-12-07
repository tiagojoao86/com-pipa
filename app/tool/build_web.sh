#!/usr/bin/env bash
# Versão web do app, para rodar dentro do portal em /app/ (prova de conceito).
# Saída em build/web, que o Dockerfile do portal copia para o nginx.
set -euo pipefail
cd "$(dirname "$0")/.."

# Worker do banco local (Drift) compilado das dependências do próprio app
dart compile js -O4 -o web/drift_worker.js tool/drift_worker.dart
rm -f web/drift_worker.js.deps web/drift_worker.js.map

# --no-web-resources-cdn: CanvasKit servido pelo nginx (sem gstatic.com, CSP restrita)
flutter build web --release --base-href /app/ --no-web-resources-cdn --no-wasm-dry-run \
  --dart-define=PIPA_PORTAL=true

# Sem service worker (o Flutter ainda gera um, que só se desregistra)
rm -f build/web/flutter_service_worker.js
