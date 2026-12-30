#!/usr/bin/env python3
"""Tap by visible text / screenshot helper for the emulator proof."""
import subprocess
import sys
import time
import xml.etree.ElementTree as ET


def dump():
    subprocess.run(
        ["adb", "shell", "uiautomator", "dump", "/sdcard/ui.xml"],
        capture_output=True,
    )
    out = subprocess.run(
        ["adb", "exec-out", "cat", "/sdcard/ui.xml"], capture_output=True
    ).stdout
    return out.decode("utf-8", "replace")


def tap_text(text, tries=12):
    for _ in range(tries):
        xml = dump()
        try:
            root = ET.fromstring(xml)
        except Exception:
            root = None
        if root is not None:
            for n in root.iter("node"):
                label = (n.get("text") or "") + " " + (n.get("content-desc") or "")
                if text.lower() in label.lower():
                    b = n.get("bounds", "").replace("][", ",").strip("[]").split(",")
                    if len(b) == 4:
                        x = (int(b[0]) + int(b[2])) // 2
                        y = (int(b[1]) + int(b[3])) // 2
                        print(f"TAP {text!r} at {x},{y} label={label.strip()!r}")
                        subprocess.run(["adb", "shell", "input", "tap", str(x), str(y)])
                        time.sleep(3)
                        return True
        time.sleep(2)
    print(f"TAP_MISS {text!r}")
    return False


def shot(name):
    subprocess.run(["adb", "shell", "screencap", "-p", f"/sdcard/{name}.png"])
    subprocess.run(["adb", "pull", f"/sdcard/{name}.png", f"{name}.png"],
                   capture_output=True)
    print(f"SHOT {name}")


def scroll_tap(text, direction="down", swipes=10):
    """Swipe (above the banner ad) until text is visible, then tap it."""
    for _ in range(swipes):
        if tap_text(text, tries=1):
            return True
        if direction == "down":
            subprocess.run(["adb", "shell", "input", "swipe", "700", "1400", "700", "500", "400"])
        else:
            subprocess.run(["adb", "shell", "input", "swipe", "700", "500", "700", "1400", "400"])
        time.sleep(2)
    print(f"SCROLLTAP_MISS {text!r}")
    return False


if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "tap":
        tap_text(sys.argv[2])
    elif cmd == "scrolltap":
        scroll_tap(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "down")
    elif cmd == "shot":
        shot(sys.argv[2])
    elif cmd == "dump":
        print(dump()[:8000])
