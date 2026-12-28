#!/usr/bin/python3
"""Circular status modules for Waybar.

Usage: ring.py cpu|ram|temp|disk|bat|vol
Prints one JSON object: a ring glyph that fills with the percentage, CSS classes
(warning / critical / charging / muted / boost) and a detailed tooltip.
"""
import glob
import json
import os
import shutil
import subprocess
import sys
import time

# Material Design Icons "circle-slice-1..8" fill the circle in 12.5% steps.
EMPTY = "\U000F0766"  # circle-outline
SLICES = [chr(0xF0A9E + i) for i in range(8)]
MUTE = "\U000F075F"  # volume-off


def ring(pct):
    n = round(max(0, min(100, pct)) / 100 * 8)
    return EMPTY if n == 0 else SLICES[n - 1]


def level(pct, warn=75, crit=90):
    return ["critical"] if pct >= crit else ["warning"] if pct >= warn else []


IMAGE = len(sys.argv) > 2 and sys.argv[2] == "image"
RESULT = {}


def out(pct, tip, classes=None, glyph=None):
    r = {"text": glyph or ring(pct), "percentage": int(pct), "class": classes or [], "tooltip": tip}
    if IMAGE:
        RESULT.update(r)
    else:
        print(json.dumps(r, ensure_ascii=False))


# ---- image mode: an SVG ring (fills with the percentage) with an icon inside, shown by Waybar's image module
ICONS = {"cpu": 0xF0EE0, "ram": 0xF035B, "temp": 0xF050F, "disk": 0xF02CA}  # chip, memory, thermometer, harddisk
BASE = {"cpu": "CYAN", "ram": "PURPLE", "temp": "ORANGE", "disk": "BLUE"}


def palette():
    pal = {}
    try:
        for tok in open(os.path.expanduser("~/.config/theme/current/palette.sh")).read().split():
            if "=" in tok and not tok.startswith("#"):
                k, v = tok.split("=", 1)
                pal[k] = "#" + v
    except OSError:
        pass
    return pal


def svg_ring(metric):
    pal = palette()
    pct = max(0, min(100, RESULT["percentage"]))
    cls = RESULT["class"]
    color = pal.get("RED", "#ff5f6d") if "critical" in cls else pal.get("ORANGE", "#e8814a") if "warning" in cls else pal.get(BASE[metric], "#b5c4ff")
    track, fg = pal.get("SURFACE2", "#444444"), pal.get("FG", "#e8e2e2")
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="30" height="30" viewBox="0 0 30 30">'
           f'<circle cx="15" cy="15" r="12" fill="none" stroke="{track}" stroke-width="3"/>'
           f'<circle cx="15" cy="15" r="12" fill="none" stroke="{color}" stroke-width="3" stroke-linecap="round" '
           f'pathLength="100" stroke-dasharray="{pct} 100" transform="rotate(-90 15 15)"/>'
           f'<text x="15" y="20" text-anchor="middle" font-family="JetBrainsMono Nerd Font Mono, JetBrainsMono Nerd Font" '
           f'font-size="14" fill="{color}">&#x{ICONS[metric]:X};</text></svg>')
    d = os.path.expanduser("~/.cache/waybar-rings")
    os.makedirs(d, exist_ok=True)
    path = f"{d}/{metric}-{pct}-{color.lstrip('#')}.svg"
    if not os.path.exists(path):
        for old in glob.glob(f"{d}/{metric}-*.svg"):
            os.remove(old)
        open(path, "w").write(svg)
    tip = RESULT["tooltip"].replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\n", "&#10;")
    print(path)
    print(tip)


def run(*cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=3).stdout
    except Exception:
        return ""


def top(sort, n=3):
    lines = run("ps", "-eo", "comm,pcpu,pmem", f"--sort=-{sort}").splitlines()[1:n + 1]
    rows = []
    for l in lines:
        p = l.rsplit(None, 2)
        if len(p) == 3:
            rows.append(f"  {p[0][:16]:<16} {p[1]:>5}% cpu  {p[2]:>5}% ram")
    return "\n".join(rows)


