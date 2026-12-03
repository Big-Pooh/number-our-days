#!/usr/bin/env python3
"""Smoke-check a (debug) web export in headless Chromium: boots, title, Enter opens shift 1, A stamps.

Usage: python3 -I tools/web_smoke.py build/web_debug   (called by tools/export_web.sh --smoke)
Any console line of type error fails it. Exit 77 = Chromium would not launch (SKIP).
Serves the folder on localhost only, never publishes. Screenshots go next to the build
(build/web_smoke_*.png, git-ignored). Exit 0 = OK, 1 = FAILED.
Cannot judge SOUND: headless Chromium has no ears. It only checks that no audio errors are logged.
"""
import functools
import http.server
import os
import sys
import threading

from playwright.sync_api import sync_playwright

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
            page.keyboard.press("a")  # stamp the first file
            page.wait_for_timeout(1500)
            stamped = page.screenshot(path=os.path.join(out_dir, "web_smoke_stamped.png"))
            if desk == intro or stamped == desk:
                problems.append("screen did not change after Begin shift / the first stamp")
            ctx = page.evaluate(
                "() => (typeof AudioContext !== 'undefined') ? 'AudioContext available' : 'no AudioContext'")
            browser.close()
    finally:
        server.shutdown()
    return _report(logs, problems, ctx, out_dir)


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
    print("WEB SMOKE OK: boots, title shows, Enter opens shift 1, first file stamped (screenshots in %s)" % out_dir)
    return 0


if __name__ == "__main__":
    sys.exit(main())
