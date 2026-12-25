#!/usr/bin/env python3
"""Smoke-check a (debug) web export in headless Chromium: boots, title, Enter opens shift 1, A stamps,
then key-plays (A / 1 / Enter) to the first shift whose prices beat (calibration "years") and hovers,
then clicks, a file's price: the heartbeat must start and finish with no console errors. The first
stamp sound must also play out with every frame pushed ("stamp done pushed N of N"). Then it key-plays
on to the ending card (Playtest #2 build check): the sky alone, the roll-call reveal to its end
("ending revealed"), T on the card (large text), and Enter starts a new run at shift 1.
It also checks the settings (the three switches by mouse, kept after a reload, M / R / T back) and the
drawn art under the CRT shader: a tower of the Glass city must stand out from the dome beside it on shift 1
and on the heartbeat shift, tower and wall window must change between the two; the lamp must flicker after the first look into the Glass.
That catches art that is missing or frozen, not art that is ugly: look at the screenshots for that.
The canvas has no DOM, so the game's debug web build prints "[smoke] ..." lines (scripts/ui/smoke_trace.gd)
and this script reads them from the console.

Usage: python3 -I tools/web_smoke.py build/web_debug   (called by tools/export_web.sh --smoke)
Any console line of type error fails it. Exit 77 = Chromium would not launch (SKIP).
Serves the folder on localhost only, never publishes. Screenshots go next to the build
(build/web_smoke_*.png, git-ignored). Exit 0 = OK, 1 = FAILED.
Cannot judge SOUND: headless Chromium has no ears. It only checks that no audio errors are logged.
"""
import base64
import functools
import http.server
import os
import re
import sys
import threading
import time

from playwright.sync_api import sync_playwright

