# Pro Gym — Windows build with the Supabase keys from env.json.
#
# Run on a Windows PC (a Mac cannot build Windows apps), in PowerShell, from
# the project folder:
#   powershell -ExecutionPolicy Bypass -File tool\build_windows.ps1
#
# Needs: Flutter SDK, Visual Studio 2022 with "Desktop development with C++",
# and Windows Developer Mode switched on (plugins use symlinks).
$ErrorActionPreference = 'Stop'

if (-not (Test-Path 'env.json')) {
  throw "env.json topilmadi. Uni Mac'dagi loyiha papkasidan nusxalang (Supabase kalitlari shunda)."
}

flutter config --enable-windows-desktop | Out-Null
flutter pub get
flutter build windows --release --dart-define-from-file=env.json

$release = 'build\windows\x64\runner\Release'
$zip = 'ProGym-windows.zip'
# The .exe needs every file next to it (DLLs, data folder): ship the whole folder.
Compress-Archive -Path "$release\*" -DestinationPath $zip -Force

Write-Host ''
Write-Host "Tayyor: $release\pro_gym.exe"
Write-Host "Boshqa kompyuterga: $zip (ochib, ichidagi pro_gym.exe ni ishga tushiring)"
