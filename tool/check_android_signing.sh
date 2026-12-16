#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

flutter_command=${AURENMAX_FLUTTER:-flutter}
sdk=${ANDROID_SDK_ROOT:-${ANDROID_HOME:?Set ANDROID_HOME or ANDROID_SDK_ROOT}}
export PATH="${JAVA_HOME:+$JAVA_HOME/bin:}$PATH"
apk_dir=build/app/outputs/flutter-apk
gradle_production_apk=build/app/outputs/apk/production/release/app-production-release.apk
if [ -e "$apk_dir/app-production-release.apk" ] || [ -e "$gradle_production_apk" ]; then
  echo 'Move the existing production APK before running the disposable signing check.' >&2
  exit 2
fi
scratch=$(mktemp -d)
trap 'rm -r -- "$scratch"' EXIT

expect_rejection() {
  local properties=$1
  local message=$2
  if AURENMAX_SIGNING_PROPERTIES="$properties" "$flutter_command" build apk \
      --flavor production --release --no-pub > "$scratch/rejected.log" 2>&1; then
    echo 'The production build unexpectedly succeeded.' >&2
    exit 1
  fi
  if ! grep -F "$message" "$scratch/rejected.log"; then
    cat "$scratch/rejected.log" >&2
    exit 1
  fi
}

expect_rejection "$scratch/absent.properties" 'Production signing requires an upload keystore'

export AURENMAX_SIGNING_PROPERTIES="$scratch/absent.properties"
"$flutter_command" build apk --flavor internal --debug --no-pub
"$flutter_command" build apk --flavor internal --release --no-pub
debug_signers=$("$sdk/build-tools/36.0.0/apksigner" verify --print-certs "$apk_dir/app-internal-debug.apk")
if [[ "$debug_signers" != *"CN=Android Debug"* ]]; then
  echo 'The internal debug build must use the Android development certificate.' >&2
  exit 1
fi
debug_cert=$(sed -n 's/^Signer #1 certificate SHA-256 digest: //p' <<< "$debug_signers")
tool/verify_android_signer.sh "$apk_dir/app-internal-debug.apk" "$debug_cert" com.aurenmax.ai.internal
tool/verify_android_signer.sh "$apk_dir/app-internal-release.apk" "$debug_cert" com.aurenmax.ai.internal

# ML Kit loads the manifest registrars reflectively. Check the final, shrunk
# DEX because a debug build and the Flutter tests cannot catch their removal.
"$sdk/build-tools/36.0.0/dexdump" "$apk_dir/app-internal-release.apk" |
  awk -F"'" '
    /Class descriptor/ { descriptor = $2 }
    / name +:/ { name = $2 }
    / type +:/ { signature = $2 }
    /PUBLIC CONSTRUCTOR/ && name == "<init>" && signature == "()V" { print descriptor }
  ' > "$scratch/constructors"
for registrar in common/internal/CommonComponentRegistrar \
                 vision/common/internal/VisionCommonRegistrar \
                 vision/face/internal/FaceRegistrar; do
  if ! grep -Fxq "Lcom/google/mlkit/$registrar;" "$scratch/constructors"; then
    echo "Missing ML Kit constructor in internal release: $registrar" >&2
    exit 1
  fi
done

# Generate a disposable CI fixture. These credentials and APK are never published.
fixture_password=$(openssl rand -hex 24)
keytool -genkeypair -alias fixture -keyalg RSA -dname 'CN=AurenMax Signing Fixture' \
  -validity 1 -keystore "$scratch/fixture.p12" -storetype PKCS12 \
  -storepass "$fixture_password" > "$scratch/keytool.log" 2>&1
keytool -genkeypair -alias debug-fixture -keyalg RSA -dname 'CN=Android Debug' \
  -validity 1 -keystore "$scratch/fixture.p12" -storetype PKCS12 \
  -storepass "$fixture_password" >> "$scratch/keytool.log" 2>&1
fixture_fingerprint() {
  keytool -exportcert -alias "$1" -keystore "$scratch/fixture.p12" \
    -storepass "$fixture_password" | openssl dgst -sha256 -r | cut -d' ' -f1
}
write_properties() {
  umask 077
  printf 'storeFile=%s\nstorePassword=%s\nkeyPassword=%s\nkeyAlias=%s\ncertificateSha256=%s\n' \
    "$scratch/fixture.p12" "$fixture_password" "$fixture_password" "$1" "$2" > "$scratch/fixture.properties"
}

write_properties fixture "$(printf '%064d' 0)"
expect_rejection "$scratch/fixture.properties" 'does not match the expected SHA-256 fingerprint'
debug_fixture_cert=$(fixture_fingerprint debug-fixture)
write_properties debug-fixture "$debug_fixture_cert"
expect_rejection "$scratch/fixture.properties" 'Production signing certificate is debug-signed'
fixture_cert=$(fixture_fingerprint fixture)
write_properties fixture "$fixture_cert"
export AURENMAX_SIGNING_PROPERTIES="$scratch/fixture.properties"
"$flutter_command" build apk --flavor production --release --no-pub
tool/verify_android_signer.sh "$apk_dir/app-production-release.apk" "$fixture_cert" com.aurenmax.ai
# Remove the synthetic production artifact so it cannot be mistaken for a release.
mv "$apk_dir/app-production-release.apk" "$scratch/fixture.apk"
if [ -e "$gradle_production_apk" ] && cmp -s "$gradle_production_apk" "$scratch/fixture.apk"; then
  mv "$gradle_production_apk" "$scratch/gradle-fixture.apk"
fi
if [ -e "$apk_dir/app-production-release.apk.sha1" ]; then
  mv "$apk_dir/app-production-release.apk.sha1" "$scratch/fixture.apk.sha1"
fi
