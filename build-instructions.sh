#!/bin/bash

echo "=== Сборка APK для исправления лейаута ==="
echo "1. Проверка статуса сборки GitHub Actions..."
echo ""
echo "Инструкции:"
echo "1. Перейдите в репозиторий: https://github.com/shramik900/znayka-flutter"
echo "2. Перейдите во вкладку Actions"
echo "3. Найдите workflow 'Build Znayka Android APK - Landscape Fix'"
echo "4. Дождитесь завершения сборки (зеленая галочка)"
echo "5. Скачайте APK артефакт 'znayka-landscape-fixed-apk'"
echo ""
echo "6. Скопируйте APK в /sdcard/Download/znayka-landscape-fixed.apk"
echo ""
echo "Текущая ветка: feature/ui-merge"
echo "Последние коммиты:"
cd /home/ubuntu/AntiGem/Znayka && git log --oneline -5