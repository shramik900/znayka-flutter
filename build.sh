#!/bin/bash

# Сборка APK приложения "Знайка"
echo "Начало сборки APK приложения Знайка..."

# Установка зависимостей
echo "Установка зависимостей..."
flutter pub get

# Проверка кода
echo "Проверка кода..."
flutter analyze

# Сборка APK
echo "Сборка APK..."
flutter build apk --debug

echo "Сборка завершена!"

# Проверка наличия APK файла
if [ -f "build/app/outputs/flutter-apk/app-debug.apk" ]; then
    echo "APK файл успешно создан: build/app/outputs/flutter-apk/app-debug.apk"
    echo "Размер файла: $(du -h build/app/outputs/flutter-apk/app-debug.apk | cut -f1)"
else
    echo "Ошибка: APK файл не найден"
    exit 1
fi