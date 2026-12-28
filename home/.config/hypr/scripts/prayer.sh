#!/usr/bin/python3
#!/usr/bin/env python3
"""Waybar prayer-time module (Aladhan API, cached per day).

Prints one JSON object: next prayer + time, countdown in the tooltip.
Defaults: Bandung, Kemenag RI (method 20), Shafi'i (school 0).
Override with ~/.config/prayer.conf (KEY=value lines: LAT, LON, METHOD, SCHOOL).
"""
import datetime as dt
import json
import os
import urllib.request

CONF = os.path.expanduser("~/.config/prayer.conf")
CACHE = os.path.expanduser("~/.cache/prayer")
cfg = {"LAT": "-6.9203", "LON": "107.6233", "METHOD": "20", "SCHOOL": "0"}
if os.path.isfile(CONF):
    for line in open(CONF):
        if "=" in line and not line.lstrip().startswith("#"):
            k, v = line.split("=", 1)
            cfg[k.strip().upper()] = v.strip()

ORDER = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]
NAMES = {"Fajr": "Fajr", "Dhuhr": "Dhuhr", "Asr": "Asr", "Maghrib": "Maghrib", "Isha": "Isha"}


def timings(day):
    os.makedirs(CACHE, exist_ok=True)
    path = os.path.join(CACHE, f"{day:%Y-%m-%d}.json")
    if os.path.isfile(path):
        return json.load(open(path))
    url = (f"https://api.aladhan.com/v1/timings/{day:%d-%m-%Y}?latitude={cfg['LAT']}"
           f"&longitude={cfg['LON']}&method={cfg['METHOD']}&school={cfg['SCHOOL']}")
    with urllib.request.urlopen(url, timeout=8) as r:
        data = json.load(r)["data"]["timings"]
    out = {k: data[k][:5] for k in ORDER}
    json.dump(out, open(path, "w"))
    return out


def at(day, hhmm):
    h, m = map(int, hhmm.split(":"))
    return dt.datetime.combine(day, dt.time(h, m))


try:
    now = dt.datetime.now()
    today = now.date()
    t = timings(today)
    upcoming = [(n, at(today, t[n])) for n in ORDER if at(today, t[n]) > now]
    if not upcoming:  # after Isha: next is tomorrow's Fajr
        tm = today + dt.timedelta(days=1)
        upcoming = [("Fajr", at(tm, timings(tm)["Fajr"]))]
    name, when = upcoming[0]
    left = int((when - now).total_seconds() // 60)
    cd = f"{left // 60}h {left % 60}m" if left >= 60 else f"{left}m"
    tip = "\n".join(f"{'▶ ' if n == name else '  '}{NAMES[n]:<8}{t.get(n, '--:--')}" for n in ORDER)
    cls = "soon" if left <= 15 else "normal"
    print(json.dumps({"text": f"󰥹  {NAMES[name]} {when:%H:%M}", "tooltip": f"{tip}\n\n{cd} left", "class": cls}))
except Exception:
    print(json.dumps({"text": "󰥹  --:--", "tooltip": "Prayer times unavailable (offline?)", "class": "off"}))
