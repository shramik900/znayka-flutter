#!/usr/bin/env python3
import urllib.request
import urllib.parse
import json
import time
import os

# GitHub repository information
repo_owner = "shramik900"
repo_name = "znayka-flutter"
workflow_id = "build-apk.yml"
ref = "feature/ui-merge"

# GitHub API token - you need to set this as an environment variable or replace with your token
github_token = os.environ.get('GITHUB_TOKEN')

if not github_token:
    print("Error: GITHUB_TOKEN environment variable not set")
    exit(1)

# API endpoint for triggering workflow
url = f"https://api.github.com/repos/{repo_owner}/{repo_name}/actions/workflows/{workflow_id}/dispatches"

# Headers
headers = {
    "Authorization": f"token {github_token}",
    "Accept": "application/vnd.github.v3+json",
    "Content-Type": "application/json"
}

# Payload
payload = {
    "ref": ref
}

# Trigger the workflow
print(f"Triggering workflow '{workflow_id}' on branch '{ref}'...")
try:
    req = urllib.request.Request(url, data=json.dumps(payload).encode(), headers=headers, method='POST')
    with urllib.request.urlopen(req) as response:
        if response.status == 204:
            print("Workflow triggered successfully!")
        else:
            print(f"Unexpected response status: {response.status}")
except urllib.error.HTTPError as e:
    print(f"HTTP Error {e.code}: {e.reason}")
    if e.code == 401:
        print("Authentication failed. Check your GITHUB_TOKEN.")
    elif e.code == 404:
        print("Workflow not found. Check the workflow ID and repository.")
    else:
        print(f"Check your request and try again.")
except Exception as e:
    print(f"Error: {e}")