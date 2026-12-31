#!/bin/sh
# Builds the pretend keyboard and the pretend recogniser of speech for tool/device_check.py: tool/pen_keyboard/build.sh <file.apk>
set -eu
out=$(realpath -m "$1")
mkdir -p "$(dirname "$out")"
cd "$(dirname "$0")"
sdk=${ANDROID_HOME:?}
tools=$(ls -d "$sdk"/build-tools/* | sort -V | tail -1)
jar=$(ls -d "$sdk"/platforms/android-3[6-9]*/android.jar | sort -V | head -1)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
"$tools/aapt2" compile --dir res -o "$work/res.zip"
"$tools/aapt2" link -I "$jar" --manifest AndroidManifest.xml -o "$work/app.apk" "$work/res.zip"
javac -nowarn --release 11 -cp "$jar" -d "$work/classes" ./*.java
"$tools/d8" --release --min-api 29 --lib "$jar" --output "$work" $(find "$work/classes" -name '*.class')
(cd "$work" && zip -q app.apk classes.dex)
"$tools/zipalign" -f 4 "$work/app.apk" "$out"
# A throwaway key: this never leaves the test.
keytool -genkeypair -keystore "$work/key" -storepass testing -alias test -keyalg RSA -validity 2 -dname CN=test 2> /dev/null
"$tools/apksigner" sign --ks "$work/key" --ks-pass pass:testing "$out"
