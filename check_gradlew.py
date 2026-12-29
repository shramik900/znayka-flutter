#!/usr/bin/env python3
import subprocess
import tempfile
import os

def check_gradlew_in_repo():
    try:
        # Clone the repository to a temporary location
        with tempfile.TemporaryDirectory() as temp_dir:
            print(f"Cloning repository to {temp_dir}")
            result = subprocess.run(['git', 'clone', 'https://github.com/shramik900/znayka-flutter.git', temp_dir], 
                                  capture_output=True, text=True)
            if result.returncode == 0:
                print("Repository cloned successfully")
                
                # Check if gradlew exists in root directory
                gradlew_path = os.path.join(temp_dir, 'gradlew')
                if os.path.exists(gradlew_path):
                    print("✅ gradlew found in root directory")
                    
                    # Check if it's executable
                    if os.access(gradlew_path, os.X_OK):
                        print("✅ gradlew is executable")
                    else:
                        print("❌ gradlew is not executable")
                else:
                    print("❌ gradlew NOT found in root directory")
                    
                # Check android directory too
                android_gradlew_path = os.path.join(temp_dir, 'android', 'gradlew')
                if os.path.exists(android_gradlew_path):
                    print("✅ android/gradlew found")
                else:
                    print("❌ android/gradlew NOT found")
            else:
                print(f"Error cloning repository: {result.stderr}")
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    check_gradlew_in_repo()