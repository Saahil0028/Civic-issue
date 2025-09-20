@echo off
echo Cleaning Flutter project...
flutter clean

echo Getting dependencies...
flutter pub get

echo Force rebuilding Android...
flutter build apk --debug

echo Running on connected device...
flutter run

pause
