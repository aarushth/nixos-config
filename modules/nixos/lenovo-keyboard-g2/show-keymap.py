#!/usr/bin/env python3
"""Print the kernel's live scancode -> keycode table for the keyboard, so you
can confirm a mapping took effect.  Run with sudo."""
import fcntl, glob, os, struct, sys

SZ = 40
EVIOCGKEYCODE_V2 = (2 << 30) | (SZ << 16) | (0x45 << 8) | 0x04
BY_INDEX = 1

names = {}
for line in open("/usr/include/linux/input-event-codes.h"):
    parts = line.split()
    if len(parts) >= 3 and parts[0] == "#define" and parts[1].startswith("KEY_"):
        try:
            names[int(parts[2], 0)] = parts[1]
        except ValueError:
            pass


def find_node():
    for path in glob.glob("/sys/class/input/event*/device/name"):
        try:
            if "Consumer Control" in open(path).read():
                return "/dev/input/" + path.split("/")[4]
        except OSError:
            pass
    return None


node = sys.argv[1] if len(sys.argv) > 1 else find_node()
if not node:
    sys.exit("Consumer Control node not found -- is the receiver plugged in?")
try:
    fh = open(node, "rb")
except PermissionError:
    sys.exit(f"Need root to read {node}.  Re-run with sudo.")

print(f"{node}\n  {'scancode':<12}{'keycode':<8}name")
for idx in range(64):
    buf = bytearray(struct.pack("BBHI32s", BY_INDEX, 0, idx, 0, b""))
    try:
        fcntl.ioctl(fh, EVIOCGKEYCODE_V2, buf, True)
    except OSError:
        break
    _, ln, _, kc, sc = struct.unpack("BBHI32s", bytes(buf))
    scan = int.from_bytes(sc[:ln], "little")
    if scan >> 16 != 0x0C:            # consumer page only
        continue
    flag = "  <-- still unmapped" if kc == 240 else ""
    print(f"  0x{scan:06x}    {kc:<8}{names.get(kc, '?')}{flag}")
