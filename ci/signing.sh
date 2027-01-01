#!/usr/bin/env bash
# Permanent signing key, so that a new version installs over the old one and keeps the saves.
#   ci/signing.sh prepare        writes the keystore from the secret PVUL_SIGNING_KEY ("password:base64")
#   ci/signing.sh sign <aab>     signs an app bundle
#   ci/signing.sh verify <file>  checks that an APK or AAB carries exactly this certificate
set -euo pipefail
WANT="$(tr -d '[:space:]' < "$(dirname "$0")/signing_cert.sha256")"
STORE="${RUNNER_TEMP:?}/pvul.keystore"
case "$1" in
prepare)
  KEY="$(printf %s "${PVUL_SIGNING_KEY:-}" | tr -d '[:space:]')"
  if [ -z "$KEY" ]; then
    echo "::error::Secret PVUL_SIGNING_KEY is missing. Add it in Settings > Secrets and variables > Actions."; exit 1
  fi
  PASS="${KEY%%:*}"; echo "::add-mask::$PASS"; echo "::add-mask::${KEY#*:}"
  (umask 077; printf %s "${KEY#*:}" | base64 -d > "$STORE") || { echo "::error::PVUL_SIGNING_KEY is incomplete, copy the whole file again"; exit 1; }
  HAVE="$(STOREPASS="$PASS" keytool -list -v -keystore "$STORE" -storepass:env STOREPASS -alias pvul 2>/dev/null | sed -n 's/.*SHA256: //p' | head -1 | tr -d ':[:space:]' | tr A-F a-f || true)"
  if [ "$HAVE" != "$WANT" ]; then echo "::error::PVUL_SIGNING_KEY is not the PVUL CITY key or is damaged"; exit 1; fi
  { echo "GODOT_ANDROID_KEYSTORE_DEBUG_PATH=$STORE"; echo "GODOT_ANDROID_KEYSTORE_DEBUG_USER=pvul"; echo "GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=$PASS"; } >> "$GITHUB_ENV"
  echo "Signing key ready" ;;
sign)
  # the Android build leaves debug bundles unsigned, so the AAB is signed here
  jarsigner -keystore "$STORE" -storepass:env GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD "$2" pvul > "$RUNNER_TEMP/jarsigner.log" 2>&1 || { tail -5 "$RUNNER_TEMP/jarsigner.log"; echo "::error::Could not sign $2"; exit 1; }
  echo "$2: signed" ;;
verify)
  case "$2" in
    *.apk) HAVE="$("$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)/apksigner" verify --print-certs "$2" | sed -n 's/.*certificate SHA-256 digest: //p' | head -1)" ;;
    *) jarsigner -verify "$2" > /dev/null || { echo "::error::$2 is damaged or unsigned"; exit 1; }
       HAVE="$(keytool -printcert -jarfile "$2" | sed -n 's/.*SHA256: //p' | head -1 | tr -d ':[:space:]' | tr A-F a-f)" ;;
  esac
  if [ "$HAVE" != "$WANT" ]; then echo "::error::$2 is signed with another key ($HAVE)"; exit 1; fi
  echo "$2: signed with the permanent key" ;;
esac
