#!/usr/bin/env python3
"""Try configured AI providers in order and normalize their output for the curriculum validator."""
import json, os, sys, time, urllib.error, urllib.request
from pathlib import Path

REQUEST = Path("/tmp/gemini-request.json")
OUT = Path("/tmp/gemini-response.json")
request = json.loads(REQUEST.read_text(encoding="utf-8"))
prompt = request["contents"][0]["parts"][0]["text"]
schema_hint = "Return only a valid JSON object with this shape: {\"lessons\":[...]} and follow the requested lesson fields exactly."

def post(url, headers, body):
    data = json.dumps(body, ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers={**headers, "Content-Type":"application/json"}, method="POST")
    with urllib.request.urlopen(req, timeout=90) as response:
        return json.loads(response.read().decode("utf-8"))

providers = []
gemini_key = os.getenv("GEMINI_API_KEY")
if gemini_key:
    providers.append(("Gemini", lambda: post(
        "https://generativelanguage.googleapis.com/v1beta/models/" + os.getenv("GEMINI_MODEL","gemini-3.5-flash-lite") + ":generateContent",
        {"x-goog-api-key":gemini_key},
        request)))

openrouter_key = os.getenv("OPENROUTER_API_KEY")
if openrouter_key:
    providers.append(("OpenRouter", lambda: post(
        "https://openrouter.ai/api/v1/chat/completions",
        {"Authorization":"Bearer "+openrouter_key, "HTTP-Referer":"https://github.com/shramik900/znayka-flutter", "X-Title":"Znayka curriculum"},
        {"model":os.getenv("OPENROUTER_MODEL",""),"messages":[{"role":"user","content":prompt+"\\n"+schema_hint}],"response_format":{"type":"json_object"},"temperature":0.2})))

groq_key = os.getenv("GROQ_API_KEY")
if groq_key:
    providers.append(("Groq", lambda: post(
        "https://api.groq.com/openai/v1/chat/completions",
        {"Authorization":"Bearer "+groq_key},
        {"model":os.getenv("GROQ_MODEL","llama-3.3-70b-versatile"),"messages":[{"role":"user","content":prompt+"\\n"+schema_hint}],"response_format":{"type":"json_object"},"temperature":0.2})))

yandex_key, folder = os.getenv("YANDEX_API_KEY"), os.getenv("YANDEX_FOLDER_ID")
if yandex_key and folder:
    providers.append(("YandexGPT", lambda: post(
        "https://llm.api.cloud.yandex.net/v1/chat/completions",
        {"Authorization":"Api-Key "+yandex_key},
        {"model":os.getenv("YANDEX_MODEL","gpt://"+folder+"/yandexgpt/latest"),"messages":[{"role":"user","content":prompt+"\\n"+schema_hint}],"temperature":0.2})))

if not providers:
    raise SystemExit("No AI provider configured. Add GOOGLE_GEMINI_KEY, or optional OPENROUTER_API_KEY / GROQ_API_KEY / YANDEX_API_KEY + YANDEX_FOLDER_ID.")

errors=[]
for name, call in providers:
    try:
        print("Trying provider: "+name, flush=True)
        result=call()
        if name=="Gemini":
            normalized=result
        else:
            content=result["choices"][0]["message"]["content"]
            if isinstance(content, list):
                content="".join(x.get("text","") for x in content if isinstance(x,dict))
            normalized={"candidates":[{"content":{"parts":[{"text":content}]}}]}
        OUT.write_text(json.dumps(normalized,ensure_ascii=False),encoding="utf-8")
        print("Provider returned a response: "+name, flush=True)
        sys.exit(0)
    except Exception as exc:
        # Do not print request headers, tokens, or secret values.
        message=str(exc)
        errors.append(name+": "+message[:300])
        print("Provider unavailable or rejected request: "+name+" ("+message[:180]+")",file=sys.stderr,flush=True)
        time.sleep(2)
raise SystemExit("All configured providers failed: "+" | ".join(errors))
