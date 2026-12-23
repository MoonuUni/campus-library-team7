# Run ONCE by the team lead, before the first push. It generates android/ and
# ios/, which are then committed. Other members only run `flutter pub get`.
#   powershell -ExecutionPolicy Bypass -File .\setup.ps1
$ErrorActionPreference = 'Stop'

flutter create . --project-name campus_library --org com.dthu --platforms android,ios
if ($LASTEXITCODE -ne 0) { throw 'flutter create failed' }

# flutter create may add its counter-app test, which does not fit this app.
Remove-Item 'test/widget_test.dart' -ErrorAction SilentlyContinue

# Release APKs need the INTERNET permission in the main manifest.
$manifest = 'android/app/src/main/AndroidManifest.xml'
$xml = Get-Content $manifest -Raw
if ($xml -notmatch 'android.permission.INTERNET') {
  $xml = $xml -replace '(<application)', "<uses-permission android:name=`"android.permission.INTERNET`"/>`n    `$1"
  Set-Content $manifest $xml -NoNewline
}

flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }

flutter analyze
flutter test

Write-Host "`nNext: flutterfire configure (see README)." -ForegroundColor Green
