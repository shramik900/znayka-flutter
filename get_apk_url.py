#!/usr/bin/env python3
import requests
import json

# Используем GitHub CLI для получения токена
# Или можно использовать gh CLI напрямую

repo = "shramik900/znayka-flutter"
run_id = "52342937613"  # ID последнего успешного прогона

# URL для получения информации о ране
url = f"https://api.github.com/repos/{repo}/actions/runs/{run_id}"

try:
    # Используем gh CLI для аутентификации
    import subprocess
    
    # Получаем токен через gh
    result = subprocess.run(['gh', 'auth', 'token'], capture_output=True, text=True)
    token = result.stdout.strip()
    
    if not token:
        print("Error: Could not get GitHub token")
        exit(1)
    
    headers = {
        "Accept": "application/vnd.github.v3+json",
        "Authorization": f"token {token}"
    }
    
    response = requests.get(url, headers=headers)
    
    if response.status_code == 200:
        run_data = response.json()
        
        # Ищем артефакты APK
        artifacts_url = f"https://api.github.com/repos/{repo}/actions/runs/{run_id}/artifacts"
        artifacts_response = requests.get(artifacts_url, headers=headers)
        
        if artifacts_response.status_code == 200:
            artifacts_data = artifacts_response.json()
            
            for artifact in artifacts_data.get('artifacts', []):
                name = artifact.get('name', '')
                if 'apk' in name.lower() or 'debug' in name.lower():
                    download_url = artifact.get('archive_download_url', '')
                    size = artifact.get('size', 0)
                    
                    print(f"📦 Found APK artifact:")
                    print(f"   Name: {name}")
                    print(f"   Size: {size:,} bytes ({size/1024/1024:.1f} MB)")
                    print(f"   Download URL: {download_url}")
                    print(f"   Direct download: {download_url}?token={token}")
                    
                    # Создаем прямую ссылку для скачивания
                    print(f"\n🔗 Direct download link:")
                    print(f"curl -L -H 'Authorization: token {token}' '{download_url}' -o znayka-latest.apk")
                    
                    break
            else:
                print("❌ No APK artifacts found")
        else:
            print(f"❌ Error getting artifacts: {artifacts_response.status_code}")
    else:
        print(f"❌ Error getting run info: {response.status_code}")
        
except Exception as e:
    print(f"Error: {e}")
    
    # Альтернативный способ через gh CLI
    print("\n🔄 Alternative method using gh CLI:")
    print("gh run download 52342937613")
    print("\nOr view artifacts in browser:")
    print(f"https://github.com/shramik900/znayka-flutter/actions/runs/{run_id}")