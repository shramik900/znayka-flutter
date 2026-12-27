# Как запустить сборку через GitHub API

## Вариант 1: Через скрипт с токеном

1. **Создайте GitHub Personal Access Token**:
   - Зайдите: https://github.com/settings/tokens
   - Нажмите "Generate new token"
   - Выберите права: `repo` и `workflow`
   - Сгенерируйте и скопируйте токен

2. **Запустите скрипт**:
   ```bash
   ./trigger-build-with-token.sh
   ```

   Или с указанием токена:
   ```bash
   export GITHUB_TOKEN=ваш_токен_здесь
   ./trigger-build-with-token.sh
   ```

## Вариант 2: Через curl напрямую

```bash
curl -X POST \
  -H "Authorization: token ваш_токен" \
  -H "Accept: application/vnd.github.v3+json" \
  "https://api.github.com/repos/shramik900/znayka-flutter/actions/workflows/469898065/dispatches" \
  -d '{"ref": "feature/ui-merge"}'
```

## Вариант 3: Ручной запуск через веб-интерфейс

1. Откройте: https://github.com/shramik900/znayka-flutter
2. Перейдите во вкладку **Actions**
3. Найдите **"Build Znayka Android APK - Production"**
4. Нажмите **"Run workflow"**
5. Выберите ветку **"feature/ui-merge"**
6. Нажмите **"Run workflow"**

## После запуска сборки:

1. Дождитесь завершения (3-5 минут)
2. Скачайте APK артефакт `znayka-production-apk`
3. Скопируйте на телефон:
   ```bash
   adb push znayka-production.apk /sdcard/Download/znayka-landscape-fixed.apk
   ```

## Если возникнут проблемы:

- Проверьте токен (он должен иметь права `repo` и `workflow`)
- Убедитесь, что токен не истек
- Проверьте статус сборки в веб-интерфейсе