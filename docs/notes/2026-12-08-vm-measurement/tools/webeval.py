#!/usr/bin/env python3
"""가상 맥 Safari(WebDriver)에서 페이지를 열고 JS 식 하나의 값을 문자열로 돌려받는다(2026-12-09).
사용법: webeval.py <URL> <JS 식> [기다릴 초=8]
예: webeval.py https://… 'String(window.fn_download_KeySharpBiz)'
"""
import json, sys, time, urllib.request

D = "http://127.0.0.1:4444"

def call(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(D + path, data=data, method=method, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=180) as r:
        return json.load(r)["value"]

url, expr = sys.argv[1], sys.argv[2]
wait = float(sys.argv[3]) if len(sys.argv) > 3 else 8
sid = call("POST", "/session", {"capabilities": {"alwaysMatch": {"browserName": "safari"}}})["sessionId"]
try:
    call("POST", f"/session/{sid}/timeouts", {"script": 150000, "pageLoad": 90000})
    try:
        call("POST", f"/session/{sid}/url", {"url": url})
    except Exception as e:
        print("navigate:", e)
    time.sleep(wait)
    script = "const done = arguments[0]; (async () => { try { done(String(await (" + expr + "))); } catch (e) { done('오류: ' + e); } })();"
    print(call("POST", f"/session/{sid}/execute/async", {"script": script, "args": []}))
finally:
    call("DELETE", f"/session/{sid}")
