#!/bin/bash

# Скрипт для копирования APK на устройство при подключении
APK_SOURCE="./znayka-debug-apk/app-debug.apk"
APK_DEST="/sdcard/Download/znayka-1000pts.apk"

echo "Waiting for device connection..."
while true; do
    if adb devices | grep -q "device$"; then
        echo "Device connected!"
        
        # Копируем APK
        if [ -f "$APK_SOURCE" ]; then
            echo "Copying APK from $APK_SOURCE to $APK_DEST..."
            adb push "$APK_SOURCE" "$APK_DEST"
            
            if [ $? -eq 0 ]; then
                echo "✅ APK copied successfully!"
                echo "APK size: $(ls -lh $APK_SOURCE | awk '{print $5}')"
                echo "Location on device: $APK_DEST"
                
                # Устанавливаем APK
                echo "Installing APK..."
                adb install -r "$APK_SOURCE"
                
                if [ $? -eq 0 ]; then
                    echo "✅ APK installed successfully!"
                    echo "You can now launch the Znayka app from your device."
                else
                    echo "❌ Failed to install APK"
                fi
            else
                echo "❌ Failed to copy APK"
            fi
        else
            echo "❌ APK source file not found: $APK_SOURCE"
        fi
        break
    else
        echo "Waiting for device..."
        sleep 2
    fi
done