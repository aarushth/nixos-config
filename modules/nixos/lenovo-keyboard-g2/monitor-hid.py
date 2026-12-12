#!/usr/bin/env python3
"""Watch every HID interface of the Lenovo Essential Wireless Keyboard G2 at
once and decode what each key actually sends.  Diagnostic tool -- changes
nothing.  Run with sudo."""
import glob, os, select, sys

VID, PID = 0x1A81, 0x1026

USAGES = [  # consumer report 0x02, descriptor order
    0x00E2, 0x00EA, 0x00E9, 0xFF11, 0x00CD, 0x00B7, 0x00B6, 0x00B5,
    0xFF26, 0xFF27, 0xFF21, 0xFF25, 0x00EC, 0x00EB, 0x0223, 0x018A,
    0x00F8, 0x0192, 0x0221, 0x00FB, 0x00FC, 0x00FD, 0x00FE, 0x00FF,
]
NATIVE = {
    0x00E2: "Mute", 0x00EA: "Volume down", 0x00E9: "Volume up",
    0x00CD: "Play/Pause", 0x00B7: "Stop", 0x00B6: "Prev track",
    0x00B5: "Next track", 0x0223: "Browser home", 0x018A: "Mail",
    0x0192: "Calculator", 0x0221: "Search",
}
# HID keyboard page 0x07 usages we care about naming
KB = {0x29: "Esc", 0x2B: "Tab", 0x39: "CapsLock", 0x4C: "Delete"}
for i in range(0x1E, 0x28):
    KB[i] = "1234567890"[i - 0x1E]
for i in range(0x04, 0x1E):
    KB[i] = "abcdefghijklmnopqrstuvwxyz"[i - 0x04]
for i in range(12):
    KB[0x3A + i] = f"F{i + 1}"
for i in range(12):
    KB[0x68 + i] = f"F{i + 13}"
MODS = ["LCtrl", "LShift", "LAlt", "LGui", "RCtrl", "RShift", "RAlt", "RGui"]


def interfaces():
    found = []
    for path in sorted(glob.glob("/sys/class/hidraw/hidraw*")):
        try:
            uevent = open(os.path.join(path, "device", "uevent")).read()
        except OSError:
            continue
        ids = phys = None
        for line in uevent.splitlines():
            if line.startswith("HID_ID="):
                f = line.split("=", 1)[1].split(":")
                if len(f) == 3:
                    try:
                        ids = (int(f[1], 16), int(f[2], 16))
                    except ValueError:
                        pass
            elif line.startswith("HID_PHYS="):
                phys = line.split("=", 1)[1]
        if ids == (VID, PID):
            found.append(("/dev/" + os.path.basename(path), phys or "?"))
    return found


def decode(node, data):
    b = data
    # Consumer control, report ID 2
    if b[0] == 0x02 and len(b) >= 4:
        bits = int.from_bytes(b[1:4], "little")
        if bits == 0:
            return "consumer: release"
        hits = []
        for i in range(24):
            if bits >> i & 1:
                u = USAGES[i]
                sc = 0x0C0000 | u
                hits.append(f"usage 0x{u:04X} scancode 0x{sc:06x} "
                            + (f"[{NATIVE[u]}, works natively]" if u in NATIVE
                               else "[VENDOR - needs mapping]"))
        return "consumer: " + "; ".join(hits)
    # Boot keyboard: [mods][resv][6 keycodes], no report ID
    if len(b) == 8 and b[1] == 0:
        mods = [MODS[i] for i in range(8) if b[0] >> i & 1]
        keys = [KB.get(k, f"usage 0x{k:02X}") for k in b[2:8] if k]
        if not mods and not keys:
            return "keyboard: all released"
        return "keyboard: " + " + ".join(mods + keys) + "   (standard key)"
    if b[0] == 0x01:
        return None                      # mouse movement -- ignore
    return f"report ID 0x{b[0]:02X}: " + " ".join(f"{x:02x}" for x in b)


def main():
    devs = interfaces()
    if not devs:
        sys.exit("Keyboard not found -- is the receiver plugged in?")
    handles = {}
    for node, phys in devs:
        try:
            handles[open(node, "rb", buffering=0)] = node
            print(f"watching {node}  ({phys})")
        except PermissionError:
            sys.exit(f"Need root.  Re-run with:  sudo {sys.argv[0]}")
    print("\nPress the keys that don't work -- try them plain AND with Fn held.")
    print("Ctrl-C when done.\n")
    while True:
        ready, _, _ = select.select(list(handles), [], [])
        for fh in ready:
            data = fh.read(64)
            if not data:
                continue
            out = decode(handles[fh], data)
            if out:
                print(f"  {handles[fh]}  {' '.join(f'{x:02x}' for x in data[:8])}"
                      f"{'...' if len(data) > 8 else ''}")
                print(f"      -> {out}")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\nDone.")
