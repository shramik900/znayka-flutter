#!/usr/bin/env python3
import subprocess
import requests
import zipfile
import io
import os

def download_apk():
    try:
        # Get the latest successful run
        result = subprocess.run(['gh', 'run', 'list', '--json', 'databaseId,status,conclusion,name,createdAt', '--limit', '1'], 
                              capture_output=True, text=True)
        if result.returncode == 0:
            runs = eval(result.stdout)
            if runs and runs[0]['conclusion'] == 'success':
                run_id = runs[0]['databaseId']
                print(f"Downloading artifacts for run ID: {run_id}")
                
                # Download artifact directly
                result = subprocess.run(['gh', 'run', 'download', str(run_id), '--name', 'znayka-debug-apk', '--dir', '/tmp'], 
                                      capture_output=True, text=True)
                if result.returncode == 0:
                    print("Artifact downloaded successfully")
                    
                    # Find the APK file
                    apk_file = None
                    for file in os.listdir('/tmp'):
                        if file.endswith('.apk'):
                            apk_file = os.path.join('/tmp', file)
                            break
                    
                    if apk_file:
                        print(f"APK file found: {apk_file}")
                        
                        # Copy to Download directory
                        download_path = '/sdcard/Download/znayka-fresh.apk'
                        os.makedirs(os.path.dirname(download_path), exist_ok=True)
                        
                        # Use adb to push the file to phone
                        result = subprocess.run(['adb', 'push', apk_file, download_path], 
                                              capture_output=True, text=True)
                        if result.returncode == 0:
                            print(f"APK copied to {download_path}")
                            
                            # Check file size
                            size = os.path.getsize(apk_file)
                            print(f"APK size: {size} bytes")
                            
                            # List files in Download directory
                            result = subprocess.run(['adb', 'shell', 'ls', '-la', '/sdcard/Download/'], 
                                                  capture_output=True, text=True)
                            print("Download directory contents:")
                            print(result.stdout)
                            
                            return True
                        else:
                            print(f"Error pushing APK: {result.stderr}")
                    else:
                        print("APK file not found in downloaded artifacts")
                else:
                    print(f"Error downloading artifact: {result.stderr}")
            else:
                print("No successful runs found")
        else:
            print(f"Error getting runs: {result.stderr}")
    except Exception as e:
        print(f"Error: {e}")
    
    return False

if __name__ == "__main__":
    if download_apk():
        print("✅ APK download and copy successful!")
    else:
        print("❌ APK download failed!")