#!/usr/bin/env python3
"""Smoke-check a (debug) web export in headless Chromium: boots, title, Enter opens shift 1, A stamps,
then key-plays (A / 1 / Enter) to the first shift whose prices beat (calibration "years") and hovers,
then clicks, a file's price: the heartbeat must start and finish with no console errors. The first
stamp sound must also play out with every frame pushed ("stamp done pushed N of N"). Then it key-plays
on to the ending card (Playtest #2 build check): the sky alone, the roll-call reveal to its end
("ending revealed"), and Enter starts a new run at shift 1.
The canvas has no DOM, so the game's debug web build prints "[smoke] ..." lines (scripts/ui/smoke_trace.gd)
and this script reads them from the console.

Usage: python3 -I tools/web_smoke.py build/web_debug   (called by tools/export_web.sh --smoke)
Any console line of type error fails it. Exit 77 = Chromium would not launch (SKIP).
Serves the folder on localhost only, never publishes. Screenshots go next to the build
(build/web_smoke_*.png, git-ignored). Exit 0 = OK, 1 = FAILED.
Cannot judge SOUND: headless Chromium has no ears. It only checks that no audio errors are logged.
"""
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
MAX_END_KEYS = 300  # shifts 5-7 after the heartbeat check: ~25 files x 3 keys + cards; room to spare
END_KEY_MS = 120  # same pace as the first leg: a stray Enter on the opening ending card skips the reveal, never starts over (12-09)
MAX_KEYS = 200  # shift 5 is reached after ~100 keys (26 files x 3 keys + cards); room to spare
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
            # Godot's shell removes #status once the engine has started, or shows a notice on failure.
            page.wait_for_function(
                "() => { const s = document.getElementById('status'); const n = document.getElementById('status-notice');"
                " return !s || (n && getComputedStyle(n).display === 'block'); }", timeout=90000)
            if page.evaluate("() => document.getElementById('status') !== null"):
                problems.append("engine failed to start: %s" % page.inner_text("#status-notice"))
                browser.close()
                raise SystemExit(_report(logs, problems, "n/a", out_dir))
            page.wait_for_timeout(3000)  # title fade-in
            title = page.screenshot(path=os.path.join(out_dir, "web_smoke_title.png"))
            page.mouse.click(640, 360)  # a user gesture, so the AudioContext may start
            page.keyboard.press("Enter")  # Begin
            page.wait_for_timeout(2500)
            intro = page.screenshot(path=os.path.join(out_dir, "web_smoke_intro.png"))
            if title == intro:
                problems.append("screen did not change after Enter (Begin)")
            page.keyboard.press("Enter")  # Begin shift
            page.wait_for_timeout(1500)
            desk = page.screenshot(path=os.path.join(out_dir, "web_smoke_desk.png"))
            stamp_at = len(logs)
            page.keyboard.press("a")  # stamp the first file
            # Wait for THIS stamp's sound to play out before any other key: the next stamp would cut it.
            _wait_for(page, logs, RE_STAMP, stamp_at, 5)
            page.wait_for_timeout(300)
            stamped = page.screenshot(path=os.path.join(out_dir, "web_smoke_stamped.png"))
            if desk == intro or stamped == desk:
                problems.append("screen did not change after Begin shift / the first stamp")
            ctx = page.evaluate(
                "() => (typeof AudioContext !== 'undefined') ? 'AudioContext available' : 'no AudioContext'")
            heart = _heartbeat_check(page, logs, problems, out_dir)
            stamp = _stamp_check(logs[stamp_at:], problems)
            ending = _ending_check(page, logs, problems, out_dir) if heart.startswith("heartbeat: shift") else "ending: not checked"
            browser.close()
    finally:
        server.shutdown()
    return _report(logs, problems, ctx + "; " + heart + "; " + stamp + "; " + ending, out_dir)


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
    restart_at = len(logs)
    page.keyboard.press("Enter")  # Start over
    again = _wait_for(page, logs, RE_SHIFT, restart_at, 5)
    if again is None or again.group(1) != "1":
        problems.append("ending %s: Enter after the reveal did not start a new run at shift 1" % ending_id)
        return "ending: %s, Start over failed" % ending_id
    return "ending: %s after %d more keys, %d dead name(s), reveal %.1f s, Start over OK" % (ending_id, keys, dead, reveal)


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
          " hovered and clicked, a stamp sound played out, played on to the ending card and its reveal (screenshots in %s). The heartbeat itself still needs human ears." % out_dir)
    return 0


if __name__ == "__main__":
    sys.exit(main())