SMOKE = "[smoke] "  # SmokeTrace.PREFIX
RE_SHIFT = re.compile(r"\[smoke\] shift (\d+) calibration (\w+) heartbeat (true|false)")
RE_FILE = re.compile(r"\[smoke\] file (\d+)/(\d+) slot (-?\d+) (-?\d+) (\d+) (\d+) viewport (\d+) (\d+)")
RE_PRICE = re.compile(r"\[smoke\] price bpm (\d+) beats (\d+) via (hover|click)")
RE_CLICK = re.compile(r"\[smoke\] price bpm (\d+) beats (\d+) via click")
RE_DONE = re.compile(r"\[smoke\] heartbeat done pushed (\d+) of (\d+) frames")
RE_STAMP = re.compile(r"\[smoke\] stamp done pushed (\d+) of (\d+) frames")
RE_ENDING = re.compile(r"\[smoke\] ending (\w+) dead (\d+) reveal ([\d.]+)")
RE_REVEALED = re.compile(r"\[smoke\] ending revealed")
RE_SETTINGS = re.compile(r"\[smoke\] settings muted (true|false) still (true|false) large (true|false)")
RE_PLACE = re.compile(r"\[smoke\] place (\w+) (-?\d+) (-?\d+) (\d+) (\d+) viewport (\d+) (\d+)")
RE_TIMER = re.compile(r"\[smoke\] timer (normal|x2|off)")
RE_AUTO = re.compile(r"\[smoke\] file (\d+) approved itself")
TIMER_KEY = "c"
TIMER_WAIT_S = 240  # shift 1 gives a file 60 s; software rendering below 10 frames a second burns slower (desk.FUSE_STEP_MAX)
SWITCHES = (("sound", "m"), ("motion", "r"), ("text", "t"))  # in the order of RE_SETTINGS
PLACES = ("sound", "motion", "text", "city", "window", "lamp")  # desk._trace_places
SAVE_S = 15  # give up waiting for settings.cfg to reach IndexedDB
# The text of user://settings.cfg as the browser has it stored ("" = not there yet).
SAVED_JS = """() => new Promise(done => {
  setTimeout(() => done(''), 3000);
  const open = indexedDB.open('/userfs');
  open.onerror = () => done('');
  open.onsuccess = () => {
    const db = open.result;
    const end = text => { db.close(); done(text); };
    if (!db.objectStoreNames.contains('FILE_DATA')) return end('');
    const walk = db.transaction(['FILE_DATA'], 'readonly').objectStore('FILE_DATA').openCursor();
    walk.onerror = () => end('');
    walk.onsuccess = () => {
      const c = walk.result;
      if (!c) return end('');
      if (String(c.key).endsWith('/settings.cfg') && c.value.contents) return end(new TextDecoder().decode(c.value.contents));
      c.continue();
    };
  };
})"""
# Two small patches of the Glass panel (fractions of it: x, y, w, h), low down where no words are: the fourth tower
# (glass_city.gd TOWERS[3], centre -0.10 * DOME_RX from the middle) and the dome right beside it.
CITY_TOWER = (0.446, 0.80, 0.02, 0.07)
CITY_DOME = (0.49, 0.80, 0.02, 0.07)
CITY_MIN = 4.0  # least difference in one colour channel (0..255) that counts as "drawn"
# Mean [r, g, b] of a PNG (base64), decoded by the browser itself: no image library needed.
MEAN_JS = """async b64 => {
  const img = new Image(); img.src = 'data:image/png;base64,' + b64; await img.decode();
  const c = document.createElement('canvas'); c.width = img.width; c.height = img.height;
  const g = c.getContext('2d'); g.drawImage(img, 0, 0);
  const d = g.getImageData(0, 0, c.width, c.height).data, sum = [0, 0, 0];
  for (let i = 0; i < d.length; i++) if (i % 4 < 3) sum[i % 4] += d[i];
  return sum.map(v => v / (d.length / 4));
}"""
LAMP_SHOTS = 250  # at most: one look wears the clock by a tenth, so dips are rare; stops at the first one
MAX_END_KEYS = 300  # shifts 5-7 after the heartbeat check: ~25 files x 3 keys + cards; room to spare
END_KEY_MS = 120  # same pace as the first leg: a stray Enter on the opening ending card skips the reveal, never starts over (12-09)
MAX_KEYS = 200  # shift 5 is reached after ~100 keys (26 files x 3 keys + cards), perhaps 130 with the last-file beats (B1.5c, estimate); room to spare
BAD = ("SCRIPT ERROR", "ERROR:", "Parse Error", "USER ERROR", "Uncaught", "RuntimeError")


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def main() -> int:
    root = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else "build/web")
    out_dir = os.path.dirname(root)
    handler = functools.partial(QuietHandler, directory=root)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    url = "http://127.0.0.1:%d/index.html" % server.server_address[1]
    logs: list[str] = []
    problems: list[str] = []
    try:
        with sync_playwright() as p:
            try:
                browser = p.chromium.launch(args=[
                    "--use-angle=swiftshader", "--enable-unsafe-swiftshader",
                    "--autoplay-policy=no-user-gesture-required"])
            except Exception as e:  # Playwright present but no Chromium: a skip, not a failure
                print("SKIP: headless Chromium did not launch: %s" % str(e).splitlines()[0])
                return 77
            page = browser.new_page(viewport={"width": 1280, "height": 720})
            page.on("console", lambda m: logs.append("%s: %s" % (m.type, m.text)))
            page.on("console", lambda m: problems.append("console error: %s" % m.text) if m.type == "error" else None)
            page.on("pageerror", lambda e: problems.append("pageerror: %s" % e))
            page.goto(url)
            if not _boot(page, problems):
                browser.close()
                raise SystemExit(_report(logs, problems, "n/a", out_dir))
            page.wait_for_timeout(3000)  # title fade-in
            title = page.screenshot(path=os.path.join(out_dir, "web_smoke_title.png"))
            settings = _settings_check(page, logs, problems, out_dir)  # reloads the page
            _set_timer(page, logs, problems, "off")  # the checks below take their time; _timer_check turns it on again
            page.mouse.click(640, 360)  # a user gesture, so the AudioContext may start
            page.keyboard.press("Enter")  # Begin
            page.wait_for_timeout(2500)
            intro = page.screenshot(path=os.path.join(out_dir, "web_smoke_intro.png"))
            if title == intro:
                problems.append("screen did not change after Enter (Begin)")
            page.keyboard.press("Enter")  # Begin shift
            page.wait_for_timeout(1500)
            desk = page.screenshot(path=os.path.join(out_dir, "web_smoke_desk.png"))
            if desk == intro:
                problems.append("screen did not change after Begin shift")
            places = _places(logs)
            art_before = _art_shots(page, places)
            desk = _look_into_glass(page, places, problems, out_dir, "first")  # what the stamp must change
            lamp = _lamp_check(page, places, problems)  # before any APPROVE: a commission steadies the lamp (B1.1a)
            stamp_at = len(logs)
            page.keyboard.press("a")  # stamp the first file
            # Wait for THIS stamp's sound to play out before any other key: the next stamp would cut it.
            _wait_for(page, logs, RE_STAMP, stamp_at, 5)
            page.wait_for_timeout(300)
            stamped = page.screenshot(path=os.path.join(out_dir, "web_smoke_stamped.png"))
            if stamped == desk:
                problems.append("screen did not change after the first stamp")
            ctx = page.evaluate(
                "() => (typeof AudioContext !== 'undefined') ? 'AudioContext available' : 'no AudioContext'")
            heart = _heartbeat_check(page, logs, problems, out_dir)
            stamp = _stamp_check(logs[stamp_at:], problems)
            art = _art_check(page, places, art_before, problems, out_dir) if heart.startswith("heartbeat: shift") else "art: not checked"
            ending = _ending_check(page, logs, problems, out_dir) if heart.startswith("heartbeat: shift") else "ending: not checked"
            timer = _timer_check(page, logs, problems, out_dir) if "Start over OK" in ending else "timer: not checked"
            browser.close()
    finally:
        server.shutdown()
    return _report(logs, problems, ctx + "; " + settings + "; " + heart + "; " + stamp + "; " + lamp + "; " + art + "; " + ending + "; " + timer, out_dir)


