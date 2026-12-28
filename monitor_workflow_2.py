#!/usr/bin/env python3
import subprocess
import time
import json

def check_workflow_status():
    try:
        result = subprocess.run(['gh', 'run', 'list', '--json', 'databaseId,status,conclusion,name,createdAt', '--limit', '1'], 
                              capture_output=True, text=True)
        if result.returncode == 0:
            runs = json.loads(result.stdout)
            if runs:
                run = runs[0]
                print(f"Workflow: {run['name']}")
                print(f"Status: {run['status']}")
                print(f"Conclusion: {run['conclusion']}")
                print(f"Created: {run['createdAt']}")
                
                if run['status'] == 'completed':
                    if run['conclusion'] == 'success':
                        print("✅ Workflow completed successfully!")
                        return True
                    else:
                        print("❌ Workflow completed with failure!")
                        return False
                else:
                    print("⏳ Workflow still running...")
                    return None
        else:
            print(f"Error checking workflow status: {result.stderr}")
            return None
    except Exception as e:
        print(f"Error: {e}")
        return None

if __name__ == "__main__":
    print("Monitoring GitHub workflow...")
    while True:
        result = check_workflow_status()
        if result is not None:
            break
        print("Waiting 15 seconds...")
        time.sleep(15)