"""Installs the release build on the emulator and works with it like a rep would, offline.

    try-release.py <apk> <the office's output> <the office's database>

First the demo company: a sale and a collection in airplane mode. Then a rep who signs
in to a real office, sells and collects in airplane mode, has the app killed, and gets
the connection back. The office must end up with exactly those two receipts.
"""
import re, sqlite3, subprocess, sys, time
import xml.etree.ElementTree as ET

APP = "io.github.abdelrahmanzaher74.laffa"
apk, office_log, office_db = sys.argv[1:]


def adb(*args, check=True, binary=False):
    done = subprocess.run(["adb", *args], capture_output=True, timeout=120)
    if check and done.returncode:
        raise SystemExit(f"adb {' '.join(args[:4])} failed: {done.stdout}{done.stderr}")
    return done.stdout if binary else done.stdout.decode(errors="replace")


def nodes():
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml", check=False)
    text = adb("exec-out", "cat", "/sdcard/ui.xml", check=False)
    adb("shell", "rm", "-f", "/sdcard/ui.xml", check=False)
    try:
        return [n.attrib for n in ET.fromstring(text).iter("node")]
    except ET.ParseError:
        return []  # the screen was still moving


def words(node):
    return f"{node['text']} {node['content-desc']}".replace("\u2212", "-")


def shoot(name):
    with open(f"phone/{name}.png", "wb") as file:
        file.write(adb("exec-out", "screencap", "-p", binary=True))


def touch(node):
    left, top, right, bottom = map(int, re.findall(r"\d+", node["bounds"]))
    adb("shell", "input", "tap", str((left + right) // 2), str((top + bottom) // 2))
    time.sleep(1)


def wait(text, seconds=60, last=False):
    end = time.time() + seconds
    seen = []
    while time.time() < end:
        seen = nodes()
        # A slow emulator may ask this about its own screen. About our app it would be a failure
        if any("System UI isn't responding" in words(n) for n in seen):
            touch(next(n for n in seen if words(n).strip() == "Wait"))
            continue
        found = [n for n in seen if text in words(n)]
        if found:
            print("saw:", text, flush=True)
            return found[-1] if last else found[0]
        time.sleep(1)
    shoot("failed")
    raise SystemExit(f"never saw {text!r}. On the screen: {[words(n) for n in seen if words(n).strip()]}")


def tap(text, **how):
    touch(wait(text, **how))


def press(keys):
    for key in keys:
        for _ in range(10):
            exact = [n for n in nodes() if words(n).strip() == key]
            if exact:
                break
            time.sleep(1)
        else:
            raise SystemExit(f"no key {key!r} on the keypad")
        touch(exact[0])
    tap("OK")


def fill(number, text):
    field = [n for n in nodes() if n["class"] == "android.widget.EditText"][number]
    touch(field)
    adb("shell", "input", "text", text)
    if "mInputShown=true" in adb("shell", "dumpsys", "input_method"):
        adb("shell", "input", "keyevent", "4")  # closes the keyboard
        time.sleep(1)


def online():
    return subprocess.run(["adb", "shell", "ping", "-c", "1", "-W", "2", "10.0.2.2"], capture_output=True).returncode == 0


def airplane(on):
    """Airplane mode, and proof that it works."""
    done = subprocess.run(
        ["adb", "shell", "cmd", "connectivity", "airplane-mode", "enable" if on else "disable"], capture_output=True, text=True
    )
    if done.returncode or "Unknown" in done.stdout + done.stderr or "No shell command" in done.stdout + done.stderr:
        # Android 8 has no such command. The setting, its announcement and the radios do the same,
        # and the loop below makes sure that it worked
        adb("root", check=False)
        adb("wait-for-device")
        adb("shell", "settings", "put", "global", "airplane_mode_on", "1" if on else "0")
        adb("shell", "am", "broadcast", "-a", "android.intent.action.AIRPLANE_MODE", "--ez", "state", str(on).lower(), check=False)
        for radio in ("wifi", "data"):
            adb("shell", "svc", radio, "disable" if on else "enable", check=False)
    end = time.time() + 90
    while time.time() < end:
        if online() != on:
            assert adb("shell", "settings", "get", "global", "airplane_mode_on").strip() == ("1" if on else "0")
            print("airplane mode is", "on" if on else "off", flush=True)
            return
        time.sleep(2)
    raise SystemExit(f"airplane mode did not turn {'on' if on else 'off'}")


def start():
    adb("shell", "am", "start", "-W", "-n", f"{APP}/.MainActivity")


def sell_and_collect():
    """Two cartons of sugar on account, 700 pounds, then 200 pounds in cash."""
    tap("Sell")
    tap("Add Sugar 1 kg")
    tap("Add Sugar 1 kg")
    tap("Continue")
    tap("On account")
    wait("700.00 pounds")
    tap("Save the receipt")
    wait("This is not a tax invoice")
    wait("Not sent yet")
    shoot("receipt")
    tap("Done")
    tap("El Nour Supermarket")
    wait("2,540.50 pounds")
    tap("Collect")
    press("200")
    tap("I have the cash")
    wait("2,340.50 pounds")
    tap("Done")
    wait("2 receipts not sent yet")


adb("uninstall", APP, check=False)
adb("install", apk)
adb("logcat", "-c", check=False)

print("--- the demo company, in airplane mode", flush=True)
airplane(True)
start()
tap("English")
shoot("welcome")
tap("Try it with a demo company")
wait("Today's route")
sell_and_collect()
shoot("offline")
tap("Settings")
tap("Leave the demo")
wait("Try it with a demo company")

print("--- a real office", flush=True)
airplane(False)
code = re.search(r"Sign-in code for Karim: (\d{8})", open(office_log).read())[1]
tap("I have a code from the office")
fill(0, "10.0.2.2:8080")
fill(1, code)
tap("Sign in", last=True)
wait("Today's route")
airplane(True)
sell_and_collect()

# The battery died. Everything must still be there
adb("shell", "am", "force-stop", APP)
start()
wait("2 receipts not sent yet")
records = lambda: sqlite3.connect(f"file:{office_db}?mode=ro", uri=True).execute(
    "SELECT kind, total, sheet FROM docs ORDER BY sheet"
).fetchall()
assert records() == [], records()

airplane(False)
wait("The office has everything", seconds=180)
shoot("sent")
assert records() == [("sale", 70000, 1), ("collection", 20000, 2)], records()

if f"Process: {APP}" in adb("logcat", "-d", "-s", "AndroidRuntime:E", check=False):
    raise SystemExit("the app crashed")
print("The release build sells and collects offline, and the office has it all, once.")
