#!/usr/bin/env python3
"""Set the Fn-Lock / media-key mode on the Lenovo Essential Wireless Keyboard G2.

The keyboard powers up with F1-F12 as the primary top-row function and stays
that way until a host tells it otherwise.  The bundled Windows app does that by
sending an 8-byte HID feature report (report ID 0x06) via HidD_SetFeature:

    06 CE <fnlock> <enable> 00 00 00 00

    byte 2  <fnlock>  0 or 1  -- which layer is primary
    byte 3  <enable>  1       -- host takes control of the top row
                      0       -- release; keyboard reverts to stock F1-F12

Recovered by disassembling Write_FnLock_1026 / _Exit / _Check in
"Lenovo Essential Wireless Keyboard G2.exe".

Usage:  sudo ./fn-lock.py media | fkeys | release
"""
import fcntl, glob, os, sys

VID, PID = 0x1A81, 0x1026
REPORT_ID = 0x06

MODES = {
    "media":   bytes([REPORT_ID, 0xCE, 0x00, 0x01, 0, 0, 0, 0]),
    "fkeys":   bytes([REPORT_ID, 0xCE, 0x01, 0x01, 0, 0, 0, 0]),
    "release": bytes([REPORT_ID, 0xCE, 0x00, 0x00, 0, 0, 0, 0]),
}
HELP = {
    "media":   "media/special icons primary, F1-F12 on the Fn layer",
    "fkeys":   "F1-F12 primary, media icons on the Fn layer",
    "release": "hand control back to the keyboard (stock behaviour)",
}


def _ioc(direction, letter, nr, size):
    return (direction << 30) | (size << 16) | (ord(letter) << 8) | nr


def hidiocsfeature(size):
    return _ioc(3, "H", 0x06, size)


def find_node():
    """The control collection lives on the interface carrying feature report 6."""
    for path in sorted(glob.glob("/sys/class/hidraw/hidraw*")):
        try:
            uevent = open(os.path.join(path, "device", "uevent")).read()
        except OSError:
            continue
        ids = None
        for line in uevent.splitlines():
            if line.startswith("HID_ID="):
                f = line.split("=", 1)[1].split(":")
                if len(f) == 3:
                    try:
                        ids = (int(f[1], 16), int(f[2], 16))
                    except ValueError:
                        pass
        if ids != (VID, PID):
            continue
        try:
            desc = open(os.path.join(path, "device", "report_descriptor"), "rb").read()
        except OSError:
            continue
        # vendor page 0xFF02 collection declaring report ID 6 with a feature item
        if b"\x06\x02\xff" in desc and b"\x85\x06" in desc:
            return "/dev/" + os.path.basename(path)
    return None


def apply(mode):
    report = MODES[mode]
    node = find_node()
    if not node:
        sys.exit("Keyboard not found -- is the USB receiver plugged in?")
    try:
        fh = open(node, "rb+", buffering=0)
    except PermissionError:
        sys.exit(f"Need root to write {node}.  Re-run with sudo.")
    buf = bytearray(report)
    try:
        fcntl.ioctl(fh, hidiocsfeature(len(buf)), buf, True)
    except OSError as exc:
        sys.exit(f"SET_FEATURE on {node} failed: {exc}")
    print(f"{node}: sent {' '.join(f'{b:02x}' for b in report)}  ->  {HELP[mode]}")


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in MODES:
        print(__doc__.strip())
        print("\nModes:")
        for k, v in HELP.items():
            print(f"  {k:<9} {v}")
        sys.exit(1)
    apply(sys.argv[1])


if __name__ == "__main__":
    main()
