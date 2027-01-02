#!/bin/bash
# Makes a signing key for Android: tool/make_key.sh <empty folder outside the repository> [days it is valid]
# The owner's key is made once and never again: an app signed with another key cannot update the one that is installed.
# It writes the key, its password, the key as text for GitHub, and its fingerprint, which is no secret.
set -euo pipefail
folder=$1 days=${2:-18250}
repo=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$folder"
case $(cd "$folder" && pwd)/ in "$repo"/*) echo 'Never inside the repository.'; exit 1 ;; esac
[ -z "$(ls -A "$folder")" ] || { echo "$folder is not empty."; exit 1; }
umask 077
export DEAR_DAY_KEY_PASSWORD=$(openssl rand -hex 16)
keytool -genkeypair -keystore "$folder/dear-day-key.p12" -storetype PKCS12 -alias dear-day -keyalg RSA -keysize 4096 \
  -validity "$days" -dname 'CN=Dear Day' -storepass:env DEAR_DAY_KEY_PASSWORD 2> /dev/null
printf '%s\n' "$DEAR_DAY_KEY_PASSWORD" > "$folder/password.txt"
base64 -w0 "$folder/dear-day-key.p12" > "$folder/dear-day-key.txt"
"$repo/tool/key_fingerprint.sh" "$folder/dear-day-key.p12" > "$folder/fingerprint.txt"
