# Runs the photo model on Windows, and checks that it writes none of the events that Windows could collect.
# The library can write them, so a plain use of the same library is watched first: it has to be caught.
$ErrorActionPreference = 'Stop'
$provider = '{3a26b1ff-7484-7484-7484-15261f42614d}'

function Watch-Events([string] $name, [scriptblock] $run) {
  $file = "$PWD\$name.etl"
  logman create trace $name -p $provider 0xffffffffffffffff 0xff -o $file -ets | Out-Null
  if ($LASTEXITCODE) { throw 'Windows would not watch the events' }
  try { & $run | Out-Host } finally { logman stop $name -ets | Out-Null }
  $found = @(Get-WinEvent -Path $file -Oldest -ErrorAction SilentlyContinue | Where-Object { $_.ProviderId -eq [guid] $provider })
  Write-Host "${name}: $($found.Count) events"
  foreach ($event in $found) { Write-Host "  $($event.ToXml())" }
  $found.Count
}

python -m pip install --quiet --disable-pip-version-check onnxruntime==1.28.0
if ($LASTEXITCODE) { throw 'The library for the comparison could not be fetched' }
$plain = Watch-Events 'plain-use' { python -c "import onnxruntime as o; o.InferenceSession('assets/food/eyes.onnx', providers=['CPUExecutionProvider'])" }
if ($plain -eq 0) { throw 'The check itself does not work: a plain use of the library was not seen' }

$ours = Watch-Events 'dear-day' {
  flutter test integration_test/eyes_test.dart -d windows
  if ($LASTEXITCODE) { throw 'The photo model does not work on Windows' }
}
if ($ours -ne 0) { throw 'The photo model wrote events that Windows could collect' }
Write-Host 'The photo model works and writes no events.'
