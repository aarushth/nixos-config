#!/usr/bin/env python3
"""Fn+Esc handling and mode upkeep for the Lenovo Essential Wireless Keyboard G2.

Two jobs:

1. Fn+Esc.  The keyboard tracks the Fn-Lock state itself but cannot act on it:
   it announces the state it wants and waits for the host to apply it.  Pressing
   Fn+Esc emits one of two consumer usages on report 0x02 --

       0x00EC  Fn-Lock ON   -> F1-F12 primary, media on the Fn layer
       0x00EB  Fn-Lock OFF  -> media primary, F1-F12 on the Fn layer

   -- which the Windows app answers by rewriting FN_LOCK_1026 and re-sending the
   mode feature report (see MyThreadMethod in the bundled .exe).  This daemon
   does the same, and records the choice so it survives a reboot.

2. Keeping the mode applied.  The mode lives in volatile keyboard memory.  A USB
   port reset ("usb 3-1: reset full-speed USB device", often with error -71)
   clears it *without* re-enumerating the device, so no udev add event fires and
   the udev rule never re-runs.  The keys silently stop working until something
   reapplies the report.  So we also reapply it periodically -- one 8-byte
   control transfer, idempotent, cheap.
"""
import glob, os, select, subprocess, sys, time

VID, PID = 0x1A81, 0x1026
CONF = "/etc/default/lenovo-keyboard-g2"
DEFAULT_MODE = "fkeys"
DEFAULT_REAPPLY = 60                       # seconds; 0 disables periodic upkeep

# consumer report 0x02, 3 bytes, 24 single-bit usages in descriptor order
USAGES = [
    0x00E2, 0x00EA, 0x00E9, 0xFF11, 0x00CD, 0x00B7, 0x00B6, 0x00B5,
    0xFF26, 0xFF27, 0xFF21, 0xFF25, 0x00EC, 0x00EB, 0x0223, 0x018A,
    0x00F8, 0x0192, 0x0221, 0x00FB, 0x00FC, 0x00FD, 0x00FE, 0x00FF,
]
FNLOCK = {0x00EC: "fkeys", 0x00EB: "media"}


def read_conf():
    """(mode, reapply_seconds) from CONF, falling back to the defaults."""
    mode, every = DEFAULT_MODE, DEFAULT_REAPPLY
    try:
        for line in open(CONF):
            line = line.strip()
            if line.startswith("MODE="):
                value = line.split("=", 1)[1].strip()
                if value in ("fkeys", "media"):
                    mode = value
            elif line.startswith("REAPPLY_SECONDS="):
                try:
                    every = max(0, int(line.split("=", 1)[1].strip()))
                except ValueError:
                    pass
    except OSError:
        pass
    return mode, every


def apply_cmd():
    """The mode-setting CLI: installed copy, else the one beside this script."""
    env = os.environ.get("LENOVO_FNLOCK_BIN")
    if env and os.path.exists(env):
        return env
    installed = "/usr/local/bin/lenovo-keyboard-g2-fnlock"
    if os.path.exists(installed):
        return installed
    return os.path.join(os.path.dirname(os.path.abspath(__file__)), "fn-lock.py")


def find_node():
    """hidraw node for the collection carrying consumer report 0x02."""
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
        if b"\x85\x02" in desc:
            return "/dev/" + os.path.basename(path)
    return None


def remember(mode):
    """Persist the mode so the udev rule restores it after a reboot."""
    _, every = read_conf()
    try:
        with open(CONF, "w") as fh:
            fh.write(
                "# Top-row mode for the Lenovo Essential Wireless Keyboard G2.\n"
                "#   fkeys = F1-F12 primary, media icons on the Fn layer\n"
                "#   media = media icons primary, F1-F12 on the Fn layer\n"
                f"MODE={mode}\n"
                "\n# How often to re-send the mode report, in seconds.  A USB port\n"
                "# reset clears it without re-enumerating the device, so nothing\n"
                "# else would notice.  0 disables.\n"
                f"REAPPLY_SECONDS={every}\n"
            )
    except OSError as exc:
        print(f"warning: could not update {CONF}: {exc}", flush=True)


def set_mode(mode, quiet=False):
    """Send the mode feature report.  Idempotent."""
    try:
        subprocess.run([apply_cmd(), mode], check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    except (subprocess.CalledProcessError, OSError) as exc:
        detail = getattr(exc, "stderr", b"") or b""
        print(f"failed to set {mode}: {detail.decode().strip() or exc}", flush=True)
        return False
    if not quiet:
        print(f"applied mode {mode}", flush=True)
    return True


def watch(node):
    """Read the keyboard until it goes away, reapplying the mode periodically."""
    with open(node, "rb", buffering=0) as fh:
        mode, every = read_conf()
        # The device just appeared (or reappeared); make sure the mode is on.
        set_mode(mode)
        print(f"watching {node} for Fn+Esc; upkeep every {every or 'never'}s",
              flush=True)
        while True:
            timeout = every if every else None
            ready, _, _ = select.select([fh], [], [], timeout)
            if not ready:
                # Idle tick: re-send the mode in case a USB reset cleared it.
                mode, every = read_conf()
                set_mode(mode, quiet=True)
                continue
            data = fh.read(64)
            if not data:
                return                     # device went away
            if data[0] != 0x02 or len(data) < 4:
                continue
            bits = int.from_bytes(data[1:4], "little")
            for i in range(24):
                if bits >> i & 1 and USAGES[i] in FNLOCK:
                    new = FNLOCK[USAGES[i]]
                    if set_mode(new):
                        remember(new)
                        print(f"Fn+Esc -> {new}", flush=True)


def main():
    while True:
        node = find_node()
        if node:
            try:
                watch(node)
            except OSError:
                pass                       # unplugged mid-read; fall through
        time.sleep(2)                      # wait for the keyboard to come back


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
