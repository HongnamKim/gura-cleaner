#!/usr/bin/env python3
"""가상 맥 Safari(WebDriver, 127.0.0.1:4444 터널)로 페이지를 열고 맥 설치 파일 단서를 찾는다(2026-12-09).

페이지와 스크립트는 가상 맥 Safari 안에서 읽고 거르며, 메인 맥에는 찾은 문자열과 화면 사진만 가져온다.
사용법: webprobe.py <이름> <URL> [기다릴 초=8] [누를 글자...]
단서 앞뒤 글자 수는 환경 변수 CTX(기본 100). 결과: runs/web/<이름>.json, runs/web/<이름>.png
"""
import base64, json, os, sys, time, urllib.request

D = "http://127.0.0.1:4444"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "runs", "web")

def call(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(D + path, data=data, method=method, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=180) as r:
        return json.load(r)["value"]

# 페이지 안에서 실행한다: 문서·iframe·불러온 스크립트에서 단서를 찾아 앞뒤 문맥만 돌려준다.
PROBE = r"""
const done = arguments[arguments.length - 1];
const CTX = arguments.length > 1 ? arguments[0] : 100;
const re = /[^"'\s<>()]*\.(pkg|dmg|mpkg)\b[^"'\s<>()]*|SKCertService|KeySharp|nxWeb|TEWeb|MagicLine|XecureWeb|keysharp|Veraport|veraport|Delfino|ASTx|nProtect|nxKey|CrossEX|IPinside|AnySign|CrossWeb|INISAFE|MaSafe|ePageSAFER|RAON ?K|KUpload|INNORIX|VestCert|SecuKit|UniSign|MoaSign|nxFirewall/g;
function hits(src, text) {
  const out = []; let m; re.lastIndex = 0;
  while ((m = re.exec(text)) && out.length < 60) {
    out.push({src, hit: m[0], ctx: text.slice(Math.max(0, m.index - CTX), m.index + m[0].length + CTX).replace(/\s+/g, " ")});
  }
  return out;
}
(async () => {
  const r = {url: location.href, title: document.title, text: (document.body ? document.body.innerText : "").slice(0, 6000),
             links: [], frames: [], resources: [], hits: [], errors: []};
  for (const a of document.querySelectorAll("a[href], [onclick]")) {
    const t = (a.innerText || a.title || "").trim().slice(0, 60);
    r.links.push({text: t, href: a.getAttribute("href") || "", onclick: (a.getAttribute("onclick") || "").slice(0, 200)});
  }
  r.links = r.links.slice(0, 400);
  r.hits.push(...hits("document", document.documentElement.outerHTML));
  for (const f of document.querySelectorAll("iframe, frame")) {
    r.frames.push(f.src);
    try { r.hits.push(...hits("frame " + f.src, f.contentDocument.documentElement.outerHTML)); } catch (e) { r.errors.push("frame " + f.src + ": " + e); }
  }
  const res = performance.getEntriesByType("resource").map(e => e.name);
  r.resources = res.slice(0, 300);
  for (const u of res.filter(u => /\.(js|jsp|json|html?)(\?|$)/i.test(u)).slice(0, 120)) {
    try { const t = await (await fetch(u)).text(); r.hits.push(...hits(u, t)); } catch (e) { r.errors.push(u + ": " + e); }
  }
  done(r);
})();
"""

def main():
    name, url = sys.argv[1], sys.argv[2]
    wait = float(sys.argv[3]) if len(sys.argv) > 3 else 8
    os.makedirs(OUT, exist_ok=True)
    sid = call("POST", "/session", {"capabilities": {"alwaysMatch": {"browserName": "safari"}}})["sessionId"]
    try:
        call("POST", f"/session/{sid}/timeouts", {"script": 150000, "pageLoad": 90000})
        try:
            call("POST", f"/session/{sid}/url", {"url": url})
        except Exception as e:
            print("navigate:", e)
        time.sleep(wait)
        for text in sys.argv[4:]:  # 글자가 같은 링크·버튼을 차례로 누른다
            try:
                print("click", text, call("POST", f"/session/{sid}/execute/sync", {"script":
                    "const t = arguments[0]; const e = [...document.querySelectorAll('a,button,li,span,[onclick]')]"
                    ".find(e => (e.textContent || '').trim() === t); if (!e) return 'none'; e.click(); return 'ok';", "args": [text]}))
            except Exception as e:
                print("click", text, e)
            time.sleep(wait)
        try:
            r = call("POST", f"/session/{sid}/execute/async", {"script": PROBE, "args": [int(os.environ.get("CTX", "100"))]})
        except Exception as e:
            r = {"url": url, "error": str(e)}
        try:
            png = call("GET", f"/session/{sid}/screenshot")
            open(os.path.join(OUT, name + ".png"), "wb").write(base64.b64decode(png))
        except Exception as e:
            r["screenshot_error"] = str(e)
    finally:
        call("DELETE", f"/session/{sid}")
    json.dump(r, open(os.path.join(OUT, name + ".json"), "w"), ensure_ascii=False, indent=1)
    print("url:", r.get("url"), "| title:", r.get("title"), "| error:", r.get("error", ""))
    seen = set()
    for h in r.get("hits", []):
        k = (h["hit"], h["src"])
        if k in seen:
            continue
        seen.add(k)
        print(f"- [{h['src'][-70:]}] {h['hit']}")
    print("errors:", len(r.get("errors", [])), "| resources:", len(r.get("resources", [])), "| links:", len(r.get("links", [])))

main()
