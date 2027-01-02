#!/bin/bash
# Prints the fingerprint of a signing key: tool/key_fingerprint.sh <key>. The password is taken from DEAR_DAY_KEY_PASSWORD.
set -euo pipefail
keytool -exportcert -keystore "$1" -storetype PKCS12 -alias dear-day -storepass:env DEAR_DAY_KEY_PASSWORD 2> /dev/null | sha256sum | cut -c1-64
