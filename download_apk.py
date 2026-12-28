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
                
                # List artifacts
                result = subprocess.run(['gh', 'run', 'view', str(run_id), '--json', 'artifacts'], 
                                      capture_output=True, text=True)
                if result.returncode == 0:
                    artifacts = eval(result.stdout)
                    apk_artifact = None
                    for artifact in artifacts.get('artifacts', []):
                        if artifact['name'] == 'znayka-debug-apk':
                            apk_artifact = artifact
                            break
                    
                    if apk_artifact:
                        artifact_id = apk_artifact['id']
                        print(f"Found APK artifact: {artifact_id}")
                        
                        # Download artifact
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
                                    
                                    return True
                                else:
                                    print(f"Error pushing APK: {result.stderr}")
                            else:
                                print("APK file not found in downloaded artifacts")
                        else:
                            print(f"Error downloading artifact: {result.stderr}")
                    else:
                        print("znayka-debug-apk artifact not found")
                else:
                    print(f"Error listing artifacts: {result.stderr}")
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