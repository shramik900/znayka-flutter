#!/usr/bin/env python3
import subprocess
import requests

def get_workflow_logs():
    try:
        # Get the latest run ID
        result = subprocess.run(['gh', 'run', 'list', '--limit', '1', '--json', 'databaseId'], 
                              capture_output=True, text=True)
        if result.returncode == 0:
            runs = eval(result.stdout)  # Simple JSON parse for this case
            if runs:
                run_id = runs[0]['databaseId']
                print(f"Getting logs for run ID: {run_id}")
                
                # Download logs using GitHub CLI
                log_result = subprocess.run(['gh', 'run', 'view', str(run_id), '--log'], 
                                          capture_output=True, text=True)
                if log_result.returncode == 0:
                    logs = log_result.stdout
                    # Save logs to file
                    with open('/home/ubuntu/AntiGem/Znayka/workflow_logs.txt', 'w') as f:
                        f.write(logs)
                    print("Logs saved to workflow_logs.txt")
                    
                    # Show error lines (last 50 lines)
                    lines = logs.split('\n')
                    error_lines = [line for line in lines if 'error' in line.lower() or 'failed' in line.lower()]
                    if error_lines:
                        print("\nRecent errors:")
                        for line in error_lines[-20:]:
                            print(f"  {line}")
                    else:
                        print("\nNo obvious errors found. Showing last 50 lines of logs:")
                        for line in lines[-50:]:
                            print(f"  {line}")
                else:
                    print(f"Error downloading logs: {log_result.stderr}")
            else:
                print("No workflow runs found")
        else:
            print(f"Error getting workflow runs: {result.stderr}")
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    get_workflow_logs()