def _boot(page, problems: list) -> bool:
    """Waits for the engine. Godot's shell removes #status once it has started, or shows a notice on failure."""
    page.wait_for_function(
        "() => { const s = document.getElementById('status'); const n = document.getElementById('status-notice');"
        " return !s || (n && getComputedStyle(n).display === 'block'); }", timeout=90000)
    if page.evaluate("() => document.getElementById('status') !== null"):
        problems.append("engine failed to start: %s" % page.inner_text("#status-notice"))
        return False
    return True


def _places(logs: list) -> dict:
    """name -> (x, y, w, h, viewport w, viewport h) from the latest boot's place lines."""
    return {m.group(1): tuple(int(m.group(i)) for i in range(2, 8)) for m in _smoke_lines(logs, RE_PLACE)}


def _on_page(page, place: tuple) -> dict:
    """A traced place (canvas pixels) as a page rectangle."""
    x, y, w, h, vw, vh = place
    box = page.query_selector("canvas").bounding_box()
    kx, ky = box["width"] / max(vw, 1), box["height"] / max(vh, 1)
    return {"x": box["x"] + x * kx, "y": box["y"] + y * ky, "width": w * kx, "height": h * ky}


def _settings_check(page, logs: list, problems: list, out_dir: str) -> str:
    """On the start screen: all three settings start off, each switch turns its own one on (mouse), all three
    survive a page reload, and M / R / T turn them off again (so the rest of the smoke plays the defaults)."""
    def step(what: str, start: int, want: list) -> bool:
        m = _wait_for(page, logs, RE_SETTINGS, start, 5)
        got = [g == "true" for g in m.groups()] if m else None
        if got != want:
            problems.append("settings: %s: expected muted/still/large %s, got %s" % (what, want, got))
        return got == want

    want = [False, False, False]
    if not step("a fresh browser", 0, want):
        return "settings: FAILED"
    places = _places(logs)
    missing = [n for n in PLACES if n not in places]
    if missing:
        problems.append("settings: no place line for %s" % missing)
        return "settings: FAILED"
    for i, (name, _key) in enumerate(SWITCHES):
        start = len(logs)
        r = _on_page(page, places[name])
        page.mouse.click(r["x"] + r["width"] / 2, r["y"] + r["height"] / 2)
        want[i] = True
        if not step("clicking the %s switch" % name, start, want):
            return "settings: FAILED"
    # user:// reaches the browser's storage a moment after the save (seen: up to ~5 s on software rendering),
    # and a reload before that loses it. So wait for the stored file itself, not for a fixed time.
    saved_at = time.time()
    while page.evaluate(SAVED_JS).count("=true") != len(SWITCHES):
        if time.time() - saved_at > SAVE_S:
            problems.append("settings: the saved file never reached the browser's storage in %d s: %r"
                            % (SAVE_S, page.evaluate(SAVED_JS)))
            return "settings: FAILED"
        page.wait_for_timeout(100)
    lag = time.time() - saved_at
    start = len(logs)
    page.reload()
    if not _boot(page, problems) or not step("after a reload", start, want):
        return "settings: FAILED"
    page.wait_for_timeout(3000)  # title fade-in
    page.screenshot(path=os.path.join(out_dir, "web_smoke_settings.png"))
    for i, (name, key) in enumerate(SWITCHES):
        start = len(logs)
        page.keyboard.press(key)
        want[i] = False
        if not step("key %s" % key.upper(), start, want):
            return "settings: FAILED"
    return "settings: 3 switches, kept after a reload (stored after %.1f s), 3 keys OK" % lag


