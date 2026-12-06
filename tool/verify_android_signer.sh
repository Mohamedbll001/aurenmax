#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo 'Usage: verify_android_signer.sh APK EXPECTED_SHA256 APPLICATION_ID' >&2
  exit 2
fi
apk=$1
expected=$(printf '%s' "$2" | tr -d '[:space:]:' | tr '[:upper:]' '[:lower:]')
app_id=$3
if [[ ! "$expected" =~ ^[a-f0-9]{64}$ ]]; then
  echo 'Expected a SHA-256 certificate fingerprint.' >&2
  exit 2
fi

sdk=${ANDROID_SDK_ROOT:-${ANDROID_HOME:?Set ANDROID_HOME or ANDROID_SDK_ROOT}}
build_tools="$sdk/build-tools/36.0.0"
export PATH="${JAVA_HOME:+$JAVA_HOME/bin:}$PATH"
signers=$("$build_tools/apksigner" verify --print-certs "$apk")
readarray -t fingerprints < <(sed -nE 's/^Signer #[0-9]+ certificate SHA-256 digest: ([0-9a-f]+)$/\1/p' <<< "$signers")
badging=$("$build_tools/aapt2" dump badging "$apk")
actual_id=$(sed -n "s/^package: name='\([^']*\)'.*/\1/p" <<< "$badging")
if [ "${#fingerprints[@]}" -ne 1 ] || [ "${fingerprints[0]:-}" != "$expected" ] || [ "$actual_id" != "$app_id" ]; then
  echo 'APK certificate or application ID does not match the expected values.' >&2
  exit 1
fi
if [ "$app_id" = com.aurenmax.ai ] && [[ "$signers" == *"CN=Android Debug"* ]]; then
  echo 'A debug certificate cannot sign the production application.' >&2
  exit 1
fi
echo "Verified APK certificate and application ID for $app_id."
