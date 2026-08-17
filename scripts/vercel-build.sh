#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.44.8}"
FLUTTER_SDK_DIR="${TMPDIR:-/tmp}/flutter-${FLUTTER_VERSION}"

if [[ ! -x "${FLUTTER_SDK_DIR}/bin/flutter" ]]; then
  git clone \
    --branch "${FLUTTER_VERSION}" \
    --depth 1 \
    https://github.com/flutter/flutter.git \
    "${FLUTTER_SDK_DIR}"
fi

export PATH="${FLUTTER_SDK_DIR}/bin:${PATH}"

flutter config --enable-web --no-analytics
flutter pub get
flutter build web --release --no-source-maps --no-wasm-dry-run
