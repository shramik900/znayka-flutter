#!/bin/bash

# Скрипт для проверки статуса сборки и скачивания APK
echo "Проверка статуса сборки GitHub Actions..."

# Проверяем, есть ли gh CLI
if command -v gh &> /dev/null; then
    echo "Проверяем последние запуски workflow..."
    gh run list --limit 3 --branch feature/ui-merge
else
    echo "GitHub CLI не найден. Проверяем вручную на GitHub."
    echo "1. Зайдите в репозиторий: https://github.com/shramik900/znayka-flutter"
    echo "2. Перейдите во вкладку Actions"
    echo "3. Найдите workflow 'Build Znayka Android APK'"
    echo "4. Дождитесь завершения сборки"
    echo "5. Скачайте APK артефакт"
fi

echo ""
echo "После успешной сборки APK будет доступен для скачивания."
echo "Путь к APK: znayka_flutter/build/app/outputs/flutter-apk/app-debug.apk"