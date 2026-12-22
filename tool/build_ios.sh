#!/usr/bin/env bash
# Gera e valida a IPA localmente. Não faz upload.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ! ${1:-} =~ ^[1-9][0-9]*$ || $1 -lt 4 ]]; then
  echo 'Use tool/build_ios.sh NUMERO (4 ou superior)' >&2
  exit 2
fi
export PERMISSION_HANDLER_INFO_PLIST="$PWD/ios/Runner/Info.plist"
export PERMISSION_HANDLER_VERBOSE=1
fvm flutter build ipa --release --build-number="$1"
tool/check_ios.sh build/ios/ipa/saveeasy2026.ipa "$1"