def _set_timer(page, logs: list, problems: list, want: str) -> bool:
    """Presses the file timer's key until it is set to `want` (normal, x2, off, round again)."""
    for _ in range(3):
        start = len(logs)
        page.keyboard.press(TIMER_KEY)
        m = _wait_for(page, logs, RE_TIMER, start, 5)
        if m and m.group(1) == want:
            return True
    problems.append("timer: key %s never set it to %s" % (TIMER_KEY.upper(), want))
    return False


def _timer_check(page, logs: list, problems: list, out_dir: str) -> str:
    """On the new run's shift 1 intro (after _ending_check): the first file, left alone, must approve itself."""
    if not _set_timer(page, logs, problems, "normal"):
        return "timer: FAILED"
    start = len(logs)
    page.keyboard.press("Enter")  # Begin shift
    if _wait_for(page, logs, RE_FILE, start, 10) is None:
        problems.append("timer: Enter did not begin the new run's shift 1")
        return "timer: FAILED"
    began = time.time()
    page.wait_for_timeout(5000)
    page.screenshot(path=os.path.join(out_dir, "web_smoke_fuse.png"))
    page.wait_for_timeout(52000)
    page.screenshot(path=os.path.join(out_dir, "web_smoke_fuse_short.png"))
    if any(RE_AUTO.search(line) for line in logs[start:]) and time.time() - began < 59:
        problems.append("timer: file 1 approved itself too early (before its 60 s)")
        return "timer: FAILED"
    m = _wait_for(page, logs, RE_AUTO, start, TIMER_WAIT_S)
    if m is None or m.group(1) != "1":
        problems.append("timer: file 1, left alone, never approved itself in %d s" % (time.time() - began))
        return "timer: FAILED"
    took = time.time() - began
    page.wait_for_timeout(1200)
    page.screenshot(path=os.path.join(out_dir, "web_smoke_fuse_out.png"))
    return "timer: file 1 approved itself after %.0f s" % took


def _patch(page, city: tuple, part: tuple) -> list:
    """Mean colour of one patch (fractions of the Glass panel) on screen now."""
    x, y, w, h, vw, vh = city
    clip = _on_page(page, (x + part[0] * w, y + part[1] * h, part[2] * w, part[3] * h, vw, vh))
    return page.evaluate(MEAN_JS, base64.b64encode(page.screenshot(clip=clip)).decode())


def _apart(a: list, b: list) -> float:
    return max(abs(p - q) for p, q in zip(a, b))


def _art_shots(page, places: dict) -> dict:
    """The drawn art now: {"tower": colour, "dome": colour, "window": png}; {} when a place is missing."""
    if "city" not in places or "window" not in places:
        return {}
    return {"tower": _patch(page, places["city"], CITY_TOWER), "dome": _patch(page, places["city"], CITY_DOME),
            "window": page.screenshot(clip=_on_page(page, places["window"]))}


def _look_into_glass(page, places: dict, problems: list, out_dir: str, name: str) -> bytes:
    """Presses G: the Glass panel must change (its words). Saves and returns the whole screen."""
    clip = _on_page(page, places["city"]) if "city" in places else None
    closed = page.screenshot(clip=clip)
    page.keyboard.press("g")
    page.wait_for_timeout(800)
    if page.screenshot(clip=clip) == closed:
        problems.append("glass (%s look): G did not change the Glass panel" % name)
    return page.screenshot(path=os.path.join(out_dir, "web_smoke_glass_%s.png" % name))


