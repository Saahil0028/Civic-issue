Write-Host "🧹 Cleaning Flutter project..." -ForegroundColor Yellow
flutter clean

Write-Host "📦 Getting dependencies..." -ForegroundColor Blue  
flutter pub get

Write-Host "🔨 Building Android APK..." -ForegroundColor Green
flutter build apk --debug

Write-Host "🚀 Starting app..." -ForegroundColor Cyan
flutter run

Write-Host "✅ Done! Your app should now show the latest aesthetic version." -ForegroundColor Green