def cpu():
    def snap():
        v = list(map(int, open("/proc/stat").readline().split()[1:]))
        return sum(v), v[3] + v[4]
    t1, i1 = snap(); time.sleep(0.25); t2, i2 = snap()
    pct = 100 * (1 - (i2 - i1) / max(1, t2 - t1))
    freqs = [int(open(f).read()) / 1000 for f in glob.glob("/sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq")]
    l1, l5, l15 = os.getloadavg()
    tip = (f"CPU  {pct:.0f}%\n"
           f"Frequency  {sum(freqs) / len(freqs) / 1000:.2f} GHz (average of {len(freqs)} threads)\n" if freqs else f"CPU  {pct:.0f}%\n")
    tip += f"Load  {l1:.2f}  {l5:.2f}  {l15:.2f}\n\nTop processes\n{top('pcpu')}"
    out(pct, tip, level(pct))


def ram():
    m = {l.split(":")[0]: int(l.split()[1]) for l in open("/proc/meminfo")}
    total, avail = m["MemTotal"], m["MemAvailable"]
    used = total - avail
    pct = 100 * used / total
    sw_t, sw_f = m.get("SwapTotal", 0), m.get("SwapFree", 0)
    g = lambda kb: kb / 1024 / 1024
    tip = (f"RAM  {pct:.0f}%\nUsed  {g(used):.1f} / {g(total):.1f} GiB\nAvailable  {g(avail):.1f} GiB\n"
           f"Cache  {g(m.get('Cached', 0)):.1f} GiB\nSwap  {g(sw_t - sw_f):.1f} / {g(sw_t):.1f} GiB\n\n"
           f"Top processes\n{top('pmem')}")
    out(pct, tip, level(pct, 80, 92))


def temp():
    lines, cpu_t = [], None
    for h in sorted(glob.glob("/sys/class/hwmon/hwmon*")):
        try:
            name = open(h + "/name").read().strip()
        except OSError:
            continue
        if name not in ("k10temp", "coretemp", "nvme", "amdgpu", "acpitz"):
            continue
        for f in sorted(glob.glob(h + "/temp*_input")):
            try:
                v = int(open(f).read()) / 1000
            except (OSError, ValueError):
                continue
            lab = f.replace("_input", "_label")
            label = open(lab).read().strip() if os.path.exists(lab) else os.path.basename(f)[:5]
            lines.append(f"{name} {label}  {v:.0f}°C")
            if name in ("k10temp", "coretemp") and cpu_t is None:
                cpu_t = v
    t = cpu_t if cpu_t is not None else 0
    pct = (t - 30) / 60 * 100  # 30 °C = empty ring, 90 °C = full
    tip = f"CPU temperature  {t:.0f}°C\n\n" + "\n".join(lines)
    out(pct, tip, level(t, 75, 85))


def disk():
    seen, rows, root = set(), [], None
    for l in open("/proc/mounts"):
        dev, mp, fs = l.split()[:3]
        if fs not in ("ext4", "btrfs", "xfs", "f2fs", "ntfs3", "exfat", "vfat") or dev in seen:
            continue
        seen.add(dev)
        u = shutil.disk_usage(mp)
        p = 100 * u.used / u.total
        if mp == "/":
            root = p
        rows.append(f"{mp:<10} {p:>3.0f}%  {u.used / 1e9:.0f} / {u.total / 1e9:.0f} GB  (free {u.free / 1e9:.0f} GB)")
    root = root if root is not None else 0
    out(root, "Storage\n" + "\n".join(rows), level(root, 80, 92))