def _lamp_check(page, places: dict, problems: list) -> str:
    """Right after the first look into the Glass on shift 1 (it costs the clerk's clock) the lamp must show
    more than one light."""
    if "lamp" not in places:
        problems.append("lamp: no place line")
        return "lamp: not checked"
    lights = set()
    for shot in range(LAMP_SHOTS):
        lights.add(page.screenshot(clip=_on_page(page, places["lamp"])))
        if len(lights) > 1:
            return "lamp flickers (shot %d)" % (shot + 1)
        page.wait_for_timeout(60)
    problems.append("lamp: never flickered in %d shots after a look into the Glass" % LAMP_SHOTS)
    return "lamp: FAILED"


def _art_check(page, places: dict, before: dict, problems: list, out_dir: str) -> str:
    """On the heartbeat shift: the city is drawn (tower against dome) as it was on shift 1, tower and window
    have changed with the Planet score. Then opens the Glass for a screenshot of the greyed city behind its words."""
    after = _art_shots(page, places)
    if not before or not after:
        problems.append("art: no place line for the city or the window")
        return "art: not checked"
    bad = []
    drawn = [_apart(shot["tower"], shot["dome"]) for shot in (before, after)]
    if min(drawn) < CITY_MIN:
        bad.append("the Glass city is not drawn (tower against dome: %.1f on shift 1, %.1f later)" % tuple(drawn))
    if _apart(before["tower"], after["tower"]) < CITY_MIN:
        bad.append("the Glass city's tower did not change since shift 1")
    if before["window"] == after["window"]:
        bad.append("the window looks the same as on shift 1")
    problems.extend("art: " + b for b in bad)
    _look_into_glass(page, places, problems, out_dir, "later")
    if bad:
        return "art: FAILED"
    return "art: city drawn (%.0f, then %.0f apart) and changed, window changed" % (drawn[0], drawn[1])


def _stamp_check(logs: list, problems: list) -> str:
    """At least one stamp sound must play out with every frame pulled. main() waits for the first
    stamp's line before pressing anything else, so that stamp is the one expected to finish; the
    key-play stamps are mostly cut short by the next key (a cut stamp prints no line). A stamp that
    does not push every frame FAILS (unlike the heartbeat's WARNING): it is short and has 5 s."""
    done = [(int(m.group(1)), int(m.group(2))) for m in _smoke_lines(logs, RE_STAMP)]
    full = [d for d in done if d[0] == d[1] and d[1] > 0]
    if not full:
        problems.append("stamp sound: no stamp played out with every frame pushed (%d finished: %s)"
                        % (len(done), done[:5]))
        return "stamp: FAILED"
    return "stamp: %d of %d finished stamps pushed every frame" % (len(full), len(done))


def _smoke_lines(logs: list, pattern: re.Pattern, start: int = 0) -> list:
    return [m for m in (pattern.search(line) for line in logs[start:]) if m]


def _wait_for(page, logs: list, pattern: re.Pattern, start: int, seconds: float):
    """The first matching [smoke] line at or after logs[start], or None after `seconds`."""
    end = time.time() + seconds
    while time.time() < end:
        found = _smoke_lines(logs, pattern, start)
        if found:
            return found[0]
        page.wait_for_timeout(100)
    return None


