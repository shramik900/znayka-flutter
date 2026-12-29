#!/usr/bin/env python3
import requests
import json
import time
import os
from urllib.parse import urlparse

# Get GitHub token from git remote
remote_url = os.popen('git remote get-url origin').read().strip()
if 'github.com' in remote_url:
    # Extract token from URL if present
    parsed = urlparse(remote_url)
    if parsed.username and 'ghp_' in parsed.username:
        token = parsed.username
    else:
        # Try to get from environment
        token = os.environ.get('GITHUB_TOKEN')
        if not token:
            print("Error: No GitHub token found. Please set GITHUB_TOKEN environment variable.")
            exit(1)
else:
    print("Error: Not a GitHub remote URL")
    exit(1)

repo = "shramik900/znayka-flutter"
workflow_id = "build-apk.yml"
ref = "feature/ui-merge"

# API endpoint
url = f"https://api.github.com/repos/{repo}/actions/workflows/{workflow_id}/dispatches"

headers = {
    "Accept": "application/vnd.github.v3+json",
    "Authorization": f"token {token}"
}

# Payload
data = {
    "ref": ref
}

print(f"Triggering workflow {workflow_id} on branch {ref}...")
print(f"Repository: {repo}")
print(f"Token: {token[:10]}...")

try:
    response = requests.post(url, headers=headers, json=data)
    
    if response.status_code == 204:
        print("✅ Workflow triggered successfully!")
        
        # Get workflow run ID from the response headers
        run_url = response.headers.get('Location')
        if run_url:
            print(f"Workflow run URL: {run_url}")
            
            # Monitor the workflow status
            print("\n🔄 Monitoring workflow status...")
            
            # Extract run ID from Location header
            run_id = run_url.split('/')[-1]
            check_url = f"https://api.github.com/repos/{repo}/actions/runs/{run_id}"
            
            while True:
                check_response = requests.get(check_url, headers=headers)
                
                if check_response.status_code == 200:
                    run_data = check_response.json()
                    status = run_data['status']
                    conclusion = run_data.get('conclusion')
                    
                    print(f"Status: {status}")
                    
                    if status == 'completed':
                        print(f"Conclusion: {conclusion}")
                        
                        if conclusion == 'success':
                            print("🎉 Workflow completed successfully!")
                            break
                        else:
                            print("❌ Workflow failed!")
                            
                            # Get logs
                            jobs_url = f"https://api.github.com/repos/{repo}/actions/runs/{run_id}/jobs"
                            jobs_response = requests.get(jobs_url, headers=headers)
                            
                            if jobs_response.status_code == 200:
                                jobs_data = jobs_response.json()
                                for job in jobs_data['jobs']:
                                    job_name = job['name']
                                    job_conclusion = job['conclusion']
                                    if job_conclusion == 'failure':
                                        print(f"Failed job: {job_name}")
                                        logs_url = job['logs_url']
                                        logs_response = requests.get(logs_url, headers=headers)
                                        if logs_response.status_code == 200:
                                            print("📄 Job logs:")
                                            print(logs_response.text[-2000:])  # Last 2000 chars
                            break
                    
                    time.sleep(15)  # Wait 15 seconds before checking again
                else:
                    print(f"Error checking status: {check_response.status_code}")
                    break
                    
        else:
            print("No Location header found in response")
    else:
        print(f"Error triggering workflow: {response.status_code}")
        print(response.text)

except requests.exceptions.RequestException as e:
    print(f"Error making request: {e}")