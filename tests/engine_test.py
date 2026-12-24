#!/usr/bin/env python3
"""Ma Reader reads aloud only through the Ebook Reader's engine. Headless Chrome, muted (the audio clock still runs).
   python3 tests/engine_test.py [http://localhost:8081] [picture.png]
Its own text is pasted and deleted again; his texts are never opened. Exit 0 = every line is ok."""
import json, os, re, sys, tarfile, hashlib, urllib.request, urllib.error
from playwright.sync_api import sync_playwright
U = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8081"
PIC = sys.argv[2] if len(sys.argv) > 2 else None
HOME = os.path.expanduser("~")
EBOOK = HOME + "/Developer/MANTRA_EBOOK_READER_PRIVATE/web/"
BACKUP = HOME + "/Backups/maread-before-ebook-engine-2026-12-24/"
bad = []
def ok(name, cond, more=""):
    print("ok  " if cond else "FAIL", name, more)
    if not cond: bad.append(name)
def get(path, method="GET"):
    try:
        with urllib.request.urlopen(urllib.request.Request(U + path, method=method, data=b"{}" if method == "POST" else None), timeout=20) as r: return r.status, r.read()
    except urllib.error.HTTPError as e: return e.code, e.read()

for f in ("speech.js", "speeds.js", "scan.js", "flatselect.js"):
    c, b = get("/static/engine/" + f)
    ok("engine file is the Ebook Reader's: " + f, c == 200 and hashlib.sha256(b).digest() == hashlib.sha256(open(EBOOK + f, "rb").read()).digest())
for m, r in (("GET", "/api/voices"), ("GET", "/api/speechify/status"), ("GET", "/api/cro_voices"), ("GET", "/api/engines"), ("GET", "/api/langs"),
             ("GET", "/api/groq/status"), ("GET", "/api/offline/list"), ("GET", "/api/keys"), ("POST", "/api/say"), ("POST", "/api/export"), ("POST", "/api/download_one")):
    ok("old route gone: " + r, get(r, m)[0] == 404)
page_src = get("/")[1].decode()
old = re.findall(r"/api/(?:audio|bounds|say|voices|speechify|groq|preview\w*|cro_voices|export|offline|download_one|langs?|keys)\b|synth_unit|edge[-_]tts|setEngine\(|playSeq|ST\.vkey|spVkey", page_src)
ok("no old engine name in the page", not old, str(sorted(set(old))[:5]))

T = "The first sentence of this test is read aloud by the new engine, slowly and clearly. The second sentence follows it. The third sentence ends the test, and it is also a little longer than the second."
with sync_playwright() as p:
    b = p.chromium.launch(channel="chrome", headless=True, args=["--mute-audio", "--autoplay-policy=no-user-gesture-required"])
    pg = b.new_page(viewport={"width": 1280, "height": 860}); errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    clips = []; pg.on("response", lambda r: clips.append(r.status) if "/api/voice/clip/" in r.url else None)
    pg.goto(U); pg.wait_for_timeout(2500)
    if not pg.evaluate("!!window.MAV"): ok("the engine is in the page", False)
    else:
        saved = json.loads(get("/api/state")[1])
        pg.evaluate("ST.autoplay = false")
        pg.fill("#pasteBox", T); pg.click("#pasteRead"); pg.wait_for_timeout(1200)
        tid = pg.evaluate("ST.tid")
        clock = "MAV.player.currentTime"; word = "(()=>{const h=CSS.highlights.get('mantra-word');return h?[...h][0].toString():''})()"
        try:
            pg.click("#playBtn")
            pg.wait_for_function(clock + " > 0.3", timeout=45000)
            a, w1 = pg.evaluate(clock), pg.evaluate(word); pg.wait_for_timeout(900)
            z, w2 = pg.evaluate(clock), pg.evaluate(word)
            ok("sound: the audio clock runs", z > a, f"{a:.2f} -> {z:.2f} s, clip answers {clips[:3]}")
            ok("the lit word moves", w1 != w2 and bool(w2), f"{w1!r} -> {w2!r}")
            if PIC: pg.screenshot(path=PIC)
            r0 = pg.evaluate("MAV.player.playbackRate"); pg.click("#faster"); r1 = pg.evaluate("MAV.player.playbackRate")
            ok("speed changes", r1 > r0, f"{r0} -> {r1}"); pg.click("#slower")
            pg.wait_for_function("ST.idx >= 1", timeout=30000); ok("goes on to the next sentence by itself", True)
            pg.wait_for_function(clock + " > 0.2 && !MAV.player.paused", timeout=30000)
            pg.click("#playBtn"); pg.wait_for_timeout(200); a = pg.evaluate(clock); pg.wait_for_timeout(700)
            ok("stop stops", pg.evaluate("MAV.player.paused") and pg.evaluate(clock) - a < 0.02)
            pg.click("#playBtn"); pg.wait_for_timeout(500); ok("play goes on from there", pg.evaluate(clock) > a, f"{a:.2f} -> {pg.evaluate(clock):.2f}")
            pg.click("#playBtn"); i0 = pg.evaluate("ST.idx"); pg.click("#prevBtn"); pg.wait_for_timeout(1200)
            i1, kept = pg.evaluate("ST.idx"), [x.get("pos") for x in json.load(urllib.request.urlopen(U + "/api/library")) if x["id"] == tid]
            ok("one sentence back, place kept", i1 == i0 - 1 and kept == [i1], f"{i0} -> {i1}, saved {kept}")
        except Exception as e: ok("reading", False, str(e)[:200] + " | " + pg.evaluate("document.querySelector('#rstatus').textContent"))
        finally: get("/api/library/" + tid + "/delete", "POST")
        ok("no error in the page", not errs, str(errs[:2]))
    b.close()

if U.endswith(":8081"):
    was = json.load(open(BACKUP + "web_state.json")); now = json.loads(get("/api/state")[1])
    ok("his settings are as in the backup", all(now[k] == was[k] for k in now if k in was), str([k for k in now if k in was and now[k] != was[k]]))
    lost = []
    for m in (t := tarfile.open(BACKUP + "library-places.tar")).getmembers():
        try: n = json.load(open(HOME + "/.maread/library/" + m.name))
        except Exception: n = {}
        o = json.load(t.extractfile(m))
        if n.get("pos") != o.get("pos") or n.get("title") != o.get("title"): lost.append(m.name)
    ok("his texts and places are as in the backup", not lost, str(lost[:3]))
sys.exit(1 if bad else 0)