def _heartbeat_check(page, logs: list, problems: list, out_dir: str) -> str:
    """Key-play to the first heartbeat shift, then hover and click a price. Returns a summary."""
    if not any(SMOKE in line for line in logs):
        problems.append("no [smoke] lines: is this a DEBUG web export with scripts/ui/smoke_trace.gd?")
    if not any(SMOKE + "own heart bpm " in line for line in logs):
        problems.append("the clerk's own heartbeat (scripts/ui/own_heart.gd) never started")
        return "heartbeat: not checked"
    # 1. A / 1 / Enter until a shift intro says its prices beat.
    keys = 0
    while True:
        beat_shifts = [m for m in _smoke_lines(logs, RE_SHIFT) if m.group(3) == "true"]
        if beat_shifts:
            day, level = beat_shifts[0].group(1), beat_shifts[0].group(2)
            shift_at = next(i for i, line in enumerate(logs) if beat_shifts[0].group(0) in line)
            break
        if keys >= MAX_KEYS:
            problems.append("key-play: no heartbeat shift after %d keys (last: %s)"
                            % (keys, [m.group(0) for m in _smoke_lines(logs, RE_SHIFT)][-1:]))
            return "heartbeat: not reached"
        page.keyboard.press(("a", "1", "Enter")[keys % 3])
        keys += 1
        page.wait_for_timeout(120)
    # 2. Begin the shift; the first file says where its card settles.
    # The intro line may have been logged late and the loop's own Enter may already have begun it.
    page.wait_for_timeout(300)
    if not _smoke_lines(logs, RE_FILE, shift_at):
        page.keyboard.press("Enter")
    f = _wait_for(page, logs, RE_FILE, shift_at, 5)
    if f is None:
        problems.append("heartbeat shift %s: Enter did not show its first file" % day)
        return "heartbeat: no file"
    page.wait_for_timeout(1200)  # slide-in
    sx, sy, sw, sh, vw, vh = (int(f.group(i)) for i in range(3, 9))
    box = page.query_selector("canvas").bounding_box()
    kx, ky = box["width"] / max(vw, 1), box["height"] / max(vh, 1)
    page.screenshot(path=os.path.join(out_dir, "web_smoke_heartbeat_desk.png"))
    # 3. Sweep the mouse over the file card until the price link reports a heartbeat (hover).
    start = len(logs)
    hit = None
    # One move per frame or so: Godot merges motion events that arrive within one frame. The price
    # is left-aligned ("Price: 3.0 Years (55 Comfort Credits)"), so the left 400 px of the card are enough.
    for y in range(sy + 8, sy + sh, 10):
        for x in range(sx + 8, sx + min(sw, 400), 32):
            page.mouse.move(box["x"] + x * kx, box["y"] + y * ky)
            page.wait_for_timeout(20)
        page.wait_for_timeout(40)
        found = _smoke_lines(logs, RE_PRICE, start)
        if found:
            hit = (found[0], y)
            break
    if hit is None:
        problems.append("heartbeat shift %s: hovering the file card never started a heartbeat" % day)
        return "heartbeat: hover did nothing"
    done = _wait_for(page, logs, RE_DONE, start, 8)
    if done is None:
        problems.append("heartbeat (hover) started but never finished")
        return "heartbeat: hover did not finish"
    pushed, total = int(done.group(1)), int(done.group(2))
    # 4. Find the link's x on that row (hover again, once the first heartbeat is over), let that
    #    heartbeat finish, then click without moving: meta_clicked must start one of its own.
    page.mouse.move(box["x"] + 2, box["y"] + 2)  # leave the link so the next hover re-enters it
    page.wait_for_timeout(200)
    row_y = box["y"] + hit[1] * ky
    link_x = None
    for x in range(sx + 8, sx + min(sw, 400), 12):
        start = len(logs)
        page.mouse.move(box["x"] + x * kx, row_y)
        page.wait_for_timeout(50)
        if _smoke_lines(logs, RE_PRICE, start):
            link_x = box["x"] + x * kx
            break
    if link_x is None or _wait_for(page, logs, RE_DONE, start, 8) is None:
        problems.append("heartbeat shift %s: could not find the price link on its row again" % day)
        return "heartbeat: link not found"
    start = len(logs)
    page.mouse.down()
    page.mouse.up()
    clicked = _wait_for(page, logs, RE_CLICK, start, 3)
    if clicked is None or _wait_for(page, logs, RE_DONE, start, 8) is None:
        problems.append("heartbeat shift %s: clicking the price did not play a heartbeat to the end" % day)
        return "heartbeat: click failed"
    page.screenshot(path=os.path.join(out_dir, "web_smoke_heartbeat_price.png"))
    note = "heartbeat: shift %s (%s), %s; hover + click OK, %d of %d frames pushed" % (
        day, level, hit[0].group(0)[len(SMOKE):], pushed, total)
    if pushed < total:
        note += " (WARNING: the audio server did not pull every frame; check with ears)"
    return note


