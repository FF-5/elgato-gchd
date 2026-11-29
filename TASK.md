# TASK T-107 — The device hangs at a stream stop

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** investigation: diagnostics added, reproduction test next
- **Type:** driver (stage 5)
- **Branch:** `feat/stop-diag` (from `dev` 0.5.18)
- **TODO items:** T-107

## Why

Three times in the suite's deep runs (2026-11-28) the device stopped
answering when a stream was stopped, each time with a PAL source:

1. composite 576i, after the CBR capture: the shutdown after the last
   close failed at IDLE (-5, state 0xffff) (driver 0.5.16);
2. composite 576i, audio gain case: the same (0.5.17);
3. S-video 576i (0.5.18, the device kept running, T-106): the stream stop
   itself (STATE_CHANGE NULL) never completed (-110) when the viewer
   closed, 34 s after a 288p -> 576i change during which the decoder had
   no lock for 30 s ("signal lost" 10785 s, reconfigured 10815 s).

Each time the device's processor was left in state 0x1f afterwards: the
USB reset (T-104) re-registers it but it cannot be started; only a
replug (power cycle) recovers it. 60 plain captures in a row with the
same PAL source passed (T-106), so plain stops are not enough to cause
it. The maintainer has not used the device much with PAL under Windows
(no comparison).

## Goal

1. Find the condition that makes a stop hang (reproduce it).
2. Avoid it, or recover from it without a replug if the device allows it.

## Done so far

- The stop's state-change wait logs where it ended on a timeout
  (`stream state change A -> B not completed: state=.. completion=..`).
  Build without warnings.

## Findings

- T-107 first run (83a3214): no hang. PAL: 30 plain captures, 5 stops
  after 30 s without signal, 5 stops after 576i/288p changes; NTSC: 3 + 3
  of those and 30 plain captures: every stop completed (about 80). None
  of these conditions alone causes it. The three hangs came in the
  suite's deep runs after cases this test did not use: output sizes
  (480x360 and 640x480, the scaled output), bitrate mode and value
  changes (also while capturing), stretch, picture settings (also while
  capturing). Second run: 150 automatic rounds with random settings of
  those, PAL.

## Hardware test (maintainer)

