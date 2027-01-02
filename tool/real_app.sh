#!/bin/bash
# Builds the app under its real name, "Dear Day", and checks it.
#   tool/real_app.sh rehearsal   with a key that is made here and thrown away. Nobody should install this one.
#   tool/real_app.sh release     with the owner's key from the two secrets. Only the run of a version tag does this.
set -euo pipefail
cd "$(dirname "$0")/.."
folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT
export DEAR_DAY_KEYSTORE=$folder/key/dear-day-key.p12
if [ "$1" = release ]; then
  if [ -z "${DEAR_DAY_KEY_FILE:-}" ] || [ -z "${DEAR_DAY_KEY_PASSWORD:-}" ]; then
    echo 'The secrets DEAR_DAY_KEY_FILE and DEAR_DAY_KEY_PASSWORD are not both there. docs/RELEASE.md says how to store them.'
    exit 1
  fi
  mkdir "$folder/key"
  base64 -di <<< "$DEAR_DAY_KEY_FILE" > "$DEAR_DAY_KEYSTORE" || { echo 'DEAR_DAY_KEY_FILE was not copied completely.'; exit 1; }
  fingerprint=android/key-fingerprint.txt
else
  tool/make_key.sh "$folder/key" 2
  export DEAR_DAY_KEY_PASSWORD=$(cat "$folder/key/password.txt")
  fingerprint=$folder/key/fingerprint.txt
fi
unset DEAR_DAY_KEY_FILE
# Before the long build: does the password open the key, and is it the right one?
mine=$(tool/key_fingerprint.sh "$DEAR_DAY_KEYSTORE") || { echo 'The password does not open the key.'; exit 1; }
[ "$mine" = "$(tr -d '[:space:]' < $fingerprint)" ] || { echo 'This is not the key whose fingerprint is kept.'; exit 1; }
flutter build apk --release
python3 tool/check_apk.py build/app/outputs/flutter-apk/app-release.apk "$fingerprint"
