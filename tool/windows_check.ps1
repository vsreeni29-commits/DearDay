# Opens the built Windows app twice, takes a picture, and checks that it stays open and keeps its database.
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force pictures | Out-Null
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$exe = Resolve-Path 'build\windows\x64\runner\Release\dear_day.exe'
foreach ($round in 1, 2) {
  $app = Start-Process $exe -PassThru
  Start-Sleep -Seconds 12
  if ($app.HasExited) { throw "The app closed by itself with code $($app.ExitCode)" }
  $size = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $picture = New-Object System.Drawing.Bitmap $size.Width, $size.Height
  $canvas = [System.Drawing.Graphics]::FromImage($picture)
  $canvas.CopyFromScreen($size.Location, [System.Drawing.Point]::Empty, $size.Size)
  $picture.Save("$PWD\pictures\windows-$round.png")
  $app.CloseMainWindow() | Out-Null
  if (-not $app.WaitForExit(10000)) { throw 'The app did not close' }
}
$data = Get-ChildItem $env:APPDATA -Recurse -Filter dear_day.sqlite -ErrorAction SilentlyContinue
if (-not $data) { throw 'No database was made' }
$data | Format-Table FullName, Length
