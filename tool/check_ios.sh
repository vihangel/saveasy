#!/usr/bin/env bash
# Confere a IPA exportada, inclusive a ligação nativa com AppTrackingTransparency.
set -euo pipefail
ipa=${1:?Informe o caminho da IPA}
number=${2:?Informe o número da build}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
unzip -q "$ipa" 'Payload/Runner.app/*' -d "$tmp"
app="$tmp/Payload/Runner.app"
plist="$app/Info.plist"
[[ $(plutil -extract CFBundleIdentifier raw "$plist") == br.com.saveeasy.app ]]
[[ $(plutil -extract CFBundleVersion raw "$plist") == "$number" ]]
[[ -n $(plutil -extract NSUserTrackingUsageDescription raw "$plist") ]]
[[ -n $(plutil -extract GADApplicationIdentifier raw "$plist") ]]
codesign --verify --deep --strict "$app"
xcrun nm -m "$app/Runner" > "$tmp/symbols"
if ! grep -F 'OBJC_CLASS_$_ATTrackingManager' "$tmp/symbols"; then
  echo "Build $number sem vínculo nativo com ATTrackingManager. Não enviar." >&2
  exit 1
fi
strings "$app/Runner" > "$tmp/strings"
grep -Fx 'requestTrackingAuthorizationWithCompletionHandler:' "$tmp/strings"
echo "Build $number validada localmente. Teste o consentimento e o banner em aparelho."
