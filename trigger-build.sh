#!/bin/bash

echo "=== Автоматический запуск сборки APK ==="
echo ""
echo "Попытка запустить сборку вручную..."
echo ""

# Проверяем, есть ли gh CLI
if command -v gh &> /dev/null; then
    echo "Найден GitHub CLI, пытаюсь запустить workflow..."
    
    # Получаем ID workflow
    WORKFLOW_ID=$(gh workflow list --limit 1 --json id | jq -r '.[0].id')
    
    if [ -n "$WORKFLOW_ID" ]; then
        echo "ID workflow: $WORKFLOW_ID"
        gh workflow run "$WORKFLOW_ID" --ref feature/ui-merge
        echo "Сборка запущена!"
    else
        echo "Не удалось получить ID workflow"
    fi
else
    echo "GitHub CLI не найден"
    echo "Ручной запуск:"
    echo "1. Зайдите в репозиторий: https://github.com/shramik900/znayka-flutter"
    echo "2. Перейдите во вкладку Actions"
    echo "3. Найдите workflow 'Build Znayka Android APK - Production'"
    echo "4. Нажмите 'Run workflow' и выберите ветку feature/ui-merge"
    echo "5. Нажмите 'Run workflow'"
fi

echo ""
echo "После запуска сборки:"
echo "1. Дождитесь завершения (зеленая галочка)"
echo "2. Скачайте APK артефакт"
echo "3. Скопируйте в /sdcard/Download/znayka-landscape-fixed.apk"