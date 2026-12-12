# Lenovo Essential Wireless Keyboard G2 — Linux support

Linux replacement for the bundled Windows driver, for USB `1a81:1026`.
Tested on Fedora 44, kernel 7.1.5. No kernel module, so nothing to sign for
Secure Boot and nothing to rebuild on kernel updates.

## On NixOS (this config)

Everything below is set up declaratively by `default.nix`: udev rule, hwdb,
oneshot/resume units and the Fn+Esc daemon. The default mode and reapply
interval are at the top of `default.nix`; `/etc/default/lenovo-keyboard-g2` is
created from them only if missing, then rewritten by the daemon on Fn+Esc.
Key remaps live in `services.udev.extraHwdb`.

The Fn+Esc daemon is udev-activated: plugging in the keyboard starts
`lenovo-keyboard-g2-fnlockd@hidrawN.service` (which applies the mode), and it is
bound to that device, so unplugging stops it. Check it with
`systemctl status 'lenovo-keyboard-g2-fnlockd@*'`.

Commands on PATH: `lenovo-keyboard-g2-fnlock` (fn-lock.py),
`lenovo-keyboard-g2-monitor` (monitor-hid.py), `lenovo-keyboard-g2-keymap`
(show-keymap.py). The `install*`/`uninstall*`/`learn-keys.py` references below
are from the original (Fedora) version and are not used here.

## Why the keys don't work

Not a keymap problem. **The keyboard never sends the media keys at all** until a
host enables them.

Out of the box the top row emits plain F1–F12 usages (`0x3A`–`0x45`) on the boot
keyboard interface, the Fn key does nothing, and the Consumer Control interface
stays completely silent. No amount of remapping can fix a key that is never
transmitted.

The bundled package is **not a kernel driver** — it is a userspace .NET app that,
among other things, sends the keyboard an 8-byte HID feature report at startup to
switch the top row on. Disassembling `Write_FnLock_1026`, `Write_FnLock_Check`
and `Write_FnLock_1026_Exit` in
`Lenovo Essential Wireless Keyboard G2.exe` gives the report:

```
06 CE <fnlock> <enable> 00 00 00 00      via HidD_SetFeature
 |   |     |        |
 |   |     |        +-- 1 = host controls the top row
 |   |     |            0 = release, keyboard reverts to stock F1-F12
 |   |     +----------- 0 = media icons primary
 |   |                  1 = F1-F12 primary, media on Fn
 |   +------------------ constant
 +---------------------- report ID 6
```

Report ID `0x06` belongs to the vendor collection on USB interface 1
(usage page `0xFF02`, 7-byte feature report) — the `mi_01` / `col04` device path
the app opens. On Linux that is a `HIDIOCSFEATURE` ioctl on the matching
`/dev/hidraw*` node.

Note the third state: **stock is not the same as `fkeys`**. With the feature
released (`enable = 0`) the Fn key is inert. `fkeys` keeps the feature enabled,
so F1–F12 are primary *and* Fn reaches the media layer.

The setting lives in volatile keyboard memory, so it is lost on reboot, on
unplugging the receiver and on a battery pull. `install-fnlock.sh` therefore
installs a udev rule that reapplies it whenever the keyboard appears, plus a
resume hook.

## Fn+Esc (Fn-Lock)

Fn+Esc works after `install-fnlock.sh`, and the choice is remembered across
reboots.

It needs a daemon rather than a keymap entry. The keyboard tracks the Fn-Lock
state itself but cannot act on it — it only announces the state it wants and
waits for the host to apply it. Fn+Esc therefore emits **two different usages**,
not one:

| usage | scancode | meaning |
|---|---|---|
| `0x00EC` | `0x0c00ec` | Fn-Lock ON → `fkeys` |
| `0x00EB` | `0x0c00eb` | Fn-Lock OFF → `media` |