Second run of `tools/tests/T-107.sh`: 150 automatic rounds, each with a
random output size, bitrate, stretch and picture settings (some changed
during the capture), a capture and the stop checked; a hang records the
round's settings and asks for a replug. About 20 minutes without
actions after the start.

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-107.sh > tests/T-107.sh
bash gchd-test.sh T-107 --branch feat/stop-diag
```

Needs a PAL source (576i) on composite showing a picture that stays.

## Maintainer comments

gchd-test T-107 20261129-002157 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-107-20261129-002157.log
== build
$ git fetch -q origin
$ git checkout -q feat/stop-diag
$ git pull -q --ff-only
commit: 9054b8c T-107: first run without a hang (about 80 stops); second run with random settings
commit: 9054b8c T-107: first run without a hang (about 80 stops); second run with random settings
build rc=0 warnings=0

=== step 1: install
$ sudo rmmod elgato_gchd
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.5.18[0m

[1m==> 1/3 Firmware[0m
[32mFirmware found in /lib/firmware/gchd.[0m

[1m==> 2/3 Building the driver[0m
[32mBuilt /home/ff5/elgato-gchd/build/elgato_gchd.ko.[0m

[1m==> 3/3 Installing[0m
Sign command: /usr/bin/kmodsign
Signing key: /var/lib/shim-signed/mok/MOK.priv
Public certificate (MOK): /var/lib/shim-signed/mok/MOK.der

Building module:
Cleaning build area...
make -j4 KERNELRELEASE=6.8.0-146-generic KDIR=/lib/modules/6.8.0-146-generic/build...
Signing module /var/lib/dkms/elgato-gchd/0.5.18/build/elgato_gchd.ko
Cleaning build area...

elgato_gchd.ko.zst:
Running module version sanity check.
 - Original module
   - No original module exists within this kernel
 - Installation
   - Installing to /lib/modules/6.8.0-146-generic/updates/dkms/
depmod...
[32mInstalled with DKMS (rebuilt automatically after kernel updates).[0m
[32mudev rules installed (settings are remembered; device name /dev/elgato-gchd).[0m
[32mProfile command installed: gchd-profile (named sets of all settings).[0m
[32mDriver loaded. Plug in the Game Capture HD; it appears as a /dev/video device.[0m
Watch: v4l2-ctl -d /dev/elgato-gchd -v pixelformat=MPEG && ffplay -f mpegts /dev/elgato-gchd

PROMPT: PAL source (576i) on composite, showing a picture that stays (a menu). Unplug the Elgato and plug it in again; wait 5 s. The test then runs about 20 minutes without you.
$ v4l2-ctl -d /dev/video0 -i 2
Video input set to 2 (Composite: Camera, no signal)
--- dmesg step 1
[13561.472575] usbcore: deregistering interface driver elgato_gchd
[13561.502050] elgato_gchd 1-2:1.0: hardware shutdown done (state 0x0001 before, 0x0012 now)
[13571.956309] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[13571.956333] usbcore: registered new interface driver elgato_gchd
[13599.196558] usb 1-2: USB disconnect, device number 21
[13606.361697] usb 1-2: new high-speed USB device number 22 using xhci_hcd
[13606.771543] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[13606.771564] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[13606.771571] usb 1-2: Product: GameCapture HD
[13606.771575] usb 1-2: Manufacturer: Elgato
[13606.771579] usb 1-2: SerialNumber: 04107F1267
[13606.777501] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[13606.782559] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[13607.241076] elgato_gchd 1-2:1.0: input switch requested: old=2 new=2 hw_initialized=0 streaming=0

=== step 2: 150 rounds with random settings (PAL)
round 1: 720x480 mode=1 rate=11000000 stretch=0 brightness=18 saturation=-36 change-during=0
[PASS] stop completed: round 1: 720x480 mode=1 rate=11000000 stretch=0 brightness=18 saturation=-36 change-during=0
round 2: 720x480 mode=0 rate=11000000 stretch=0 brightness=-14 saturation=-49 change-during=1
[PASS] stop completed: round 2: 720x480 mode=0 rate=11000000 stretch=0 brightness=-14 saturation=-49 change-during=1
round 3: 480x360 mode=0 rate=12000000 stretch=1 brightness=24 saturation=51 change-during=2
[PASS] stop completed: round 3: 480x360 mode=0 rate=12000000 stretch=1 brightness=24 saturation=51 change-during=2
round 4: 720x480 mode=1 rate=10000000 stretch=0 brightness=-6 saturation=52 change-during=0
[PASS] stop completed: round 4: 720x480 mode=1 rate=10000000 stretch=0 brightness=-6 saturation=52 change-during=0
round 5: 480x360 mode=0 rate=15000000 stretch=1 brightness=36 saturation=65 change-during=0
[PASS] stop completed: round 5: 480x360 mode=0 rate=15000000 stretch=1 brightness=36 saturation=65 change-during=0
round 6: 480x360 mode=0 rate=8000000 stretch=1 brightness=14 saturation=33 change-during=2
[PASS] stop completed: round 6: 480x360 mode=0 rate=8000000 stretch=1 brightness=14 saturation=33 change-during=2
round 7: 480x360 mode=0 rate=11000000 stretch=1 brightness=100 saturation=-82 change-during=2
[PASS] stop completed: round 7: 480x360 mode=0 rate=11000000 stretch=1 brightness=100 saturation=-82 change-during=2
round 8: 720x480 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=-33 change-during=0
[PASS] stop completed: round 8: 720x480 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=-33 change-during=0
round 9: 640x480 mode=0 rate=18000000 stretch=1 brightness=16 saturation=-83 change-during=1
[PASS] stop completed: round 9: 640x480 mode=0 rate=18000000 stretch=1 brightness=16 saturation=-83 change-during=1
round 10: 720x480 mode=1 rate=10000000 stretch=0 brightness=11 saturation=76 change-during=1
[PASS] stop completed: round 10: 720x480 mode=1 rate=10000000 stretch=0 brightness=11 saturation=76 change-during=1
round 11: 480x360 mode=0 rate=15000000 stretch=0 brightness=12 saturation=-68 change-during=2
[PASS] stop completed: round 11: 480x360 mode=0 rate=15000000 stretch=0 brightness=12 saturation=-68 change-during=2
round 12: 720x480 mode=0 rate=16000000 stretch=0 brightness=9 saturation=-75 change-during=2
[PASS] stop completed: round 12: 720x480 mode=0 rate=16000000 stretch=0 brightness=9 saturation=-75 change-during=2
round 13: 720x480 mode=0 rate=17000000 stretch=0 brightness=-16 saturation=-31 change-during=1
[PASS] stop completed: round 13: 720x480 mode=0 rate=17000000 stretch=0 brightness=-16 saturation=-31 change-during=1
round 14: 480x360 mode=0 rate=13000000 stretch=0 brightness=-9 saturation=90 change-during=0
[PASS] stop completed: round 14: 480x360 mode=0 rate=13000000 stretch=0 brightness=-9 saturation=90 change-during=0
round 15: 480x360 mode=0 rate=15000000 stretch=0 brightness=84 saturation=-9 change-during=1
[PASS] stop completed: round 15: 480x360 mode=0 rate=15000000 stretch=0 brightness=84 saturation=-9 change-during=1
round 16: 480x360 mode=0 rate=13000000 stretch=0 brightness=72 saturation=30 change-during=2
[PASS] stop completed: round 16: 480x360 mode=0 rate=13000000 stretch=0 brightness=72 saturation=30 change-during=2
round 17: 720x480 mode=1 rate=11000000 stretch=1 brightness=-11 saturation=-17 change-during=2
[PASS] stop completed: round 17: 720x480 mode=1 rate=11000000 stretch=1 brightness=-11 saturation=-17 change-during=2
round 18: 480x360 mode=0 rate=8000000 stretch=0 brightness=-9 saturation=92 change-during=0
[PASS] stop completed: round 18: 480x360 mode=0 rate=8000000 stretch=0 brightness=-9 saturation=92 change-during=0
round 19: 720x480 mode=1 rate=10000000 stretch=1 brightness=-38 saturation=10 change-during=2
[PASS] stop completed: round 19: 720x480 mode=1 rate=10000000 stretch=1 brightness=-38 saturation=10 change-during=2
round 20: 640x480 mode=0 rate=18000000 stretch=1 brightness=45 saturation=26 change-during=0
[PASS] stop completed: round 20: 640x480 mode=0 rate=18000000 stretch=1 brightness=45 saturation=26 change-during=0
round 21: 640x480 mode=1 rate=10000000 stretch=0 brightness=36 saturation=-53 change-during=0
[PASS] stop completed: round 21: 640x480 mode=1 rate=10000000 stretch=0 brightness=36 saturation=-53 change-during=0
round 22: 480x360 mode=0 rate=19000000 stretch=1 brightness=-95 saturation=71 change-during=1
[PASS] stop completed: round 22: 480x360 mode=0 rate=19000000 stretch=1 brightness=-95 saturation=71 change-during=1
round 23: 640x480 mode=1 rate=11000000 stretch=0 brightness=-9 saturation=78 change-during=2
[PASS] stop completed: round 23: 640x480 mode=1 rate=11000000 stretch=0 brightness=-9 saturation=78 change-during=2
round 24: 480x360 mode=0 rate=10000000 stretch=0 brightness=41 saturation=-28 change-during=2
[PASS] stop completed: round 24: 480x360 mode=0 rate=10000000 stretch=0 brightness=41 saturation=-28 change-during=2
round 25: 640x480 mode=0 rate=11000000 stretch=1 brightness=-6 saturation=-83 change-during=1
[PASS] stop completed: round 25: 640x480 mode=0 rate=11000000 stretch=1 brightness=-6 saturation=-83 change-during=1
round 26: 480x360 mode=0 rate=14000000 stretch=1 brightness=19 saturation=-8 change-during=1
[PASS] stop completed: round 26: 480x360 mode=0 rate=14000000 stretch=1 brightness=19 saturation=-8 change-during=1
round 27: 640x480 mode=0 rate=15000000 stretch=0 brightness=-17 saturation=87 change-during=2
[PASS] stop completed: round 27: 640x480 mode=0 rate=15000000 stretch=0 brightness=-17 saturation=87 change-during=2
round 28: 640x480 mode=1 rate=11000000 stretch=0 brightness=-82 saturation=-47 change-during=2
[PASS] stop completed: round 28: 640x480 mode=1 rate=11000000 stretch=0 brightness=-82 saturation=-47 change-during=2
round 29: 640x480 mode=1 rate=10000000 stretch=1 brightness=-43 saturation=-41 change-during=0
[PASS] stop completed: round 29: 640x480 mode=1 rate=10000000 stretch=1 brightness=-43 saturation=-41 change-during=0
round 30: 640x480 mode=1 rate=10000000 stretch=1 brightness=38 saturation=21 change-during=0
[PASS] stop completed: round 30: 640x480 mode=1 rate=10000000 stretch=1 brightness=38 saturation=21 change-during=0
round 31: 480x360 mode=0 rate=17000000 stretch=1 brightness=78 saturation=-13 change-during=1
[PASS] stop completed: round 31: 480x360 mode=0 rate=17000000 stretch=1 brightness=78 saturation=-13 change-during=1
round 32: 720x480 mode=0 rate=10000000 stretch=0 brightness=-45 saturation=76 change-during=1
[PASS] stop completed: round 32: 720x480 mode=0 rate=10000000 stretch=0 brightness=-45 saturation=76 change-during=1
round 33: 480x360 mode=0 rate=11000000 stretch=1 brightness=96 saturation=-84 change-during=0
[PASS] stop completed: round 33: 480x360 mode=0 rate=11000000 stretch=1 brightness=96 saturation=-84 change-during=0
round 34: 480x360 mode=0 rate=11000000 stretch=0 brightness=-13 saturation=-52 change-during=0
[PASS] stop completed: round 34: 480x360 mode=0 rate=11000000 stretch=0 brightness=-13 saturation=-52 change-during=0
round 35: 720x480 mode=1 rate=11000000 stretch=0 brightness=40 saturation=4 change-during=0
[PASS] stop completed: round 35: 720x480 mode=1 rate=11000000 stretch=0 brightness=40 saturation=4 change-during=0
round 36: 720x480 mode=0 rate=16000000 stretch=0 brightness=24 saturation=39 change-during=1
[PASS] stop completed: round 36: 720x480 mode=0 rate=16000000 stretch=0 brightness=24 saturation=39 change-during=1
round 37: 640x480 mode=1 rate=10000000 stretch=1 brightness=85 saturation=8 change-during=2
[PASS] stop completed: round 37: 640x480 mode=1 rate=10000000 stretch=1 brightness=85 saturation=8 change-during=2
round 38: 480x360 mode=0 rate=17000000 stretch=1 brightness=-4 saturation=-96 change-during=2
[PASS] stop completed: round 38: 480x360 mode=0 rate=17000000 stretch=1 brightness=-4 saturation=-96 change-during=2
round 39: 480x360 mode=0 rate=19000000 stretch=0 brightness=71 saturation=-2 change-during=1
[PASS] stop completed: round 39: 480x360 mode=0 rate=19000000 stretch=0 brightness=71 saturation=-2 change-during=1
round 40: 480x360 mode=0 rate=19000000 stretch=0 brightness=-30 saturation=79 change-during=0
[PASS] stop completed: round 40: 480x360 mode=0 rate=19000000 stretch=0 brightness=-30 saturation=79 change-during=0
round 41: 720x480 mode=1 rate=10000000 stretch=0 brightness=-60 saturation=77 change-during=2
[PASS] stop completed: round 41: 720x480 mode=1 rate=10000000 stretch=0 brightness=-60 saturation=77 change-during=2
round 42: 640x480 mode=0 rate=13000000 stretch=0 brightness=68 saturation=55 change-during=0
[PASS] stop completed: round 42: 640x480 mode=0 rate=13000000 stretch=0 brightness=68 saturation=55 change-during=0
round 43: 720x480 mode=0 rate=18000000 stretch=1 brightness=38 saturation=-43 change-during=0
[PASS] stop completed: round 43: 720x480 mode=0 rate=18000000 stretch=1 brightness=38 saturation=-43 change-during=0
round 44: 640x480 mode=0 rate=10000000 stretch=0 brightness=12 saturation=1 change-during=1
[PASS] stop completed: round 44: 640x480 mode=0 rate=10000000 stretch=0 brightness=12 saturation=1 change-during=1
round 45: 720x480 mode=1 rate=10000000 stretch=0 brightness=32 saturation=46 change-during=0
[PASS] stop completed: round 45: 720x480 mode=1 rate=10000000 stretch=0 brightness=32 saturation=46 change-during=0
round 46: 720x480 mode=1 rate=11000000 stretch=0 brightness=64 saturation=89 change-during=1
[PASS] stop completed: round 46: 720x480 mode=1 rate=11000000 stretch=0 brightness=64 saturation=89 change-during=1
round 47: 720x480 mode=0 rate=8000000 stretch=1 brightness=63 saturation=-62 change-during=1
[PASS] stop completed: round 47: 720x480 mode=0 rate=8000000 stretch=1 brightness=63 saturation=-62 change-during=1
round 48: 480x360 mode=0 rate=9000000 stretch=0 brightness=-29 saturation=46 change-during=0
[PASS] stop completed: round 48: 480x360 mode=0 rate=9000000 stretch=0 brightness=-29 saturation=46 change-during=0
round 49: 720x480 mode=1 rate=10000000 stretch=1 brightness=-52 saturation=17 change-during=0
[PASS] stop completed: round 49: 720x480 mode=1 rate=10000000 stretch=1 brightness=-52 saturation=17 change-during=0
round 50: 480x360 mode=0 rate=15000000 stretch=0 brightness=-51 saturation=39 change-during=0
[PASS] stop completed: round 50: 480x360 mode=0 rate=15000000 stretch=0 brightness=-51 saturation=39 change-during=0
round 51: 640x480 mode=0 rate=8000000 stretch=0 brightness=-18 saturation=-47 change-during=2
[PASS] stop completed: round 51: 640x480 mode=0 rate=8000000 stretch=0 brightness=-18 saturation=-47 change-during=2
round 52: 480x360 mode=0 rate=14000000 stretch=1 brightness=-68 saturation=-48 change-during=1
[PASS] stop completed: round 52: 480x360 mode=0 rate=14000000 stretch=1 brightness=-68 saturation=-48 change-during=1
round 53: 640x480 mode=0 rate=17000000 stretch=1 brightness=52 saturation=-54 change-during=2
[PASS] stop completed: round 53: 640x480 mode=0 rate=17000000 stretch=1 brightness=52 saturation=-54 change-during=2
round 54: 720x480 mode=0 rate=10000000 stretch=1 brightness=-83 saturation=56 change-during=1
[PASS] stop completed: round 54: 720x480 mode=0 rate=10000000 stretch=1 brightness=-83 saturation=56 change-during=1
round 55: 720x480 mode=1 rate=10000000 stretch=1 brightness=-67 saturation=-43 change-during=2
[PASS] stop completed: round 55: 720x480 mode=1 rate=10000000 stretch=1 brightness=-67 saturation=-43 change-during=2
round 56: 720x480 mode=1 rate=11000000 stretch=0 brightness=-55 saturation=-31 change-during=0
[PASS] stop completed: round 56: 720x480 mode=1 rate=11000000 stretch=0 brightness=-55 saturation=-31 change-during=0
round 57: 720x480 mode=1 rate=10000000 stretch=0 brightness=13 saturation=68 change-during=0
[PASS] stop completed: round 57: 720x480 mode=1 rate=10000000 stretch=0 brightness=13 saturation=68 change-during=0
round 58: 640x480 mode=1 rate=10000000 stretch=1 brightness=5 saturation=44 change-during=2
[PASS] stop completed: round 58: 640x480 mode=1 rate=10000000 stretch=1 brightness=5 saturation=44 change-during=2
round 59: 720x480 mode=0 rate=14000000 stretch=0 brightness=31 saturation=69 change-during=0
[PASS] stop completed: round 59: 720x480 mode=0 rate=14000000 stretch=0 brightness=31 saturation=69 change-during=0
round 60: 640x480 mode=1 rate=11000000 stretch=0 brightness=-85 saturation=-36 change-during=2
[PASS] stop completed: round 60: 640x480 mode=1 rate=11000000 stretch=0 brightness=-85 saturation=-36 change-during=2
round 61: 720x480 mode=0 rate=9000000 stretch=1 brightness=-99 saturation=22 change-during=1
[PASS] stop completed: round 61: 720x480 mode=0 rate=9000000 stretch=1 brightness=-99 saturation=22 change-during=1
round 62: 720x480 mode=1 rate=10000000 stretch=0 brightness=-26 saturation=-42 change-during=1
[PASS] stop completed: round 62: 720x480 mode=1 rate=10000000 stretch=0 brightness=-26 saturation=-42 change-during=1
round 63: 640x480 mode=0 rate=10000000 stretch=0 brightness=-26 saturation=-21 change-during=2
[PASS] stop completed: round 63: 640x480 mode=0 rate=10000000 stretch=0 brightness=-26 saturation=-21 change-during=2
round 64: 480x360 mode=0 rate=10000000 stretch=0 brightness=-66 saturation=-86 change-during=0
[PASS] stop completed: round 64: 480x360 mode=0 rate=10000000 stretch=0 brightness=-66 saturation=-86 change-during=0
round 65: 480x360 mode=0 rate=10000000 stretch=1 brightness=-78 saturation=-53 change-during=0
[PASS] stop completed: round 65: 480x360 mode=0 rate=10000000 stretch=1 brightness=-78 saturation=-53 change-during=0
round 66: 640x480 mode=0 rate=17000000 stretch=0 brightness=-85 saturation=-90 change-during=2
[PASS] stop completed: round 66: 640x480 mode=0 rate=17000000 stretch=0 brightness=-85 saturation=-90 change-during=2
round 67: 480x360 mode=0 rate=15000000 stretch=0 brightness=-21 saturation=-58 change-during=0
[PASS] stop completed: round 67: 480x360 mode=0 rate=15000000 stretch=0 brightness=-21 saturation=-58 change-during=0
round 68: 640x480 mode=1 rate=10000000 stretch=0 brightness=49 saturation=73 change-during=2
[PASS] stop completed: round 68: 640x480 mode=1 rate=10000000 stretch=0 brightness=49 saturation=73 change-during=2
round 69: 720x480 mode=1 rate=11000000 stretch=1 brightness=-5 saturation=-90 change-during=0
[PASS] stop completed: round 69: 720x480 mode=1 rate=11000000 stretch=1 brightness=-5 saturation=-90 change-during=0
round 70: 480x360 mode=0 rate=11000000 stretch=0 brightness=69 saturation=-75 change-during=0
[PASS] stop completed: round 70: 480x360 mode=0 rate=11000000 stretch=0 brightness=69 saturation=-75 change-during=0
round 71: 720x480 mode=0 rate=12000000 stretch=0 brightness=-31 saturation=5 change-during=2
[PASS] stop completed: round 71: 720x480 mode=0 rate=12000000 stretch=0 brightness=-31 saturation=5 change-during=2
round 72: 480x360 mode=0 rate=17000000 stretch=0 brightness=9 saturation=-27 change-during=0
[PASS] stop completed: round 72: 480x360 mode=0 rate=17000000 stretch=0 brightness=9 saturation=-27 change-during=0
round 73: 640x480 mode=1 rate=10000000 stretch=0 brightness=-97 saturation=-95 change-during=0
[PASS] stop completed: round 73: 640x480 mode=1 rate=10000000 stretch=0 brightness=-97 saturation=-95 change-during=0
round 74: 720x480 mode=0 rate=14000000 stretch=0 brightness=-23 saturation=-91 change-during=1
[PASS] stop completed: round 74: 720x480 mode=0 rate=14000000 stretch=0 brightness=-23 saturation=-91 change-during=1
round 75: 720x480 mode=0 rate=12000000 stretch=1 brightness=9 saturation=33 change-during=2
[PASS] stop completed: round 75: 720x480 mode=0 rate=12000000 stretch=1 brightness=9 saturation=33 change-during=2
round 76: 640x480 mode=1 rate=11000000 stretch=1 brightness=66 saturation=95 change-during=2
[PASS] stop completed: round 76: 640x480 mode=1 rate=11000000 stretch=1 brightness=66 saturation=95 change-during=2
round 77: 640x480 mode=0 rate=19000000 stretch=0 brightness=-2 saturation=-16 change-during=2
[PASS] stop completed: round 77: 640x480 mode=0 rate=19000000 stretch=0 brightness=-2 saturation=-16 change-during=2
round 78: 480x360 mode=0 rate=15000000 stretch=1 brightness=89 saturation=4 change-during=0
[PASS] stop completed: round 78: 480x360 mode=0 rate=15000000 stretch=1 brightness=89 saturation=4 change-during=0
round 79: 720x480 mode=1 rate=11000000 stretch=0 brightness=56 saturation=53 change-during=0
[PASS] stop completed: round 79: 720x480 mode=1 rate=11000000 stretch=0 brightness=56 saturation=53 change-during=0
round 80: 640x480 mode=1 rate=10000000 stretch=1 brightness=-10 saturation=-92 change-during=2
[PASS] stop completed: round 80: 640x480 mode=1 rate=10000000 stretch=1 brightness=-10 saturation=-92 change-during=2
round 81: 720x480 mode=1 rate=10000000 stretch=1 brightness=-49 saturation=11 change-during=0
[PASS] stop completed: round 81: 720x480 mode=1 rate=10000000 stretch=1 brightness=-49 saturation=11 change-during=0
round 82: 640x480 mode=0 rate=12000000 stretch=1 brightness=-96 saturation=-15 change-during=2
[PASS] stop completed: round 82: 640x480 mode=0 rate=12000000 stretch=1 brightness=-96 saturation=-15 change-during=2
round 83: 480x360 mode=0 rate=15000000 stretch=0 brightness=-32 saturation=-65 change-during=1
[PASS] stop completed: round 83: 480x360 mode=0 rate=15000000 stretch=0 brightness=-32 saturation=-65 change-during=1
round 84: 480x360 mode=0 rate=10000000 stretch=1 brightness=93 saturation=63 change-during=1
[PASS] stop completed: round 84: 480x360 mode=0 rate=10000000 stretch=1 brightness=93 saturation=63 change-during=1
round 85: 480x360 mode=0 rate=18000000 stretch=1 brightness=-95 saturation=92 change-during=0
[PASS] stop completed: round 85: 480x360 mode=0 rate=18000000 stretch=1 brightness=-95 saturation=92 change-during=0
round 86: 480x360 mode=0 rate=8000000 stretch=1 brightness=84 saturation=0 change-during=1
[PASS] stop completed: round 86: 480x360 mode=0 rate=8000000 stretch=1 brightness=84 saturation=0 change-during=1
round 87: 640x480 mode=1 rate=10000000 stretch=1 brightness=-100 saturation=86 change-during=0
[PASS] stop completed: round 87: 640x480 mode=1 rate=10000000 stretch=1 brightness=-100 saturation=86 change-during=0
round 88: 480x360 mode=0 rate=13000000 stretch=1 brightness=-25 saturation=94 change-during=2
[PASS] stop completed: round 88: 480x360 mode=0 rate=13000000 stretch=1 brightness=-25 saturation=94 change-during=2
round 89: 640x480 mode=1 rate=10000000 stretch=0 brightness=-78 saturation=-70 change-during=1
[PASS] stop completed: round 89: 640x480 mode=1 rate=10000000 stretch=0 brightness=-78 saturation=-70 change-during=1
round 90: 720x480 mode=0 rate=11000000 stretch=0 brightness=-93 saturation=-19 change-during=0
[PASS] stop completed: round 90: 720x480 mode=0 rate=11000000 stretch=0 brightness=-93 saturation=-19 change-during=0
round 91: 480x360 mode=0 rate=16000000 stretch=1 brightness=-69 saturation=-28 change-during=0
[PASS] stop completed: round 91: 480x360 mode=0 rate=16000000 stretch=1 brightness=-69 saturation=-28 change-during=0
round 92: 720x480 mode=0 rate=8000000 stretch=1 brightness=-94 saturation=-84 change-during=2
[PASS] stop completed: round 92: 720x480 mode=0 rate=8000000 stretch=1 brightness=-94 saturation=-84 change-during=2
round 93: 640x480 mode=0 rate=16000000 stretch=1 brightness=10 saturation=-39 change-during=1
[PASS] stop completed: round 93: 640x480 mode=0 rate=16000000 stretch=1 brightness=10 saturation=-39 change-during=1
round 94: 480x360 mode=0 rate=16000000 stretch=0 brightness=32 saturation=26 change-during=2
[PASS] stop completed: round 94: 480x360 mode=0 rate=16000000 stretch=0 brightness=32 saturation=26 change-during=2
round 95: 720x480 mode=0 rate=18000000 stretch=0 brightness=68 saturation=36 change-during=0
[PASS] stop completed: round 95: 720x480 mode=0 rate=18000000 stretch=0 brightness=68 saturation=36 change-during=0
round 96: 720x480 mode=0 rate=10000000 stretch=1 brightness=-70 saturation=-51 change-during=1
[PASS] stop completed: round 96: 720x480 mode=0 rate=10000000 stretch=1 brightness=-70 saturation=-51 change-during=1
round 97: 720x480 mode=0 rate=16000000 stretch=0 brightness=76 saturation=-65 change-during=1
[PASS] stop completed: round 97: 720x480 mode=0 rate=16000000 stretch=0 brightness=76 saturation=-65 change-during=1
round 98: 480x360 mode=0 rate=18000000 stretch=0 brightness=68 saturation=-3 change-during=1
[PASS] stop completed: round 98: 480x360 mode=0 rate=18000000 stretch=0 brightness=68 saturation=-3 change-during=1
round 99: 640x480 mode=1 rate=10000000 stretch=0 brightness=89 saturation=-1 change-during=2
[PASS] stop completed: round 99: 640x480 mode=1 rate=10000000 stretch=0 brightness=89 saturation=-1 change-during=2
round 100: 720x480 mode=1 rate=10000000 stretch=0 brightness=35 saturation=97 change-during=1
[PASS] stop completed: round 100: 720x480 mode=1 rate=10000000 stretch=0 brightness=35 saturation=97 change-during=1
round 101: 640x480 mode=0 rate=12000000 stretch=0 brightness=-79 saturation=-97 change-during=2
[PASS] stop completed: round 101: 640x480 mode=0 rate=12000000 stretch=0 brightness=-79 saturation=-97 change-during=2
round 102: 640x480 mode=0 rate=13000000 stretch=1 brightness=-25 saturation=68 change-during=0
[PASS] stop completed: round 102: 640x480 mode=0 rate=13000000 stretch=1 brightness=-25 saturation=68 change-during=0
round 103: 640x480 mode=0 rate=11000000 stretch=1 brightness=91 saturation=-66 change-during=0
[PASS] stop completed: round 103: 640x480 mode=0 rate=11000000 stretch=1 brightness=91 saturation=-66 change-during=0
round 104: 480x360 mode=0 rate=11000000 stretch=0 brightness=-34 saturation=-17 change-during=1
[PASS] stop completed: round 104: 480x360 mode=0 rate=11000000 stretch=0 brightness=-34 saturation=-17 change-during=1
round 105: 640x480 mode=0 rate=19000000 stretch=1 brightness=78 saturation=80 change-during=2
[PASS] stop completed: round 105: 640x480 mode=0 rate=19000000 stretch=1 brightness=78 saturation=80 change-during=2
round 106: 640x480 mode=1 rate=10000000 stretch=1 brightness=-34 saturation=15 change-during=2
[PASS] stop completed: round 106: 640x480 mode=1 rate=10000000 stretch=1 brightness=-34 saturation=15 change-during=2
round 107: 720x480 mode=0 rate=9000000 stretch=0 brightness=90 saturation=89 change-during=0
[PASS] stop completed: round 107: 720x480 mode=0 rate=9000000 stretch=0 brightness=90 saturation=89 change-during=0
round 108: 720x480 mode=1 rate=11000000 stretch=0 brightness=-36 saturation=59 change-during=0
[PASS] stop completed: round 108: 720x480 mode=1 rate=11000000 stretch=0 brightness=-36 saturation=59 change-during=0
round 109: 720x480 mode=1 rate=11000000 stretch=0 brightness=70 saturation=91 change-during=0
[PASS] stop completed: round 109: 720x480 mode=1 rate=11000000 stretch=0 brightness=70 saturation=91 change-during=0
round 110: 640x480 mode=0 rate=11000000 stretch=1 brightness=-17 saturation=-100 change-during=1
[PASS] stop completed: round 110: 640x480 mode=0 rate=11000000 stretch=1 brightness=-17 saturation=-100 change-during=1
round 111: 480x360 mode=0 rate=10000000 stretch=1 brightness=-16 saturation=-54 change-during=1
[PASS] stop completed: round 111: 480x360 mode=0 rate=10000000 stretch=1 brightness=-16 saturation=-54 change-during=1
round 112: 720x480 mode=1 rate=10000000 stretch=1 brightness=-8 saturation=-63 change-during=1
[PASS] stop completed: round 112: 720x480 mode=1 rate=10000000 stretch=1 brightness=-8 saturation=-63 change-during=1
round 113: 480x360 mode=0 rate=18000000 stretch=0 brightness=-45 saturation=97 change-during=2
[PASS] stop completed: round 113: 480x360 mode=0 rate=18000000 stretch=0 brightness=-45 saturation=97 change-during=2
round 114: 640x480 mode=0 rate=18000000 stretch=1 brightness=97 saturation=-28 change-during=1
[PASS] stop completed: round 114: 640x480 mode=0 rate=18000000 stretch=1 brightness=97 saturation=-28 change-during=1
round 115: 640x480 mode=0 rate=8000000 stretch=0 brightness=-94 saturation=-31 change-during=2
[PASS] stop completed: round 115: 640x480 mode=0 rate=8000000 stretch=0 brightness=-94 saturation=-31 change-during=2
round 116: 640x480 mode=1 rate=10000000 stretch=1 brightness=-77 saturation=-4 change-during=1
[PASS] stop completed: round 116: 640x480 mode=1 rate=10000000 stretch=1 brightness=-77 saturation=-4 change-during=1
round 117: 640x480 mode=1 rate=11000000 stretch=1 brightness=25 saturation=-31 change-during=0
[PASS] stop completed: round 117: 640x480 mode=1 rate=11000000 stretch=1 brightness=25 saturation=-31 change-during=0
round 118: 640x480 mode=1 rate=11000000 stretch=1 brightness=-8 saturation=82 change-during=1
[PASS] stop completed: round 118: 640x480 mode=1 rate=11000000 stretch=1 brightness=-8 saturation=82 change-during=1
round 119: 720x480 mode=1 rate=10000000 stretch=1 brightness=33 saturation=-74 change-during=2
[PASS] stop completed: round 119: 720x480 mode=1 rate=10000000 stretch=1 brightness=33 saturation=-74 change-during=2
round 120: 480x360 mode=0 rate=17000000 stretch=1 brightness=-5 saturation=-70 change-during=1
[PASS] stop completed: round 120: 480x360 mode=0 rate=17000000 stretch=1 brightness=-5 saturation=-70 change-during=1
round 121: 720x480 mode=1 rate=11000000 stretch=0 brightness=89 saturation=22 change-during=0
[PASS] stop completed: round 121: 720x480 mode=1 rate=11000000 stretch=0 brightness=89 saturation=22 change-during=0
round 122: 720x480 mode=0 rate=16000000 stretch=0 brightness=-96 saturation=61 change-during=0
[PASS] stop completed: round 122: 720x480 mode=0 rate=16000000 stretch=0 brightness=-96 saturation=61 change-during=0
round 123: 480x360 mode=0 rate=8000000 stretch=0 brightness=-75 saturation=13 change-during=2
[PASS] stop completed: round 123: 480x360 mode=0 rate=8000000 stretch=0 brightness=-75 saturation=13 change-during=2
round 124: 640x480 mode=1 rate=10000000 stretch=1 brightness=60 saturation=51 change-during=1
[PASS] stop completed: round 124: 640x480 mode=1 rate=10000000 stretch=1 brightness=60 saturation=51 change-during=1
round 125: 720x480 mode=0 rate=18000000 stretch=0 brightness=-8 saturation=-83 change-during=2
[PASS] stop completed: round 125: 720x480 mode=0 rate=18000000 stretch=0 brightness=-8 saturation=-83 change-during=2
round 126: 640x480 mode=1 rate=11000000 stretch=0 brightness=25 saturation=-85 change-during=0
[PASS] stop completed: round 126: 640x480 mode=1 rate=11000000 stretch=0 brightness=25 saturation=-85 change-during=0
round 127: 720x480 mode=0 rate=13000000 stretch=1 brightness=-65 saturation=-51 change-during=2
[PASS] stop completed: round 127: 720x480 mode=0 rate=13000000 stretch=1 brightness=-65 saturation=-51 change-during=2
round 128: 640x480 mode=1 rate=11000000 stretch=1 brightness=-40 saturation=-47 change-during=1
[PASS] stop completed: round 128: 640x480 mode=1 rate=11000000 stretch=1 brightness=-40 saturation=-47 change-during=1
round 129: 480x360 mode=0 rate=12000000 stretch=0 brightness=-87 saturation=75 change-during=2
[PASS] stop completed: round 129: 480x360 mode=0 rate=12000000 stretch=0 brightness=-87 saturation=75 change-during=2
round 130: 720x480 mode=0 rate=14000000 stretch=1 brightness=73 saturation=42 change-during=1
[PASS] stop completed: round 130: 720x480 mode=0 rate=14000000 stretch=1 brightness=73 saturation=42 change-during=1
round 131: 640x480 mode=1 rate=10000000 stretch=1 brightness=-48 saturation=-99 change-during=1
[PASS] stop completed: round 131: 640x480 mode=1 rate=10000000 stretch=1 brightness=-48 saturation=-99 change-during=1
round 132: 480x360 mode=0 rate=9000000 stretch=0 brightness=-77 saturation=-86 change-during=0
[PASS] stop completed: round 132: 480x360 mode=0 rate=9000000 stretch=0 brightness=-77 saturation=-86 change-during=0
round 133: 640x480 mode=1 rate=10000000 stretch=1 brightness=29 saturation=-57 change-during=1
[PASS] stop completed: round 133: 640x480 mode=1 rate=10000000 stretch=1 brightness=29 saturation=-57 change-during=1
round 134: 640x480 mode=1 rate=11000000 stretch=1 brightness=-74 saturation=95 change-during=2
[PASS] stop completed: round 134: 640x480 mode=1 rate=11000000 stretch=1 brightness=-74 saturation=95 change-during=2
round 135: 640x480 mode=0 rate=15000000 stretch=1 brightness=48 saturation=39 change-during=0
[PASS] stop completed: round 135: 640x480 mode=0 rate=15000000 stretch=1 brightness=48 saturation=39 change-during=0
round 136: 640x480 mode=0 rate=8000000 stretch=0 brightness=-44 saturation=-70 change-during=0
[PASS] stop completed: round 136: 640x480 mode=0 rate=8000000 stretch=0 brightness=-44 saturation=-70 change-during=0
round 137: 720x480 mode=0 rate=11000000 stretch=0 brightness=-11 saturation=87 change-during=1
[PASS] stop completed: round 137: 720x480 mode=0 rate=11000000 stretch=0 brightness=-11 saturation=87 change-during=1
round 138: 720x480 mode=0 rate=18000000 stretch=0 brightness=-41 saturation=41 change-during=1
[PASS] stop completed: round 138: 720x480 mode=0 rate=18000000 stretch=0 brightness=-41 saturation=41 change-during=1
round 139: 640x480 mode=1 rate=10000000 stretch=1 brightness=-58 saturation=32 change-during=1
[PASS] stop completed: round 139: 640x480 mode=1 rate=10000000 stretch=1 brightness=-58 saturation=32 change-during=1
round 140: 480x360 mode=0 rate=14000000 stretch=0 brightness=-19 saturation=-34 change-during=0
[PASS] stop completed: round 140: 480x360 mode=0 rate=14000000 stretch=0 brightness=-19 saturation=-34 change-during=0
round 141: 480x360 mode=0 rate=15000000 stretch=0 brightness=-16 saturation=8 change-during=1
[PASS] stop completed: round 141: 480x360 mode=0 rate=15000000 stretch=0 brightness=-16 saturation=8 change-during=1
round 142: 480x360 mode=0 rate=11000000 stretch=0 brightness=-90 saturation=-72 change-during=0
[PASS] stop completed: round 142: 480x360 mode=0 rate=11000000 stretch=0 brightness=-90 saturation=-72 change-during=0
round 143: 480x360 mode=0 rate=18000000 stretch=0 brightness=80 saturation=76 change-during=1
[PASS] stop completed: round 143: 480x360 mode=0 rate=18000000 stretch=0 brightness=80 saturation=76 change-during=1
round 144: 640x480 mode=1 rate=10000000 stretch=1 brightness=43 saturation=-25 change-during=0
[PASS] stop completed: round 144: 640x480 mode=1 rate=10000000 stretch=1 brightness=43 saturation=-25 change-during=0
round 145: 640x480 mode=0 rate=16000000 stretch=1 brightness=31 saturation=-97 change-during=2
[PASS] stop completed: round 145: 640x480 mode=0 rate=16000000 stretch=1 brightness=31 saturation=-97 change-during=2
round 146: 640x480 mode=1 rate=11000000 stretch=0 brightness=-93 saturation=71 change-during=2
[PASS] stop completed: round 146: 640x480 mode=1 rate=11000000 stretch=0 brightness=-93 saturation=71 change-during=2
round 147: 480x360 mode=0 rate=19000000 stretch=0 brightness=47 saturation=63 change-during=0
[PASS] stop completed: round 147: 480x360 mode=0 rate=19000000 stretch=0 brightness=47 saturation=63 change-during=0
round 148: 480x360 mode=0 rate=16000000 stretch=0 brightness=20 saturation=-49 change-during=0
[PASS] stop completed: round 148: 480x360 mode=0 rate=16000000 stretch=0 brightness=20 saturation=-49 change-during=0
round 149: 480x360 mode=0 rate=19000000 stretch=1 brightness=82 saturation=52 change-during=2
[PASS] stop completed: round 149: 480x360 mode=0 rate=19000000 stretch=1 brightness=82 saturation=52 change-during=2
round 150: 640x480 mode=0 rate=10000000 stretch=0 brightness=-31 saturation=-22 change-during=2
[PASS] stop completed: round 150: 640x480 mode=0 rate=10000000 stretch=0 brightness=-31 saturation=-22 change-during=2
hangs: 0
Device hangs in this test: 0
$ v4l2-ctl -d /dev/video0 -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/video0 -c video_bitrate_mode=1,video_bitrate=11250000,stretch_sd_input=0,brightness=0,saturation=0
--- dmesg step 2
[15158.699814] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[15158.766102] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[15158.844780] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[15158.987601] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[15159.041991] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[15159.044881] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[15159.044887] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[15159.044892] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[15159.044896] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[15159.357266] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[15159.376173] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[15159.376430] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[15159.381779] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[15159.382561] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[15159.383547] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[15159.522039] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[15159.799662] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 1
[15162.150736] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[15162.151037] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[15162.156366] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[15162.156907] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[15162.157333] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[15162.276586] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[15162.276589] elgato_gchd 1-2:1.0: analog mode now 576i, output 1
[15162.748298] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)

=== summary (T-107, 9054b8c T-107: first run without a hang (about 80 stops); second run with random settings)
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 1: 720x480 mode=1 rate=11000000 stretch=0 brightness=18 saturation=-36 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 2: 720x480 mode=0 rate=11000000 stretch=0 brightness=-14 saturation=-49 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 3: 480x360 mode=0 rate=12000000 stretch=1 brightness=24 saturation=51 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 4: 720x480 mode=1 rate=10000000 stretch=0 brightness=-6 saturation=52 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 5: 480x360 mode=0 rate=15000000 stretch=1 brightness=36 saturation=65 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 6: 480x360 mode=0 rate=8000000 stretch=1 brightness=14 saturation=33 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 7: 480x360 mode=0 rate=11000000 stretch=1 brightness=100 saturation=-82 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 8: 720x480 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=-33 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 9: 640x480 mode=0 rate=18000000 stretch=1 brightness=16 saturation=-83 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 10: 720x480 mode=1 rate=10000000 stretch=0 brightness=11 saturation=76 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 11: 480x360 mode=0 rate=15000000 stretch=0 brightness=12 saturation=-68 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 12: 720x480 mode=0 rate=16000000 stretch=0 brightness=9 saturation=-75 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 13: 720x480 mode=0 rate=17000000 stretch=0 brightness=-16 saturation=-31 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 14: 480x360 mode=0 rate=13000000 stretch=0 brightness=-9 saturation=90 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 15: 480x360 mode=0 rate=15000000 stretch=0 brightness=84 saturation=-9 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 16: 480x360 mode=0 rate=13000000 stretch=0 brightness=72 saturation=30 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 17: 720x480 mode=1 rate=11000000 stretch=1 brightness=-11 saturation=-17 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 18: 480x360 mode=0 rate=8000000 stretch=0 brightness=-9 saturation=92 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 19: 720x480 mode=1 rate=10000000 stretch=1 brightness=-38 saturation=10 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 20: 640x480 mode=0 rate=18000000 stretch=1 brightness=45 saturation=26 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 21: 640x480 mode=1 rate=10000000 stretch=0 brightness=36 saturation=-53 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 22: 480x360 mode=0 rate=19000000 stretch=1 brightness=-95 saturation=71 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 23: 640x480 mode=1 rate=11000000 stretch=0 brightness=-9 saturation=78 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 24: 480x360 mode=0 rate=10000000 stretch=0 brightness=41 saturation=-28 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 25: 640x480 mode=0 rate=11000000 stretch=1 brightness=-6 saturation=-83 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 26: 480x360 mode=0 rate=14000000 stretch=1 brightness=19 saturation=-8 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 27: 640x480 mode=0 rate=15000000 stretch=0 brightness=-17 saturation=87 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 28: 640x480 mode=1 rate=11000000 stretch=0 brightness=-82 saturation=-47 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 29: 640x480 mode=1 rate=10000000 stretch=1 brightness=-43 saturation=-41 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 30: 640x480 mode=1 rate=10000000 stretch=1 brightness=38 saturation=21 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 31: 480x360 mode=0 rate=17000000 stretch=1 brightness=78 saturation=-13 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 32: 720x480 mode=0 rate=10000000 stretch=0 brightness=-45 saturation=76 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 33: 480x360 mode=0 rate=11000000 stretch=1 brightness=96 saturation=-84 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 34: 480x360 mode=0 rate=11000000 stretch=0 brightness=-13 saturation=-52 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 35: 720x480 mode=1 rate=11000000 stretch=0 brightness=40 saturation=4 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 36: 720x480 mode=0 rate=16000000 stretch=0 brightness=24 saturation=39 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 37: 640x480 mode=1 rate=10000000 stretch=1 brightness=85 saturation=8 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 38: 480x360 mode=0 rate=17000000 stretch=1 brightness=-4 saturation=-96 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 39: 480x360 mode=0 rate=19000000 stretch=0 brightness=71 saturation=-2 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 40: 480x360 mode=0 rate=19000000 stretch=0 brightness=-30 saturation=79 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 41: 720x480 mode=1 rate=10000000 stretch=0 brightness=-60 saturation=77 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 42: 640x480 mode=0 rate=13000000 stretch=0 brightness=68 saturation=55 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 43: 720x480 mode=0 rate=18000000 stretch=1 brightness=38 saturation=-43 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 44: 640x480 mode=0 rate=10000000 stretch=0 brightness=12 saturation=1 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 45: 720x480 mode=1 rate=10000000 stretch=0 brightness=32 saturation=46 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 46: 720x480 mode=1 rate=11000000 stretch=0 brightness=64 saturation=89 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 47: 720x480 mode=0 rate=8000000 stretch=1 brightness=63 saturation=-62 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 48: 480x360 mode=0 rate=9000000 stretch=0 brightness=-29 saturation=46 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 49: 720x480 mode=1 rate=10000000 stretch=1 brightness=-52 saturation=17 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 50: 480x360 mode=0 rate=15000000 stretch=0 brightness=-51 saturation=39 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 51: 640x480 mode=0 rate=8000000 stretch=0 brightness=-18 saturation=-47 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 52: 480x360 mode=0 rate=14000000 stretch=1 brightness=-68 saturation=-48 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 53: 640x480 mode=0 rate=17000000 stretch=1 brightness=52 saturation=-54 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 54: 720x480 mode=0 rate=10000000 stretch=1 brightness=-83 saturation=56 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 55: 720x480 mode=1 rate=10000000 stretch=1 brightness=-67 saturation=-43 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 56: 720x480 mode=1 rate=11000000 stretch=0 brightness=-55 saturation=-31 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 57: 720x480 mode=1 rate=10000000 stretch=0 brightness=13 saturation=68 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 58: 640x480 mode=1 rate=10000000 stretch=1 brightness=5 saturation=44 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 59: 720x480 mode=0 rate=14000000 stretch=0 brightness=31 saturation=69 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 60: 640x480 mode=1 rate=11000000 stretch=0 brightness=-85 saturation=-36 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 61: 720x480 mode=0 rate=9000000 stretch=1 brightness=-99 saturation=22 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 62: 720x480 mode=1 rate=10000000 stretch=0 brightness=-26 saturation=-42 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 63: 640x480 mode=0 rate=10000000 stretch=0 brightness=-26 saturation=-21 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 64: 480x360 mode=0 rate=10000000 stretch=0 brightness=-66 saturation=-86 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 65: 480x360 mode=0 rate=10000000 stretch=1 brightness=-78 saturation=-53 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 66: 640x480 mode=0 rate=17000000 stretch=0 brightness=-85 saturation=-90 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 67: 480x360 mode=0 rate=15000000 stretch=0 brightness=-21 saturation=-58 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 68: 640x480 mode=1 rate=10000000 stretch=0 brightness=49 saturation=73 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 69: 720x480 mode=1 rate=11000000 stretch=1 brightness=-5 saturation=-90 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 70: 480x360 mode=0 rate=11000000 stretch=0 brightness=69 saturation=-75 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 71: 720x480 mode=0 rate=12000000 stretch=0 brightness=-31 saturation=5 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 72: 480x360 mode=0 rate=17000000 stretch=0 brightness=9 saturation=-27 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 73: 640x480 mode=1 rate=10000000 stretch=0 brightness=-97 saturation=-95 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 74: 720x480 mode=0 rate=14000000 stretch=0 brightness=-23 saturation=-91 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 75: 720x480 mode=0 rate=12000000 stretch=1 brightness=9 saturation=33 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 76: 640x480 mode=1 rate=11000000 stretch=1 brightness=66 saturation=95 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 77: 640x480 mode=0 rate=19000000 stretch=0 brightness=-2 saturation=-16 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 78: 480x360 mode=0 rate=15000000 stretch=1 brightness=89 saturation=4 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 79: 720x480 mode=1 rate=11000000 stretch=0 brightness=56 saturation=53 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 80: 640x480 mode=1 rate=10000000 stretch=1 brightness=-10 saturation=-92 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 81: 720x480 mode=1 rate=10000000 stretch=1 brightness=-49 saturation=11 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 82: 640x480 mode=0 rate=12000000 stretch=1 brightness=-96 saturation=-15 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 83: 480x360 mode=0 rate=15000000 stretch=0 brightness=-32 saturation=-65 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 84: 480x360 mode=0 rate=10000000 stretch=1 brightness=93 saturation=63 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 85: 480x360 mode=0 rate=18000000 stretch=1 brightness=-95 saturation=92 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 86: 480x360 mode=0 rate=8000000 stretch=1 brightness=84 saturation=0 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 87: 640x480 mode=1 rate=10000000 stretch=1 brightness=-100 saturation=86 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 88: 480x360 mode=0 rate=13000000 stretch=1 brightness=-25 saturation=94 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 89: 640x480 mode=1 rate=10000000 stretch=0 brightness=-78 saturation=-70 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 90: 720x480 mode=0 rate=11000000 stretch=0 brightness=-93 saturation=-19 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 91: 480x360 mode=0 rate=16000000 stretch=1 brightness=-69 saturation=-28 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 92: 720x480 mode=0 rate=8000000 stretch=1 brightness=-94 saturation=-84 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 93: 640x480 mode=0 rate=16000000 stretch=1 brightness=10 saturation=-39 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 94: 480x360 mode=0 rate=16000000 stretch=0 brightness=32 saturation=26 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 95: 720x480 mode=0 rate=18000000 stretch=0 brightness=68 saturation=36 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 96: 720x480 mode=0 rate=10000000 stretch=1 brightness=-70 saturation=-51 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 97: 720x480 mode=0 rate=16000000 stretch=0 brightness=76 saturation=-65 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 98: 480x360 mode=0 rate=18000000 stretch=0 brightness=68 saturation=-3 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 99: 640x480 mode=1 rate=10000000 stretch=0 brightness=89 saturation=-1 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 100: 720x480 mode=1 rate=10000000 stretch=0 brightness=35 saturation=97 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 101: 640x480 mode=0 rate=12000000 stretch=0 brightness=-79 saturation=-97 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 102: 640x480 mode=0 rate=13000000 stretch=1 brightness=-25 saturation=68 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 103: 640x480 mode=0 rate=11000000 stretch=1 brightness=91 saturation=-66 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 104: 480x360 mode=0 rate=11000000 stretch=0 brightness=-34 saturation=-17 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 105: 640x480 mode=0 rate=19000000 stretch=1 brightness=78 saturation=80 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 106: 640x480 mode=1 rate=10000000 stretch=1 brightness=-34 saturation=15 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 107: 720x480 mode=0 rate=9000000 stretch=0 brightness=90 saturation=89 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 108: 720x480 mode=1 rate=11000000 stretch=0 brightness=-36 saturation=59 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 109: 720x480 mode=1 rate=11000000 stretch=0 brightness=70 saturation=91 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 110: 640x480 mode=0 rate=11000000 stretch=1 brightness=-17 saturation=-100 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 111: 480x360 mode=0 rate=10000000 stretch=1 brightness=-16 saturation=-54 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 112: 720x480 mode=1 rate=10000000 stretch=1 brightness=-8 saturation=-63 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 113: 480x360 mode=0 rate=18000000 stretch=0 brightness=-45 saturation=97 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 114: 640x480 mode=0 rate=18000000 stretch=1 brightness=97 saturation=-28 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 115: 640x480 mode=0 rate=8000000 stretch=0 brightness=-94 saturation=-31 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 116: 640x480 mode=1 rate=10000000 stretch=1 brightness=-77 saturation=-4 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 117: 640x480 mode=1 rate=11000000 stretch=1 brightness=25 saturation=-31 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 118: 640x480 mode=1 rate=11000000 stretch=1 brightness=-8 saturation=82 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 119: 720x480 mode=1 rate=10000000 stretch=1 brightness=33 saturation=-74 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 120: 480x360 mode=0 rate=17000000 stretch=1 brightness=-5 saturation=-70 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 121: 720x480 mode=1 rate=11000000 stretch=0 brightness=89 saturation=22 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 122: 720x480 mode=0 rate=16000000 stretch=0 brightness=-96 saturation=61 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 123: 480x360 mode=0 rate=8000000 stretch=0 brightness=-75 saturation=13 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 124: 640x480 mode=1 rate=10000000 stretch=1 brightness=60 saturation=51 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 125: 720x480 mode=0 rate=18000000 stretch=0 brightness=-8 saturation=-83 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 126: 640x480 mode=1 rate=11000000 stretch=0 brightness=25 saturation=-85 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 127: 720x480 mode=0 rate=13000000 stretch=1 brightness=-65 saturation=-51 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 128: 640x480 mode=1 rate=11000000 stretch=1 brightness=-40 saturation=-47 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 129: 480x360 mode=0 rate=12000000 stretch=0 brightness=-87 saturation=75 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 130: 720x480 mode=0 rate=14000000 stretch=1 brightness=73 saturation=42 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 131: 640x480 mode=1 rate=10000000 stretch=1 brightness=-48 saturation=-99 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 132: 480x360 mode=0 rate=9000000 stretch=0 brightness=-77 saturation=-86 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 133: 640x480 mode=1 rate=10000000 stretch=1 brightness=29 saturation=-57 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 134: 640x480 mode=1 rate=11000000 stretch=1 brightness=-74 saturation=95 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 135: 640x480 mode=0 rate=15000000 stretch=1 brightness=48 saturation=39 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 136: 640x480 mode=0 rate=8000000 stretch=0 brightness=-44 saturation=-70 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 137: 720x480 mode=0 rate=11000000 stretch=0 brightness=-11 saturation=87 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 138: 720x480 mode=0 rate=18000000 stretch=0 brightness=-41 saturation=41 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 139: 640x480 mode=1 rate=10000000 stretch=1 brightness=-58 saturation=32 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 140: 480x360 mode=0 rate=14000000 stretch=0 brightness=-19 saturation=-34 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 141: 480x360 mode=0 rate=15000000 stretch=0 brightness=-16 saturation=8 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 142: 480x360 mode=0 rate=11000000 stretch=0 brightness=-90 saturation=-72 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 143: 480x360 mode=0 rate=18000000 stretch=0 brightness=80 saturation=76 change-during=1
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 144: 640x480 mode=1 rate=10000000 stretch=1 brightness=43 saturation=-25 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 145: 640x480 mode=0 rate=16000000 stretch=1 brightness=31 saturation=-97 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 146: 640x480 mode=1 rate=11000000 stretch=0 brightness=-93 saturation=71 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 147: 480x360 mode=0 rate=19000000 stretch=0 brightness=47 saturation=63 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 148: 480x360 mode=0 rate=16000000 stretch=0 brightness=20 saturation=-49 change-during=0
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 149: 480x360 mode=0 rate=19000000 stretch=1 brightness=82 saturation=52 change-during=2
PASS | step 2 150 rounds with random settings (PAL) | stop completed: round 150: 640x480 mode=0 rate=10000000 stretch=0 brightness=-31 saturation=-22 change-during=2
