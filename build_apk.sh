#!/bin/bash
set -e

echo "Cleaning previous build..."
flutter clean

echo "Getting dependencies..."
flutter pub get

echo "Building APK..."
GRADLE_OPTS="-Xmx1536m -XX:MaxMetaspaceSize=768m" flutter build apk --debug

echo "Copying APK..."
mkdir -p /home/ubuntu/AntiGem
cp build/app/outputs/flutter-apk/app-debug.apk /home/ubuntu/AntiGem/znayka.apk

echo "Build completed: /home/ubuntu/AntiGem/znayka.apk"
