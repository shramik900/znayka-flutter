#!/bin/bash

# Скрипт для запуска сборки через GitHub API
# Требуется GitHub Personal Access Token с правами workflow

echo "=== ЗАПУСК СБОРКИ ЧЕРЕЗ GITHUB API ==="
echo ""

# Проверяем, есть ли токен
if [ -z "$GITHUB_TOKEN" ]; then
    echo "Ошибка: Переменная окружения GITHUB_TOKEN не установлена"
    echo ""
    echo "Чтобы создать токен:"
    echo "1. Зайдите в https://github.com/settings/tokens"
    echo "2. Нажмите 'Generate new token'"
    echo "3. Выберите 'repo' и 'workflow' permissions"
    echo "4. Сгенерируйте токен и скопируйте его"
    echo ""
    echo "Установите токен:"
    echo "export GITHUB_TOKEN=ваш_токен_здесь"
    echo ""
    echo "Или запустите:"
    echo "./trigger-build-with-token ваш_токен"
    exit 1
fi

# Получаем ID workflow
echo "Поиск workflow..."
WORKFLOW_LIST=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
    -H "Accept: application/vnd.github.v3+json" \
    "https://api.github.com/repos/shramik900/znayka-flutter/actions/workflows")

# Ищем наш workflow
WORKFLOW_ID=$(echo "$WORKFLOW_LIST" | jq -r '.workflows[] | select(.path | contains("android-production")) | .id')

if [ -z "$WORKFLOW_ID" ] || [ "$WORKFLOW_ID" == "null" ]; then
    echo "Ошибка: Не удалось найти workflow 'android-production'"
    echo "Доступные workflow:"
    echo "$WORKFLOW_LIST" | jq -r '.workflows[] | .path'
    exit 1
fi

echo "Найден workflow ID: $WORKFLOW_ID"

# Запускаем workflow
echo "Запуск сборки..."
RESPONSE=$(curl -s -X POST \
    -H "Authorization: token $GITHUB_TOKEN" \
    -H "Accept: application/vnd.github.v3+json" \
    "https://api.github.com/repos/shramik900/znayka-flutter/actions/workflows/$WORKFLOW_ID/dispatches" \
    -d '{"ref": "feature/ui-merge"}')

if echo "$RESPONSE" | grep -q "message"; then
    echo "Ошибка при запуске workflow:"
    echo "$RESPONSE"
    exit 1
else
    echo "✅ Сборка успешно запущена!"
    echo ""
    echo "Проверьте статус сборки:"
    echo "https://github.com/shramik900/znayka-flutter/actions"
    echo ""
    echo "Дождитесь завершения (3-5 минут) и скачайте APK артефакт"
fi