def _ending_check(page, logs: list, problems: list, out_dir: str) -> str:
    """Key-play (A / 1 / Enter) from the heartbeat shift to the ending card, checking the log before every
    key so no Enter lands on the card while its sky is alone (that Enter would skip the reveal). Then: a
    screenshot of the sky alone, the reveal must reach "ending revealed" in time, the full card must look
    different from the sky alone, and Enter must start a new run (a "shift 1" intro line).
    Covers ONE ending path: A / 1 / Enter ends Model Employee or Rubber Stamp (by compliance, Honest
    fallbacks 12-09) with no dead unnamed names, so the
    per-name beats and Mira's flatline are not run here. A skipped reveal prints no "ending revealed"."""
    start = len(logs)
    keys = 0
    while not _smoke_lines(logs, RE_ENDING, start):
        if keys >= MAX_END_KEYS:
            problems.append("key-play: no ending card after %d more keys (last: %s)"
                            % (keys, [m.group(0) for m in _smoke_lines(logs, RE_SHIFT)][-1:]))
            return "ending: not reached"
        page.keyboard.press(("a", "1", "Enter")[keys % 3])
        keys += 1
        page.wait_for_timeout(END_KEY_MS)
    m = _smoke_lines(logs, RE_ENDING, start)[0]
    ending_at = next(i for i, line in enumerate(logs[start:], start) if m.group(0) in line)
    ending_id, dead, reveal = m.group(1), int(m.group(2)), float(m.group(3))
    page.wait_for_timeout(1500)  # the sky fades in (1 s) and holds alone (1.5 s)
    sky = page.screenshot(path=os.path.join(out_dir, "web_smoke_ending_sky.png"))
    if _wait_for(page, logs, RE_REVEALED, ending_at, reveal + 15) is None:
        problems.append("ending %s: the reveal never finished (expected ~%.1f s)" % (ending_id, reveal))
        return "ending: %s, reveal did not finish" % ending_id
    page.wait_for_timeout(1500)  # let the last fade settle (and the roll-up, if any, start)
    card = page.screenshot(path=os.path.join(out_dir, "web_smoke_ending.png"))
    # A coarse check (PNG bytes): it only catches a frozen canvas, not a missing word.
    if card == sky:
        problems.append("ending %s: the card looked the same before and after the reveal" % ending_id)
    # T on the card: the setting turns on and the card is laid out again. Then off, and Enter must still work.
    for want in ("true", "false"):
        text_at = len(logs)
        page.keyboard.press("t")
        m = _wait_for(page, logs, RE_SETTINGS, text_at, 5)
        if m is None or m.group(3) != want:
            problems.append("ending %s: T on the card did not set large text to %s" % (ending_id, want))
            return "ending: %s, T failed" % ending_id
        page.wait_for_timeout(2500)  # past the settings note (desk.NOTE_HOLD + NOTE_FADE), so only the card can differ
        if want == "true" and page.screenshot(path=os.path.join(out_dir, "web_smoke_ending_large.png")) == card:
            problems.append("ending %s: the card looked the same after T (large text)" % ending_id)
    restart_at = len(logs)
    page.keyboard.press("Enter")  # Start over
    again = _wait_for(page, logs, RE_SHIFT, restart_at, 5)
    if again is None or again.group(1) != "1":
        problems.append("ending %s: Enter after the reveal did not start a new run at shift 1" % ending_id)
        return "ending: %s, Start over failed" % ending_id
    return "ending: %s after %d more keys, %d dead name(s), reveal %.1f s, T and Start over OK" % (ending_id, keys, dead, reveal)


def _report(logs: list, problems: list, ctx: str, out_dir: str) -> int:
    for line in logs:
        if any(b in line for b in BAD):
            problems.append(line)
    print("web smoke: %d console lines; %s" % (len(logs), ctx))
    if problems:
        for p_ in problems[:20]:
            print("  " + p_)
        print("FAILED: web smoke check")
        return 1
    print("WEB SMOKE OK: boots, title shows, Enter opens shift 1, first file stamped, heartbeat price"
          " hovered and clicked, a stamp sound played out, played on to the ending card and its reveal, settings kept, art drawn (screenshots in %s). The heartbeat itself still needs human ears." % out_dir)
    return 0


if __name__ == "__main__":
    sys.exit(main())
