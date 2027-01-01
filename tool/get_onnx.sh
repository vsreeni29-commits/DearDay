#!/bin/bash
# Gets the library that runs the photo model, for the tests on Linux. Android and Windows take the same version in their own builds.
# It has to stay at 1.28.0. From 1.29 on the official library sends data about its use.
set -euo pipefail
cd "$(dirname "$0")/.."
out=build/onnx
[ -f $out/libonnxruntime.so ] && exit 0
mkdir -p $out
curl -fsSL --retry 3 -o $out/onnxruntime.zip https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/1.28.0/microsoft.ml.onnxruntime.1.28.0.nupkg
echo "769d1d3ea8ab6cd69f737c9dd4d4462aa4ad0ccfa106eaf506efc40d7bead5db  $out/onnxruntime.zip" | sha256sum -c -
unzip -qjo $out/onnxruntime.zip runtimes/linux-x64/native/libonnxruntime.so -d $out
rm $out/onnxruntime.zip