def bat():
    paths = glob.glob("/sys/class/power_supply/BAT*")
    if not paths:
        print(json.dumps({"text": "", "tooltip": ""})); return
    b = paths[0]
    def rd(n, d=None):
        try:
            return open(f"{b}/{n}").read().strip()
        except OSError:  # file missing, or the driver does not provide it (ENODEV)
            return d
    cap = int(rd("capacity", 0)); st = rd("status", "Unknown")
    p_uw = int(rd("power_now", 0) or 0)
    if p_uw == 0 and rd("current_now") and rd("voltage_now"):
        p_uw = int(rd("current_now")) * int(rd("voltage_now")) // 1_000_000
    e_now = int(rd("energy_now", 0) or 0); e_full = int(rd("energy_full", 0) or 0); e_des = int(rd("energy_full_design", 0) or 0)
    eta = ""
    if p_uw > 0 and e_now:
        h = (e_now / p_uw) if st == "Discharging" else ((e_full - e_now) / p_uw if st == "Charging" else 0)
        if h:
            eta = f"\n{'Remaining' if st == 'Discharging' else 'Full in'}  {int(h)}h {int(h * 60) % 60}m"
    tip = f"Battery  {cap}%  ({st})"
    if p_uw > 0:  # some batteries do not report power draw
        tip += f"\nPower  {p_uw / 1e6:.1f} W{eta}"
    if e_full and e_des:
        tip += f"\nHealth  {100 * e_full / e_des:.0f}%"
    if rd("cycle_count"):
        tip += f"\nCycles  {rd('cycle_count')}"
    classes = []
    if st == "Charging":
        classes.append("charging")
    elif cap <= 12:
        classes.append("critical")
    elif cap <= 25:
        classes.append("warning")
    # Icons only (Nerd Font): battery level icon, plus a bolt while charging or a plug when full.
    idx = min(9, max(0, (cap - 1) // 10))
    if st == "Charging":
        icon = chr([0xF089C, 0xF0086, 0xF0087, 0xF0088, 0xF089D, 0xF0089, 0xF089E, 0xF008A, 0xF008B, 0xF0085][idx]) + " \U000F140B"
    elif st == "Full" or (cap >= 100 and st != "Discharging"):
        icon = chr(0xF0079) + " \U000F06A5"  # battery + power-plug
    else:
        icon = chr([0xF007A, 0xF007B, 0xF007C, 0xF007D, 0xF007E, 0xF007F, 0xF0080, 0xF0081, 0xF0082, 0xF0079][idx])
        if st != "Discharging":
            icon += " \U000F06A5"
    out(cap, tip, classes, glyph=f"{icon} {cap}%")


def vol():
    def get(t):
        o = run("wpctl", "get-volume", t).split()
        return (float(o[1]) * 100 if len(o) > 1 else 0.0), "[MUTED]" in o
    v, muted = get("@DEFAULT_AUDIO_SINK@")
    mic, mic_muted = get("@DEFAULT_AUDIO_SOURCE@")
    desc = ""
    for l in run("wpctl", "inspect", "@DEFAULT_AUDIO_SINK@").splitlines():
        if "node.description" in l:
            desc = l.split("=", 1)[1].strip().strip('"')
    tip = (f"Volume  {v:.0f}%{'  (muted)' if muted else ''}\nDevice  {desc or '-'}\n"
           f"Microphone  {mic:.0f}%{'  (muted)' if mic_muted else ''}\n\n"
           f"Scroll: change volume (max 150%)\nLeft click: pavucontrol\nRight click: mute")
    classes = ["muted"] if muted else ["boost"] if v > 100 else []
    icon = MUTE if muted else chr(0xF057F if v < 34 else 0xF0580 if v < 67 else 0xF057E)  # speaker low / medium / high
    out(min(100, v), tip, classes, glyph=f"{icon} {v:.0f}%")


METRICS = {"cpu": cpu, "ram": ram, "temp": temp, "disk": disk, "bat": bat, "vol": vol}
name = sys.argv[1] if len(sys.argv) > 1 else ""
if name not in METRICS:
    sys.exit("usage: ring.py cpu|ram|temp|disk|bat|vol [image]")
METRICS[name]()
if IMAGE:
    svg_ring(name)