The Windows app answers each by rewriting `FN_LOCK_1026` and re-sending the mode
feature report. `fnlock-daemon.py` does the same and records the result in
`/etc/default/lenovo-keyboard-g2`, so the udev rule restores your last choice on
the next boot. Because the response is "send a HID feature report", not "produce
a keycode", this cannot be expressed in hwdb.

## The remaining special keys

Once the media layer is on, the top row reports through the Consumer Control
collection (report ID `0x02`, 3 bytes, 24 single-bit usages). Eleven use standard
HID usages and work natively with no configuration — mute, volume, play/pause,
stop, prev/next track, browser home, mail, calculator, search.

The other thirteen use vendor-defined or reserved usages that mean nothing to any
OS (`0xFF11`, `0xFF21`, `0xFF25`–`0xFF27`, `0x00EB`, `0x00EC`, `0x00F8`,
`0x00FB`–`0xFF`). On Windows the app hooks these and performs the action itself;
its source constants confirm it handles exactly these thirteen and nothing else:

```
02080000  02000100  02000200  02000400  02000800  02001000  02002000
02000001  02000008  02000010  02000020  02000040  02000080
```

Disassembling the dispatch in `MyThreadMethod` gives the exact usage → action
map. Four of the thirteen are dead weight: they belong to the sibling model
`1a81:1021` and do nothing on this keyboard.

| usage | scancode | Windows action |
|---|---|---|
| `0xFF11` | `0x0cff11` | microphone mute |
| `0xFF27` | `0x0cff27` | Snipping Tool / screen clip |
| `0x00EC` | `0x0c00ec` | Fn-Lock ON — see above |
| `0x00EB` | `0x0c00eb` | Fn-Lock OFF — see above |
| `0xFF26` | `0x0cff26` | Windows Settings |
| `0x00FD` | `0x0c00fd` | Phone Link |
| `0x00FC` | `0x0c00fc` | a Win-key combo (emoji picker / action centre) |
| `0x00FE` | `0x0c00fe` | Lenovo AI Now / Qira |
| `0x00FB` | `0x0c00fb` | re-applies the Fn-Lock mode |
| `0x00F8` | `0x0c00f8` | fan mode — model `1021` only, inert here |
| `0xFF25` | `0x0cff25` | lighting — model `1021` only, inert here |
| `0x00FF` | `0x0c00ff` | ebook mode — model `1021` only, inert here |
| `0xFF21` | `0x0cff21` | HDMI — model `1021` only, inert here |

`learn-keys.py` shows the Windows action for each key as you press it, so you
can tell which one you just hit.

Linux already registers all thirteen in the input device's scancode table, just
as `KEY_UNKNOWN` (240). Because each has a distinct scancode they can be remapped
with a udev hwdb file — no daemon:

```bash
sudo ./learn-keys.py     # press each dead key, pick an action, writes the hwdb
```

That installs `/etc/udev/hwdb.d/61-lenovo-essential-keyboard-g2.hwdb` and reloads
udev. The keys become ordinary evdev keycodes, so Wayland, X11, GNOME and KDE all
see them as normal bindable keys.

## Why some keycodes can't be bound (the XKB 255 ceiling)

If a key shows up correctly in `libinput debug-events` but your compositor
keybind never fires, this is almost certainly why.

XKB keycodes are the evdev code **plus 8**, and the keymap declares
`maximum = 255`. So any evdev code above **247** has no XKB keycode, therefore no
keysym, and cannot be bound by name in Hyprland, Sway, GNOME or X11.
`/usr/share/X11/xkb/keycodes/evdev` states it plainly:

```
	// Key codes below cannot be used in X

	<I256> = 256;		// #define KEY_MICMUTE             248
```

The trap is that the obvious keycode for several of these keys is out of range:

| keycode | evdev | status |
|---|---|---|
| `KEY_MICMUTE` | 248 | unbindable |
| `KEY_CONTROLPANEL` | 579 | unbindable |
| `KEY_ASSISTANT` | 583 | unbindable |
| `KEY_EMOJI_PICKER` | 585 | unbindable |
| `KEY_SELECTIVE_SCREENSHOT` | 634 | unbindable |

For microphone mute the fix is `KEY_F20` (evdev 190), which xkeyboard-config
maps to the `XF86AudioMicMute` keysym:

```
/usr/share/X11/xkb/symbols/inet:  key <FK20> { [ XF86AudioMicMute ] };
```

So the hwdb line is:

```
 KEYBOARD_KEY_0cff11=f20
```

and a bind on `XF86AudioMicMute` then works normally, e.g. in Hyprland:

```lua
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
        { locked = true, repeating = true })
```

Every option `learn-keys.py` offers is `<= 247` for this reason, and it prints
the keysym each choice produces. Entering a custom `KEY_` name above the limit
prints a warning rather than silently producing a dead key.

## If the keys stop working after a while

The mode lives in volatile keyboard memory, and a USB **port reset** clears it:

```
usb 3-1: reset full-speed USB device number 2 using xhci_hcd
usb 3-1: device descriptor read/64, error -71
```

The device keeps the same device number, so this is not a remove/add — udev
fires no event and the udev rule never re-runs. The keys silently stop working
until something reapplies the report.

`fnlock-daemon.py` therefore re-sends the mode every `REAPPLY_SECONDS` (default
60, set in `/etc/default/lenovo-keyboard-g2`; `0` disables). It is one 8-byte
control transfer and is idempotent, so the worst case is up to a minute of wrong
behaviour after a reset instead of it staying broken. The udev rule also matches
`change` as well as `add` now.

Note that **`lenovo-keyboard-g2-fnlock.service` showing `inactive (dead)` is
normal** — it is `Type=oneshot`, so it runs, applies the mode and exits.
`Result=success` is what matters. The unit to check is the daemon:

```bash
systemctl status lenovo-keyboard-g2-fnlockd     # should be "active (running)"
journalctl -u lenovo-keyboard-g2-fnlockd -f
```

Nothing needs to go in a desktop autostart: the udev rule covers boot and
hotplug, the resume hook covers suspend, and the daemon covers everything else.
An `exec-once` in a compositor config only runs at login and would not help with
a mid-session reset.

Repeated `error -71` means USB signal trouble rather than a software fault —
worth trying a different port, or a short extension cable to move the receiver
away from USB 3 ports and metal, which interfere with 2.4 GHz dongles.

## Files

| file | purpose |
|---|---|
| `fn-lock.py` | send the mode report once (`media` / `fkeys` / `release`) |
| `fnlock-daemon.py` | make Fn+Esc toggle Fn-Lock, and remember the choice |
| `install-fnlock.sh` | make a mode persistent across reboot, hotplug, resume |
| `uninstall-fnlock.sh` | remove persistence, return keyboard to stock |
| `learn-keys.py` | map the 13 vendor keys; writes and installs the hwdb |
| `install.sh` | install an already-generated hwdb file |
| `uninstall.sh` | remove the hwdb |
| `monitor-hid.py` | diagnostic: decode every HID report the keyboard sends |
| `show-keymap.py` | diagnostic: kernel's live scancode → keycode table |

## Notes

- `fn-lock.py` writes a vendor feature report, exactly as the Windows driver
  does. `release` restores the factory state.
- Reading the report back (`HIDIOCGFEATURE`) stalls with `EPIPE`; it is
  write-only, so the current mode cannot be queried, only set.
- Keys mapped to `prog1`–`prog4` produce a keycode but no built-in action; bind
  them to a command in your desktop's keyboard settings.
- The fan/lighting code in `..._Service.exe` drives Lenovo's
  `LENOVO_GAMEZONE_DATA` WMI interface. That is shared code for the sibling model
  `1a81:1021` and does nothing on this keyboard, so it is not ported.
