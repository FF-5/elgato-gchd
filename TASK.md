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

- T-107 second run (9054b8c): no hang in 150 automatic rounds with a PAL
  source and random output size (also 480x360, the scaled output),
  bitrate mode and value, stretch and picture settings, a third of them
  changing the bitrate or saturation while capturing. With the first run
  about 230 stops without a hang. The settings alone do not cause it.
  Common to the three hangs: late in long deep runs (40-60 minutes of
  use; the PAL half always comes second). Third run: a 90-minute soak
  (rounds as before, every 10th a 3-minute capture, minutes logged).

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

Third run of `tools/tests/T-107.sh`: 90 minutes of automatic rounds (as
the second run, every 10th round a 3-minute capture); each round logs the
minutes since the start, a hang records them and asks for a replug.

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-107.sh > tests/T-107.sh
bash gchd-test.sh T-107 --branch feat/stop-diag
```

Needs a PAL source (576i) on composite showing a picture that stays.

## Maintainer comments

gchd-test T-107 20261129-010321 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-107-20261129-010321.log
== build
$ git fetch -q origin
$ git checkout -q feat/stop-diag
$ git pull -q --ff-only
commit: bd08914 T-107: second run without a hang (150 random rounds); third run: 90-minute soak
commit: bd08914 T-107: second run without a hang (150 random rounds); third run: 90-minute soak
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

PROMPT: PAL source (576i) on composite, showing a picture that stays (a menu). Unplug the Elgato and plug it in again; wait 5 s. The test then runs 90 minutes without you.
$ v4l2-ctl -d /dev/video0 -i 2
Video input set to 2 (Composite: Camera, no signal)
--- dmesg step 1
[16042.417243] usbcore: deregistering interface driver elgato_gchd
[16042.447098] elgato_gchd 1-2:1.0: hardware shutdown done (state 0x0001 before, 0x0012 now)
[16052.863635] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[16052.863667] usbcore: registered new interface driver elgato_gchd
[16060.540188] usb 1-2: USB disconnect, device number 22
[16066.752931] usb 1-2: new high-speed USB device number 23 using xhci_hcd
[16067.143094] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[16067.143116] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[16067.143123] usb 1-2: Product: GameCapture HD
[16067.143128] usb 1-2: Manufacturer: Elgato
[16067.143131] usb 1-2: SerialNumber: 04107F1267
[16067.149684] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[16067.151315] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[16069.562362] elgato_gchd 1-2:1.0: input switch requested: old=2 new=2 hw_initialized=0 streaming=0

=== step 2: 90 minutes of rounds with random settings (PAL)
minute 0, round 1 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=85 saturation=16 change-during=2
[PASS] stop completed: minute 0, round 1 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=85 saturation=16 change-during=2
minute 0, round 2 (long=0): 720x480 mode=0 rate=13000000 stretch=1 brightness=-32 saturation=64 change-during=0
[PASS] stop completed: minute 0, round 2 (long=0): 720x480 mode=0 rate=13000000 stretch=1 brightness=-32 saturation=64 change-during=0
minute 0, round 3 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-22 saturation=20 change-during=2
[PASS] stop completed: minute 0, round 3 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-22 saturation=20 change-during=2
minute 0, round 4 (long=0): 480x360 mode=0 rate=13000000 stretch=1 brightness=79 saturation=12 change-during=0
[PASS] stop completed: minute 0, round 4 (long=0): 480x360 mode=0 rate=13000000 stretch=1 brightness=79 saturation=12 change-during=0
minute 0, round 5 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-88 saturation=-25 change-during=2
[PASS] stop completed: minute 0, round 5 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-88 saturation=-25 change-during=2
minute 0, round 6 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=6 saturation=-1 change-during=2
[PASS] stop completed: minute 0, round 6 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=6 saturation=-1 change-during=2
minute 1, round 7 (long=0): 480x360 mode=0 rate=19000000 stretch=0 brightness=98 saturation=-96 change-during=1
[PASS] stop completed: minute 1, round 7 (long=0): 480x360 mode=0 rate=19000000 stretch=0 brightness=98 saturation=-96 change-during=1
minute 1, round 8 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-100 saturation=89 change-during=0
[PASS] stop completed: minute 1, round 8 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-100 saturation=89 change-during=0
minute 1, round 9 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=65 saturation=14 change-during=2
[PASS] stop completed: minute 1, round 9 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=65 saturation=14 change-during=2
minute 1, round 10 (long=1): 720x480 mode=0 rate=10000000 stretch=1 brightness=-60 saturation=-2 change-during=2
[PASS] stop completed: minute 1, round 10 (long=1): 720x480 mode=0 rate=10000000 stretch=1 brightness=-60 saturation=-2 change-during=2
minute 4, round 11 (long=0): 640x480 mode=0 rate=18000000 stretch=1 brightness=-68 saturation=91 change-during=1
[PASS] stop completed: minute 4, round 11 (long=0): 640x480 mode=0 rate=18000000 stretch=1 brightness=-68 saturation=91 change-during=1
minute 4, round 12 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-29 saturation=-3 change-during=2
[PASS] stop completed: minute 4, round 12 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-29 saturation=-3 change-during=2
minute 4, round 13 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=-70 saturation=20 change-during=1
[PASS] stop completed: minute 4, round 13 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=-70 saturation=20 change-during=1
minute 5, round 14 (long=0): 480x360 mode=0 rate=10000000 stretch=0 brightness=-4 saturation=-65 change-during=0
[PASS] stop completed: minute 5, round 14 (long=0): 480x360 mode=0 rate=10000000 stretch=0 brightness=-4 saturation=-65 change-during=0
minute 5, round 15 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=0 change-during=2
[PASS] stop completed: minute 5, round 15 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=0 change-during=2
minute 5, round 16 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=-100 saturation=20 change-during=0
[PASS] stop completed: minute 5, round 16 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=-100 saturation=20 change-during=0
minute 5, round 17 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-17 saturation=46 change-during=2
[PASS] stop completed: minute 5, round 17 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-17 saturation=46 change-during=2
minute 5, round 18 (long=0): 640x480 mode=0 rate=15000000 stretch=1 brightness=-7 saturation=95 change-during=2
[PASS] stop completed: minute 5, round 18 (long=0): 640x480 mode=0 rate=15000000 stretch=1 brightness=-7 saturation=95 change-during=2
minute 6, round 19 (long=0): 480x360 mode=0 rate=14000000 stretch=1 brightness=45 saturation=-34 change-during=1
[PASS] stop completed: minute 6, round 19 (long=0): 480x360 mode=0 rate=14000000 stretch=1 brightness=45 saturation=-34 change-during=1
minute 6, round 20 (long=1): 480x360 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=-6 change-during=0
[PASS] stop completed: minute 6, round 20 (long=1): 480x360 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=-6 change-during=0
minute 9, round 21 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-54 saturation=-9 change-during=1
[PASS] stop completed: minute 9, round 21 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-54 saturation=-9 change-during=1
minute 9, round 22 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=24 saturation=12 change-during=2
[PASS] stop completed: minute 9, round 22 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=24 saturation=12 change-during=2
minute 9, round 23 (long=0): 720x480 mode=0 rate=19000000 stretch=0 brightness=92 saturation=64 change-during=1
[PASS] stop completed: minute 9, round 23 (long=0): 720x480 mode=0 rate=19000000 stretch=0 brightness=92 saturation=64 change-during=1
minute 9, round 24 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-55 saturation=97 change-during=2
[PASS] stop completed: minute 9, round 24 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-55 saturation=97 change-during=2
minute 9, round 25 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=53 saturation=-89 change-during=0
[PASS] stop completed: minute 9, round 25 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=53 saturation=-89 change-during=0
minute 10, round 26 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-60 saturation=-54 change-during=0
[PASS] stop completed: minute 10, round 26 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-60 saturation=-54 change-during=0
minute 10, round 27 (long=0): 720x480 mode=0 rate=12000000 stretch=1 brightness=-11 saturation=43 change-during=1
[PASS] stop completed: minute 10, round 27 (long=0): 720x480 mode=0 rate=12000000 stretch=1 brightness=-11 saturation=43 change-during=1
minute 10, round 28 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=89 saturation=-51 change-during=1
[PASS] stop completed: minute 10, round 28 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=89 saturation=-51 change-during=1
minute 10, round 29 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=55 saturation=18 change-during=2
[PASS] stop completed: minute 10, round 29 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=55 saturation=18 change-during=2
minute 10, round 30 (long=1): 720x480 mode=0 rate=15000000 stretch=0 brightness=84 saturation=-49 change-during=1
[PASS] stop completed: minute 10, round 30 (long=1): 720x480 mode=0 rate=15000000 stretch=0 brightness=84 saturation=-49 change-during=1
minute 13, round 31 (long=0): 640x480 mode=0 rate=18000000 stretch=1 brightness=-56 saturation=59 change-during=0
[PASS] stop completed: minute 13, round 31 (long=0): 640x480 mode=0 rate=18000000 stretch=1 brightness=-56 saturation=59 change-during=0
minute 14, round 32 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=13 saturation=99 change-during=2
[PASS] stop completed: minute 14, round 32 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=13 saturation=99 change-during=2
minute 14, round 33 (long=0): 480x360 mode=0 rate=13000000 stretch=1 brightness=-29 saturation=-68 change-during=0
[PASS] stop completed: minute 14, round 33 (long=0): 480x360 mode=0 rate=13000000 stretch=1 brightness=-29 saturation=-68 change-during=0
minute 14, round 34 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-48 saturation=73 change-during=1
[PASS] stop completed: minute 14, round 34 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-48 saturation=73 change-during=1
minute 14, round 35 (long=0): 720x480 mode=0 rate=13000000 stretch=0 brightness=63 saturation=-36 change-during=2
[PASS] stop completed: minute 14, round 35 (long=0): 720x480 mode=0 rate=13000000 stretch=0 brightness=63 saturation=-36 change-during=2
minute 14, round 36 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-90 saturation=53 change-during=0
[PASS] stop completed: minute 14, round 36 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-90 saturation=53 change-during=0
minute 14, round 37 (long=0): 480x360 mode=0 rate=10000000 stretch=0 brightness=-68 saturation=92 change-during=0
[PASS] stop completed: minute 14, round 37 (long=0): 480x360 mode=0 rate=10000000 stretch=0 brightness=-68 saturation=92 change-during=0
minute 15, round 38 (long=0): 640x480 mode=0 rate=17000000 stretch=0 brightness=-89 saturation=-95 change-during=1
[PASS] stop completed: minute 15, round 38 (long=0): 640x480 mode=0 rate=17000000 stretch=0 brightness=-89 saturation=-95 change-during=1
minute 15, round 39 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=80 saturation=1 change-during=1
[PASS] stop completed: minute 15, round 39 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=80 saturation=1 change-during=1
minute 15, round 40 (long=1): 480x360 mode=0 rate=11000000 stretch=0 brightness=-25 saturation=98 change-during=0
[PASS] stop completed: minute 15, round 40 (long=1): 480x360 mode=0 rate=11000000 stretch=0 brightness=-25 saturation=98 change-during=0
minute 18, round 41 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-28 saturation=38 change-during=2
[PASS] stop completed: minute 18, round 41 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-28 saturation=38 change-during=2
minute 18, round 42 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=79 saturation=-56 change-during=0
[PASS] stop completed: minute 18, round 42 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=79 saturation=-56 change-during=0
minute 18, round 43 (long=0): 480x360 mode=0 rate=11000000 stretch=0 brightness=-27 saturation=41 change-during=0
[PASS] stop completed: minute 18, round 43 (long=0): 480x360 mode=0 rate=11000000 stretch=0 brightness=-27 saturation=41 change-during=0
minute 19, round 44 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-42 saturation=-27 change-during=0
[PASS] stop completed: minute 19, round 44 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-42 saturation=-27 change-during=0
minute 19, round 45 (long=0): 640x480 mode=0 rate=19000000 stretch=0 brightness=-36 saturation=27 change-during=1
[PASS] stop completed: minute 19, round 45 (long=0): 640x480 mode=0 rate=19000000 stretch=0 brightness=-36 saturation=27 change-during=1
minute 19, round 46 (long=0): 640x480 mode=0 rate=16000000 stretch=1 brightness=62 saturation=8 change-during=2
[PASS] stop completed: minute 19, round 46 (long=0): 640x480 mode=0 rate=16000000 stretch=1 brightness=62 saturation=8 change-during=2
minute 19, round 47 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=65 saturation=-12 change-during=2
[PASS] stop completed: minute 19, round 47 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=65 saturation=-12 change-during=2
minute 19, round 48 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-70 saturation=-93 change-during=2
[PASS] stop completed: minute 19, round 48 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-70 saturation=-93 change-during=2
minute 19, round 49 (long=0): 480x360 mode=0 rate=17000000 stretch=0 brightness=25 saturation=-29 change-during=0
[PASS] stop completed: minute 19, round 49 (long=0): 480x360 mode=0 rate=17000000 stretch=0 brightness=25 saturation=-29 change-during=0
minute 20, round 50 (long=1): 720x480 mode=1 rate=11000000 stretch=0 brightness=46 saturation=1 change-during=0
[PASS] stop completed: minute 20, round 50 (long=1): 720x480 mode=1 rate=11000000 stretch=0 brightness=46 saturation=1 change-during=0
minute 23, round 51 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=74 saturation=-79 change-during=0
[PASS] stop completed: minute 23, round 51 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=74 saturation=-79 change-during=0
minute 23, round 52 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-93 saturation=29 change-during=0
[PASS] stop completed: minute 23, round 52 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-93 saturation=29 change-during=0
minute 23, round 53 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-54 saturation=-76 change-during=2
[PASS] stop completed: minute 23, round 53 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-54 saturation=-76 change-during=2
minute 23, round 54 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=73 saturation=-6 change-during=0
[PASS] stop completed: minute 23, round 54 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=73 saturation=-6 change-during=0
minute 23, round 55 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=-28 saturation=-62 change-during=2
[PASS] stop completed: minute 23, round 55 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=-28 saturation=-62 change-during=2
minute 24, round 56 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-23 saturation=-55 change-during=1
[PASS] stop completed: minute 24, round 56 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-23 saturation=-55 change-during=1
minute 24, round 57 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=14 saturation=-62 change-during=0
[PASS] stop completed: minute 24, round 57 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=14 saturation=-62 change-during=0
minute 24, round 58 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-70 saturation=-88 change-during=2
[PASS] stop completed: minute 24, round 58 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-70 saturation=-88 change-during=2
minute 24, round 59 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=-43 saturation=44 change-during=1
[PASS] stop completed: minute 24, round 59 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=-43 saturation=44 change-during=1
minute 24, round 60 (long=1): 720x480 mode=0 rate=13000000 stretch=0 brightness=35 saturation=4 change-during=2
[PASS] stop completed: minute 24, round 60 (long=1): 720x480 mode=0 rate=13000000 stretch=0 brightness=35 saturation=4 change-during=2
minute 27, round 61 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-27 saturation=-89 change-during=2
[PASS] stop completed: minute 27, round 61 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-27 saturation=-89 change-during=2
minute 27, round 62 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=67 saturation=70 change-during=0
[PASS] stop completed: minute 27, round 62 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=67 saturation=70 change-during=0
minute 28, round 63 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-83 saturation=38 change-during=0
[PASS] stop completed: minute 28, round 63 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-83 saturation=38 change-during=0
minute 28, round 64 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-51 saturation=-62 change-during=1
[PASS] stop completed: minute 28, round 64 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-51 saturation=-62 change-during=1
minute 28, round 65 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-11 saturation=-29 change-during=1
[PASS] stop completed: minute 28, round 65 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-11 saturation=-29 change-during=1
minute 28, round 66 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=60 saturation=-2 change-during=1
[PASS] stop completed: minute 28, round 66 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=60 saturation=-2 change-during=1
minute 28, round 67 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=86 saturation=93 change-during=1
[PASS] stop completed: minute 28, round 67 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=86 saturation=93 change-during=1
minute 29, round 68 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=63 saturation=43 change-during=2
[PASS] stop completed: minute 29, round 68 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=63 saturation=43 change-during=2
minute 29, round 69 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-50 saturation=-95 change-during=2
[PASS] stop completed: minute 29, round 69 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-50 saturation=-95 change-during=2
minute 29, round 70 (long=1): 480x360 mode=0 rate=13000000 stretch=1 brightness=91 saturation=-6 change-during=0
[PASS] stop completed: minute 29, round 70 (long=1): 480x360 mode=0 rate=13000000 stretch=1 brightness=91 saturation=-6 change-during=0
minute 32, round 71 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=72 saturation=-58 change-during=0
[PASS] stop completed: minute 32, round 71 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=72 saturation=-58 change-during=0
minute 32, round 72 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-39 saturation=-68 change-during=2
[PASS] stop completed: minute 32, round 72 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-39 saturation=-68 change-during=2
minute 32, round 73 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=22 saturation=39 change-during=2
[PASS] stop completed: minute 32, round 73 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=22 saturation=39 change-during=2
minute 32, round 74 (long=0): 480x360 mode=0 rate=8000000 stretch=0 brightness=75 saturation=-66 change-during=0
[PASS] stop completed: minute 32, round 74 (long=0): 480x360 mode=0 rate=8000000 stretch=0 brightness=75 saturation=-66 change-during=0
minute 33, round 75 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-59 saturation=-20 change-during=1
[PASS] stop completed: minute 33, round 75 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-59 saturation=-20 change-during=1
minute 33, round 76 (long=0): 720x480 mode=0 rate=19000000 stretch=0 brightness=55 saturation=94 change-during=0
[PASS] stop completed: minute 33, round 76 (long=0): 720x480 mode=0 rate=19000000 stretch=0 brightness=55 saturation=94 change-during=0
minute 33, round 77 (long=0): 720x480 mode=0 rate=10000000 stretch=0 brightness=56 saturation=13 change-during=2
[PASS] stop completed: minute 33, round 77 (long=0): 720x480 mode=0 rate=10000000 stretch=0 brightness=56 saturation=13 change-during=2
minute 33, round 78 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-53 saturation=80 change-during=1
[PASS] stop completed: minute 33, round 78 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-53 saturation=80 change-during=1
minute 33, round 79 (long=0): 480x360 mode=0 rate=8000000 stretch=1 brightness=-7 saturation=96 change-during=1
[PASS] stop completed: minute 33, round 79 (long=0): 480x360 mode=0 rate=8000000 stretch=1 brightness=-7 saturation=96 change-during=1
minute 33, round 80 (long=1): 480x360 mode=0 rate=17000000 stretch=0 brightness=-59 saturation=-2 change-during=0
[PASS] stop completed: minute 33, round 80 (long=1): 480x360 mode=0 rate=17000000 stretch=0 brightness=-59 saturation=-2 change-during=0
minute 37, round 81 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-66 saturation=-30 change-during=2
[PASS] stop completed: minute 37, round 81 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-66 saturation=-30 change-during=2
minute 37, round 82 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=63 saturation=70 change-during=2
[PASS] stop completed: minute 37, round 82 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=63 saturation=70 change-during=2
minute 37, round 83 (long=0): 480x360 mode=0 rate=10000000 stretch=1 brightness=92 saturation=63 change-during=2
[PASS] stop completed: minute 37, round 83 (long=0): 480x360 mode=0 rate=10000000 stretch=1 brightness=92 saturation=63 change-during=2
minute 37, round 84 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-37 saturation=70 change-during=2
[PASS] stop completed: minute 37, round 84 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-37 saturation=70 change-during=2
minute 37, round 85 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=-31 saturation=72 change-during=2
[PASS] stop completed: minute 37, round 85 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=-31 saturation=72 change-during=2
minute 37, round 86 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=53 saturation=-31 change-during=0
[PASS] stop completed: minute 37, round 86 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=53 saturation=-31 change-during=0
minute 38, round 87 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=-4 saturation=48 change-during=1
[PASS] stop completed: minute 38, round 87 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=-4 saturation=48 change-during=1
minute 38, round 88 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-87 saturation=62 change-during=0
[PASS] stop completed: minute 38, round 88 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-87 saturation=62 change-during=0
minute 38, round 89 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=41 saturation=13 change-during=0
[PASS] stop completed: minute 38, round 89 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=41 saturation=13 change-during=0
minute 38, round 90 (long=1): 480x360 mode=0 rate=17000000 stretch=1 brightness=-76 saturation=-80 change-during=1
[PASS] stop completed: minute 38, round 90 (long=1): 480x360 mode=0 rate=17000000 stretch=1 brightness=-76 saturation=-80 change-during=1
minute 41, round 91 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-5 saturation=65 change-during=0
[PASS] stop completed: minute 41, round 91 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-5 saturation=65 change-during=0
minute 41, round 92 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-56 saturation=40 change-during=2
[PASS] stop completed: minute 41, round 92 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-56 saturation=40 change-during=2
minute 42, round 93 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-74 saturation=52 change-during=1
[PASS] stop completed: minute 42, round 93 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-74 saturation=52 change-during=1
minute 42, round 94 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-52 saturation=-5 change-during=0
[PASS] stop completed: minute 42, round 94 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-52 saturation=-5 change-during=0
minute 42, round 95 (long=0): 720x480 mode=0 rate=9000000 stretch=1 brightness=74 saturation=-75 change-during=2
[PASS] stop completed: minute 42, round 95 (long=0): 720x480 mode=0 rate=9000000 stretch=1 brightness=74 saturation=-75 change-during=2
minute 42, round 96 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=-61 saturation=23 change-during=1
[PASS] stop completed: minute 42, round 96 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=-61 saturation=23 change-during=1
minute 42, round 97 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=16 saturation=-5 change-during=1
[PASS] stop completed: minute 42, round 97 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=16 saturation=-5 change-during=1
minute 42, round 98 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=79 saturation=87 change-during=0
[PASS] stop completed: minute 42, round 98 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=79 saturation=87 change-during=0
minute 43, round 99 (long=0): 480x360 mode=0 rate=14000000 stretch=0 brightness=-36 saturation=-62 change-during=1
[PASS] stop completed: minute 43, round 99 (long=0): 480x360 mode=0 rate=14000000 stretch=0 brightness=-36 saturation=-62 change-during=1
minute 43, round 100 (long=1): 480x360 mode=0 rate=16000000 stretch=0 brightness=-51 saturation=-56 change-during=2
[PASS] stop completed: minute 43, round 100 (long=1): 480x360 mode=0 rate=16000000 stretch=0 brightness=-51 saturation=-56 change-during=2
minute 46, round 101 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=-20 saturation=76 change-during=2
[PASS] stop completed: minute 46, round 101 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=-20 saturation=76 change-during=2
minute 46, round 102 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=70 saturation=-51 change-during=1
[PASS] stop completed: minute 46, round 102 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=70 saturation=-51 change-during=1
minute 46, round 103 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-47 saturation=88 change-during=0
[PASS] stop completed: minute 46, round 103 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-47 saturation=88 change-during=0
minute 46, round 104 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=11 saturation=-36 change-during=1
[PASS] stop completed: minute 46, round 104 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=11 saturation=-36 change-during=1
minute 47, round 105 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=100 saturation=90 change-during=2
[PASS] stop completed: minute 47, round 105 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=100 saturation=90 change-during=2
minute 47, round 106 (long=0): 720x480 mode=0 rate=16000000 stretch=1 brightness=-68 saturation=-48 change-during=1
[PASS] stop completed: minute 47, round 106 (long=0): 720x480 mode=0 rate=16000000 stretch=1 brightness=-68 saturation=-48 change-during=1
minute 47, round 107 (long=0): 640x480 mode=0 rate=14000000 stretch=0 brightness=-74 saturation=-57 change-during=1
[PASS] stop completed: minute 47, round 107 (long=0): 640x480 mode=0 rate=14000000 stretch=0 brightness=-74 saturation=-57 change-during=1
minute 47, round 108 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=33 saturation=-83 change-during=0
[PASS] stop completed: minute 47, round 108 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=33 saturation=-83 change-during=0
minute 47, round 109 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=63 saturation=87 change-during=2
[PASS] stop completed: minute 47, round 109 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=63 saturation=87 change-during=2
minute 47, round 110 (long=1): 720x480 mode=0 rate=9000000 stretch=1 brightness=-20 saturation=-67 change-during=1
[PASS] stop completed: minute 47, round 110 (long=1): 720x480 mode=0 rate=9000000 stretch=1 brightness=-20 saturation=-67 change-during=1
minute 50, round 111 (long=0): 640x480 mode=0 rate=16000000 stretch=0 brightness=-67 saturation=96 change-during=1
[PASS] stop completed: minute 50, round 111 (long=0): 640x480 mode=0 rate=16000000 stretch=0 brightness=-67 saturation=96 change-during=1
minute 51, round 112 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-28 saturation=-93 change-during=2
[PASS] stop completed: minute 51, round 112 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-28 saturation=-93 change-during=2
minute 51, round 113 (long=0): 640x480 mode=0 rate=14000000 stretch=1 brightness=-100 saturation=18 change-during=0
[PASS] stop completed: minute 51, round 113 (long=0): 640x480 mode=0 rate=14000000 stretch=1 brightness=-100 saturation=18 change-during=0
minute 51, round 114 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-44 saturation=-35 change-during=1
[PASS] stop completed: minute 51, round 114 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-44 saturation=-35 change-during=1
minute 51, round 115 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=63 saturation=-50 change-during=1
[PASS] stop completed: minute 51, round 115 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=63 saturation=-50 change-during=1
minute 51, round 116 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-5 saturation=94 change-during=0
[PASS] stop completed: minute 51, round 116 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-5 saturation=94 change-during=0
minute 52, round 117 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-52 saturation=-77 change-during=1
[PASS] stop completed: minute 52, round 117 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-52 saturation=-77 change-during=1
minute 52, round 118 (long=0): 720x480 mode=0 rate=17000000 stretch=0 brightness=80 saturation=96 change-during=2
[PASS] stop completed: minute 52, round 118 (long=0): 720x480 mode=0 rate=17000000 stretch=0 brightness=80 saturation=96 change-during=2
minute 52, round 119 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-40 saturation=-78 change-during=1
[PASS] stop completed: minute 52, round 119 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-40 saturation=-78 change-during=1
minute 52, round 120 (long=1): 640x480 mode=0 rate=14000000 stretch=0 brightness=-24 saturation=82 change-during=1
[PASS] stop completed: minute 52, round 120 (long=1): 640x480 mode=0 rate=14000000 stretch=0 brightness=-24 saturation=82 change-during=1
minute 55, round 121 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=54 saturation=-60 change-during=2
[PASS] stop completed: minute 55, round 121 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=54 saturation=-60 change-during=2
minute 55, round 122 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=-71 saturation=73 change-during=1
[PASS] stop completed: minute 55, round 122 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=-71 saturation=73 change-during=1
minute 55, round 123 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=-93 saturation=-96 change-during=1
[PASS] stop completed: minute 55, round 123 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=-93 saturation=-96 change-during=1
minute 56, round 124 (long=0): 480x360 mode=0 rate=8000000 stretch=1 brightness=59 saturation=-34 change-during=0
[PASS] stop completed: minute 56, round 124 (long=0): 480x360 mode=0 rate=8000000 stretch=1 brightness=59 saturation=-34 change-during=0
minute 56, round 125 (long=0): 720x480 mode=0 rate=13000000 stretch=0 brightness=-56 saturation=14 change-during=0
[PASS] stop completed: minute 56, round 125 (long=0): 720x480 mode=0 rate=13000000 stretch=0 brightness=-56 saturation=14 change-during=0
minute 56, round 126 (long=0): 480x360 mode=0 rate=18000000 stretch=1 brightness=30 saturation=-79 change-during=2
[PASS] stop completed: minute 56, round 126 (long=0): 480x360 mode=0 rate=18000000 stretch=1 brightness=30 saturation=-79 change-during=2
minute 56, round 127 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-20 saturation=-85 change-during=2
[PASS] stop completed: minute 56, round 127 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-20 saturation=-85 change-during=2
minute 56, round 128 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-87 saturation=-37 change-during=1
[PASS] stop completed: minute 56, round 128 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-87 saturation=-37 change-during=1
minute 57, round 129 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-94 saturation=-51 change-during=0
[PASS] stop completed: minute 57, round 129 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-94 saturation=-51 change-during=0
minute 57, round 130 (long=1): 720x480 mode=1 rate=10000000 stretch=1 brightness=-24 saturation=54 change-during=2
[PASS] stop completed: minute 57, round 130 (long=1): 720x480 mode=1 rate=10000000 stretch=1 brightness=-24 saturation=54 change-during=2
minute 60, round 131 (long=0): 480x360 mode=0 rate=14000000 stretch=0 brightness=6 saturation=-35 change-during=0
[PASS] stop completed: minute 60, round 131 (long=0): 480x360 mode=0 rate=14000000 stretch=0 brightness=6 saturation=-35 change-during=0
minute 60, round 132 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-8 saturation=84 change-during=1
[PASS] stop completed: minute 60, round 132 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-8 saturation=84 change-during=1
minute 60, round 133 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-28 saturation=72 change-during=1
[PASS] stop completed: minute 60, round 133 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-28 saturation=72 change-during=1
minute 60, round 134 (long=0): 720x480 mode=0 rate=11000000 stretch=1 brightness=-30 saturation=2 change-during=0
[PASS] stop completed: minute 60, round 134 (long=0): 720x480 mode=0 rate=11000000 stretch=1 brightness=-30 saturation=2 change-during=0
minute 60, round 135 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-73 saturation=-86 change-during=2
[PASS] stop completed: minute 60, round 135 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-73 saturation=-86 change-during=2
minute 61, round 136 (long=0): 480x360 mode=0 rate=18000000 stretch=1 brightness=-51 saturation=-20 change-during=0
[PASS] stop completed: minute 61, round 136 (long=0): 480x360 mode=0 rate=18000000 stretch=1 brightness=-51 saturation=-20 change-during=0
minute 61, round 137 (long=0): 480x360 mode=0 rate=14000000 stretch=1 brightness=88 saturation=-36 change-during=2
[PASS] stop completed: minute 61, round 137 (long=0): 480x360 mode=0 rate=14000000 stretch=1 brightness=88 saturation=-36 change-during=2
minute 61, round 138 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=-57 saturation=13 change-during=1
[PASS] stop completed: minute 61, round 138 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=-57 saturation=13 change-during=1
minute 61, round 139 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=95 saturation=64 change-during=0
[PASS] stop completed: minute 61, round 139 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=95 saturation=64 change-during=0
minute 61, round 140 (long=1): 640x480 mode=0 rate=9000000 stretch=0 brightness=29 saturation=96 change-during=2
[PASS] stop completed: minute 61, round 140 (long=1): 640x480 mode=0 rate=9000000 stretch=0 brightness=29 saturation=96 change-during=2
minute 64, round 141 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-65 saturation=-44 change-during=1
[PASS] stop completed: minute 64, round 141 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-65 saturation=-44 change-during=1
minute 65, round 142 (long=0): 720x480 mode=0 rate=18000000 stretch=1 brightness=5 saturation=-39 change-during=0
[PASS] stop completed: minute 65, round 142 (long=0): 720x480 mode=0 rate=18000000 stretch=1 brightness=5 saturation=-39 change-during=0
minute 65, round 143 (long=0): 720x480 mode=0 rate=15000000 stretch=1 brightness=-65 saturation=19 change-during=1
[PASS] stop completed: minute 65, round 143 (long=0): 720x480 mode=0 rate=15000000 stretch=1 brightness=-65 saturation=19 change-during=1
minute 65, round 144 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-57 saturation=35 change-during=2
[PASS] stop completed: minute 65, round 144 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-57 saturation=35 change-during=2
minute 65, round 145 (long=0): 640x480 mode=0 rate=8000000 stretch=0 brightness=18 saturation=-71 change-during=0
[PASS] stop completed: minute 65, round 145 (long=0): 640x480 mode=0 rate=8000000 stretch=0 brightness=18 saturation=-71 change-during=0
minute 65, round 146 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-96 saturation=-56 change-during=0
[PASS] stop completed: minute 65, round 146 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-96 saturation=-56 change-during=0
minute 65, round 147 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=57 saturation=-95 change-during=2
[PASS] stop completed: minute 65, round 147 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=57 saturation=-95 change-during=2
minute 66, round 148 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=16 saturation=-38 change-during=1
[PASS] stop completed: minute 66, round 148 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=16 saturation=-38 change-during=1
minute 66, round 149 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-1 saturation=-34 change-during=2
[PASS] stop completed: minute 66, round 149 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-1 saturation=-34 change-during=2
minute 66, round 150 (long=1): 720x480 mode=1 rate=10000000 stretch=1 brightness=9 saturation=-98 change-during=2
[PASS] stop completed: minute 66, round 150 (long=1): 720x480 mode=1 rate=10000000 stretch=1 brightness=9 saturation=-98 change-during=2
minute 69, round 151 (long=0): 720x480 mode=0 rate=10000000 stretch=1 brightness=90 saturation=51 change-during=0
[PASS] stop completed: minute 69, round 151 (long=0): 720x480 mode=0 rate=10000000 stretch=1 brightness=90 saturation=51 change-during=0
minute 69, round 152 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-70 saturation=-72 change-during=1
[PASS] stop completed: minute 69, round 152 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-70 saturation=-72 change-during=1
minute 69, round 153 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=89 saturation=83 change-during=0
[PASS] stop completed: minute 69, round 153 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=89 saturation=83 change-during=0
minute 70, round 154 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=65 saturation=97 change-during=1
[PASS] stop completed: minute 70, round 154 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=65 saturation=97 change-during=1
minute 70, round 155 (long=0): 480x360 mode=0 rate=19000000 stretch=0 brightness=-97 saturation=-14 change-during=1
[PASS] stop completed: minute 70, round 155 (long=0): 480x360 mode=0 rate=19000000 stretch=0 brightness=-97 saturation=-14 change-during=1
minute 70, round 156 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=69 saturation=43 change-during=0
[PASS] stop completed: minute 70, round 156 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=69 saturation=43 change-during=0
minute 70, round 157 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=-49 saturation=99 change-during=1
[PASS] stop completed: minute 70, round 157 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=-49 saturation=99 change-during=1
minute 70, round 158 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-60 saturation=-23 change-during=0
[PASS] stop completed: minute 70, round 158 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-60 saturation=-23 change-during=0
minute 70, round 159 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-69 saturation=91 change-during=1
[PASS] stop completed: minute 70, round 159 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-69 saturation=91 change-during=1
minute 71, round 160 (long=1): 480x360 mode=0 rate=10000000 stretch=0 brightness=-68 saturation=63 change-during=2
[PASS] stop completed: minute 71, round 160 (long=1): 480x360 mode=0 rate=10000000 stretch=0 brightness=-68 saturation=63 change-during=2
minute 74, round 161 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-54 saturation=0 change-during=2
[PASS] stop completed: minute 74, round 161 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-54 saturation=0 change-during=2
minute 74, round 162 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-72 saturation=2 change-during=2
[PASS] stop completed: minute 74, round 162 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-72 saturation=2 change-during=2
minute 74, round 163 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=89 saturation=-75 change-during=0
[PASS] stop completed: minute 74, round 163 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=89 saturation=-75 change-during=0
minute 74, round 164 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=60 saturation=-34 change-during=2
[PASS] stop completed: minute 74, round 164 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=60 saturation=-34 change-during=2
minute 74, round 165 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-6 saturation=-80 change-during=2
[PASS] stop completed: minute 74, round 165 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-6 saturation=-80 change-during=2
minute 75, round 166 (long=0): 720x480 mode=0 rate=16000000 stretch=0 brightness=0 saturation=-86 change-during=0
[PASS] stop completed: minute 75, round 166 (long=0): 720x480 mode=0 rate=16000000 stretch=0 brightness=0 saturation=-86 change-during=0
minute 75, round 167 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=32 saturation=-31 change-during=1
[PASS] stop completed: minute 75, round 167 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=32 saturation=-31 change-during=1
minute 75, round 168 (long=0): 720x480 mode=0 rate=18000000 stretch=0 brightness=-93 saturation=87 change-during=1
[PASS] stop completed: minute 75, round 168 (long=0): 720x480 mode=0 rate=18000000 stretch=0 brightness=-93 saturation=87 change-during=1
minute 75, round 169 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=-49 saturation=-11 change-during=1
[PASS] stop completed: minute 75, round 169 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=-49 saturation=-11 change-during=1
minute 75, round 170 (long=1): 480x360 mode=0 rate=11000000 stretch=0 brightness=83 saturation=8 change-during=1
[PASS] stop completed: minute 75, round 170 (long=1): 480x360 mode=0 rate=11000000 stretch=0 brightness=83 saturation=8 change-during=1
minute 78, round 171 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-28 saturation=38 change-during=1
[PASS] stop completed: minute 78, round 171 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-28 saturation=38 change-during=1
minute 78, round 172 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-73 saturation=17 change-during=1
[PASS] stop completed: minute 78, round 172 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-73 saturation=17 change-during=1
minute 79, round 173 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-77 saturation=50 change-during=2
[PASS] stop completed: minute 79, round 173 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-77 saturation=50 change-during=2
minute 79, round 174 (long=0): 640x480 mode=0 rate=17000000 stretch=0 brightness=-38 saturation=-85 change-during=1
[PASS] stop completed: minute 79, round 174 (long=0): 640x480 mode=0 rate=17000000 stretch=0 brightness=-38 saturation=-85 change-during=1
minute 79, round 175 (long=0): 480x360 mode=0 rate=19000000 stretch=1 brightness=-69 saturation=6 change-during=1
[PASS] stop completed: minute 79, round 175 (long=0): 480x360 mode=0 rate=19000000 stretch=1 brightness=-69 saturation=6 change-during=1
minute 79, round 176 (long=0): 640x480 mode=0 rate=12000000 stretch=0 brightness=39 saturation=41 change-during=0
[PASS] stop completed: minute 79, round 176 (long=0): 640x480 mode=0 rate=12000000 stretch=0 brightness=39 saturation=41 change-during=0
minute 79, round 177 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-25 saturation=-95 change-during=0
[PASS] stop completed: minute 79, round 177 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-25 saturation=-95 change-during=0
minute 80, round 178 (long=0): 640x480 mode=0 rate=11000000 stretch=1 brightness=43 saturation=-83 change-during=1
[PASS] stop completed: minute 80, round 178 (long=0): 640x480 mode=0 rate=11000000 stretch=1 brightness=43 saturation=-83 change-during=1
minute 80, round 179 (long=0): 640x480 mode=0 rate=9000000 stretch=0 brightness=-23 saturation=-99 change-during=1
[PASS] stop completed: minute 80, round 179 (long=0): 640x480 mode=0 rate=9000000 stretch=0 brightness=-23 saturation=-99 change-during=1
minute 80, round 180 (long=1): 640x480 mode=1 rate=11000000 stretch=1 brightness=41 saturation=-77 change-during=1
[PASS] stop completed: minute 80, round 180 (long=1): 640x480 mode=1 rate=11000000 stretch=1 brightness=41 saturation=-77 change-during=1
minute 83, round 181 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=21 saturation=-54 change-during=1
[PASS] stop completed: minute 83, round 181 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=21 saturation=-54 change-during=1
minute 83, round 182 (long=0): 720x480 mode=0 rate=14000000 stretch=0 brightness=-28 saturation=-33 change-during=0
[PASS] stop completed: minute 83, round 182 (long=0): 720x480 mode=0 rate=14000000 stretch=0 brightness=-28 saturation=-33 change-during=0
minute 83, round 183 (long=0): 640x480 mode=0 rate=12000000 stretch=0 brightness=38 saturation=-11 change-during=1
[PASS] stop completed: minute 83, round 183 (long=0): 640x480 mode=0 rate=12000000 stretch=0 brightness=38 saturation=-11 change-during=1
minute 83, round 184 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-69 saturation=-28 change-during=0
[PASS] stop completed: minute 83, round 184 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-69 saturation=-28 change-during=0
minute 84, round 185 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=96 saturation=-77 change-during=0
[PASS] stop completed: minute 84, round 185 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=96 saturation=-77 change-during=0
minute 84, round 186 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-20 saturation=47 change-during=2
[PASS] stop completed: minute 84, round 186 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-20 saturation=47 change-during=2
minute 84, round 187 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-21 saturation=-48 change-during=0
[PASS] stop completed: minute 84, round 187 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-21 saturation=-48 change-during=0
minute 84, round 188 (long=0): 640x480 mode=0 rate=16000000 stretch=1 brightness=86 saturation=12 change-during=2
[PASS] stop completed: minute 84, round 188 (long=0): 640x480 mode=0 rate=16000000 stretch=1 brightness=86 saturation=12 change-during=2
minute 84, round 189 (long=0): 720x480 mode=0 rate=9000000 stretch=0 brightness=-97 saturation=-2 change-during=0
[PASS] stop completed: minute 84, round 189 (long=0): 720x480 mode=0 rate=9000000 stretch=0 brightness=-97 saturation=-2 change-during=0
minute 85, round 190 (long=1): 720x480 mode=1 rate=11000000 stretch=1 brightness=4 saturation=27 change-during=2
[PASS] stop completed: minute 85, round 190 (long=1): 720x480 mode=1 rate=11000000 stretch=1 brightness=4 saturation=27 change-during=2
minute 88, round 191 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=30 saturation=23 change-during=0
[PASS] stop completed: minute 88, round 191 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=30 saturation=23 change-during=0
minute 88, round 192 (long=0): 640x480 mode=0 rate=10000000 stretch=1 brightness=66 saturation=24 change-during=1
[PASS] stop completed: minute 88, round 192 (long=0): 640x480 mode=0 rate=10000000 stretch=1 brightness=66 saturation=24 change-during=1
minute 88, round 193 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-57 saturation=43 change-during=1
[PASS] stop completed: minute 88, round 193 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-57 saturation=43 change-during=1
minute 88, round 194 (long=0): 640x480 mode=0 rate=8000000 stretch=0 brightness=37 saturation=-93 change-during=1
[PASS] stop completed: minute 88, round 194 (long=0): 640x480 mode=0 rate=8000000 stretch=0 brightness=37 saturation=-93 change-during=1
minute 88, round 195 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=-60 saturation=-17 change-during=0
[PASS] stop completed: minute 88, round 195 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=-60 saturation=-17 change-during=0
minute 88, round 196 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-26 saturation=-10 change-during=2
[PASS] stop completed: minute 88, round 196 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-26 saturation=-10 change-during=2
minute 89, round 197 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-82 saturation=7 change-during=2
[PASS] stop completed: minute 89, round 197 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-82 saturation=7 change-during=2
minute 89, round 198 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-52 saturation=-24 change-during=2
[PASS] stop completed: minute 89, round 198 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-52 saturation=-24 change-during=2
minute 89, round 199 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=94 saturation=93 change-during=1
[PASS] stop completed: minute 89, round 199 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=94 saturation=93 change-during=1
minute 89, round 200 (long=1): 640x480 mode=0 rate=12000000 stretch=0 brightness=-63 saturation=-61 change-during=2
[PASS] stop completed: minute 89, round 200 (long=1): 640x480 mode=0 rate=12000000 stretch=0 brightness=-63 saturation=-61 change-during=2
hangs: 0
Device hangs in this test: 0
$ v4l2-ctl -d /dev/video0 -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/video0 -c video_bitrate_mode=1,video_bitrate=11250000,stretch_sd_input=0,brightness=0,saturation=0
--- dmesg step 2
[21448.351340] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[21448.409876] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[21448.412014] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[21448.412016] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[21448.412018] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[21448.412020] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[21448.686014] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[21448.702642] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[21448.702883] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[21448.708322] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[21448.709287] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[21448.710035] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[21448.848547] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[21449.106313] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 1
[21451.489583] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[21451.490161] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[21451.497357] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[21451.498217] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[21451.499152] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[21451.635621] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[21451.635624] elgato_gchd 1-2:1.0: analog mode now 576i, output 1
[21452.146456] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[21456.582763] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=35 bytes=2293760 ep84_bytes=2293760 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21461.628372] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=75 bytes=4915200 ep84_bytes=4915200 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21466.662557] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=115 bytes=7536640 ep84_bytes=7536640 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21471.708000] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=155 bytes=10158080 ep84_bytes=10158080 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21476.734048] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=195 bytes=12779520 ep84_bytes=12779520 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21481.775601] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=235 bytes=15400960 ep84_bytes=15400960 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21486.813703] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=275 bytes=18022400 ep84_bytes=18022400 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21491.842558] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=316 bytes=20709376 ep84_bytes=20709376 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21496.865836] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=355 bytes=23265280 ep84_bytes=23265280 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21501.904971] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=395 bytes=25886720 ep84_bytes=25886720 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21506.934491] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=435 bytes=28508160 ep84_bytes=28508160 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21511.974533] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=475 bytes=31129600 ep84_bytes=31129600 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21517.016243] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=515 bytes=33751040 ep84_bytes=33751040 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21522.021969] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=555 bytes=36372480 ep84_bytes=36372480 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21527.063243] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=595 bytes=38993920 ep84_bytes=38993920 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21532.106810] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=635 bytes=41615360 ep84_bytes=41615360 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21537.134278] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=675 bytes=44236800 ep84_bytes=44236800 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21542.175722] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=715 bytes=46858240 ep84_bytes=46858240 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21547.215151] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=755 bytes=49479680 ep84_bytes=49479680 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21552.264511] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=795 bytes=52101120 ep84_bytes=52101120 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21557.294704] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=835 bytes=54722560 ep84_bytes=54722560 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21562.343991] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=875 bytes=57344000 ep84_bytes=57344000 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21567.374215] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=915 bytes=59965440 ep84_bytes=59965440 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21572.433086] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=956 bytes=62652416 ep84_bytes=62652416 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21577.456803] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=995 bytes=65208320 ep84_bytes=65208320 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21582.504054] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1035 bytes=67829760 ep84_bytes=67829760 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21587.550933] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1076 bytes=70516736 ep84_bytes=70516736 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21592.573724] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1115 bytes=73072640 ep84_bytes=73072640 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21597.635019] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1156 bytes=75759616 ep84_bytes=75759616 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21602.659157] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1195 bytes=78315520 ep84_bytes=78315520 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21607.694138] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1235 bytes=80936960 ep84_bytes=80936960 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21612.735124] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1275 bytes=83558400 ep84_bytes=83558400 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21617.782462] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1315 bytes=86179840 ep84_bytes=86179840 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21622.837765] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1356 bytes=88866816 ep84_bytes=88866816 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[21627.865502] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1395 bytes=91422720 ep84_bytes=91422720 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0

=== summary (T-107, bd08914 T-107: second run without a hang (150 random rounds); third run: 90-minute soak)
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 0, round 1 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=85 saturation=16 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 0, round 2 (long=0): 720x480 mode=0 rate=13000000 stretch=1 brightness=-32 saturation=64 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 0, round 3 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-22 saturation=20 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 0, round 4 (long=0): 480x360 mode=0 rate=13000000 stretch=1 brightness=79 saturation=12 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 0, round 5 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-88 saturation=-25 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 0, round 6 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=6 saturation=-1 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 1, round 7 (long=0): 480x360 mode=0 rate=19000000 stretch=0 brightness=98 saturation=-96 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 1, round 8 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-100 saturation=89 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 1, round 9 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=65 saturation=14 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 1, round 10 (long=1): 720x480 mode=0 rate=10000000 stretch=1 brightness=-60 saturation=-2 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 4, round 11 (long=0): 640x480 mode=0 rate=18000000 stretch=1 brightness=-68 saturation=91 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 4, round 12 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-29 saturation=-3 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 4, round 13 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=-70 saturation=20 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 5, round 14 (long=0): 480x360 mode=0 rate=10000000 stretch=0 brightness=-4 saturation=-65 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 5, round 15 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=0 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 5, round 16 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=-100 saturation=20 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 5, round 17 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-17 saturation=46 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 5, round 18 (long=0): 640x480 mode=0 rate=15000000 stretch=1 brightness=-7 saturation=95 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 6, round 19 (long=0): 480x360 mode=0 rate=14000000 stretch=1 brightness=45 saturation=-34 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 6, round 20 (long=1): 480x360 mode=0 rate=12000000 stretch=0 brightness=-66 saturation=-6 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 9, round 21 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-54 saturation=-9 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 9, round 22 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=24 saturation=12 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 9, round 23 (long=0): 720x480 mode=0 rate=19000000 stretch=0 brightness=92 saturation=64 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 9, round 24 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-55 saturation=97 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 9, round 25 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=53 saturation=-89 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 10, round 26 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-60 saturation=-54 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 10, round 27 (long=0): 720x480 mode=0 rate=12000000 stretch=1 brightness=-11 saturation=43 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 10, round 28 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=89 saturation=-51 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 10, round 29 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=55 saturation=18 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 10, round 30 (long=1): 720x480 mode=0 rate=15000000 stretch=0 brightness=84 saturation=-49 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 13, round 31 (long=0): 640x480 mode=0 rate=18000000 stretch=1 brightness=-56 saturation=59 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 14, round 32 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=13 saturation=99 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 14, round 33 (long=0): 480x360 mode=0 rate=13000000 stretch=1 brightness=-29 saturation=-68 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 14, round 34 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-48 saturation=73 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 14, round 35 (long=0): 720x480 mode=0 rate=13000000 stretch=0 brightness=63 saturation=-36 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 14, round 36 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-90 saturation=53 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 14, round 37 (long=0): 480x360 mode=0 rate=10000000 stretch=0 brightness=-68 saturation=92 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 15, round 38 (long=0): 640x480 mode=0 rate=17000000 stretch=0 brightness=-89 saturation=-95 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 15, round 39 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=80 saturation=1 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 15, round 40 (long=1): 480x360 mode=0 rate=11000000 stretch=0 brightness=-25 saturation=98 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 18, round 41 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-28 saturation=38 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 18, round 42 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=79 saturation=-56 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 18, round 43 (long=0): 480x360 mode=0 rate=11000000 stretch=0 brightness=-27 saturation=41 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 19, round 44 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-42 saturation=-27 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 19, round 45 (long=0): 640x480 mode=0 rate=19000000 stretch=0 brightness=-36 saturation=27 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 19, round 46 (long=0): 640x480 mode=0 rate=16000000 stretch=1 brightness=62 saturation=8 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 19, round 47 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=65 saturation=-12 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 19, round 48 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-70 saturation=-93 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 19, round 49 (long=0): 480x360 mode=0 rate=17000000 stretch=0 brightness=25 saturation=-29 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 20, round 50 (long=1): 720x480 mode=1 rate=11000000 stretch=0 brightness=46 saturation=1 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 23, round 51 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=74 saturation=-79 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 23, round 52 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-93 saturation=29 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 23, round 53 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-54 saturation=-76 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 23, round 54 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=73 saturation=-6 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 23, round 55 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=-28 saturation=-62 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 24, round 56 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-23 saturation=-55 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 24, round 57 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=14 saturation=-62 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 24, round 58 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-70 saturation=-88 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 24, round 59 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=-43 saturation=44 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 24, round 60 (long=1): 720x480 mode=0 rate=13000000 stretch=0 brightness=35 saturation=4 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 27, round 61 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-27 saturation=-89 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 27, round 62 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=67 saturation=70 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 28, round 63 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-83 saturation=38 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 28, round 64 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-51 saturation=-62 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 28, round 65 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-11 saturation=-29 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 28, round 66 (long=0): 720x480 mode=0 rate=19000000 stretch=1 brightness=60 saturation=-2 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 28, round 67 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=86 saturation=93 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 29, round 68 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=63 saturation=43 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 29, round 69 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-50 saturation=-95 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 29, round 70 (long=1): 480x360 mode=0 rate=13000000 stretch=1 brightness=91 saturation=-6 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 32, round 71 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=72 saturation=-58 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 32, round 72 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-39 saturation=-68 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 32, round 73 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=22 saturation=39 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 32, round 74 (long=0): 480x360 mode=0 rate=8000000 stretch=0 brightness=75 saturation=-66 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 33, round 75 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-59 saturation=-20 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 33, round 76 (long=0): 720x480 mode=0 rate=19000000 stretch=0 brightness=55 saturation=94 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 33, round 77 (long=0): 720x480 mode=0 rate=10000000 stretch=0 brightness=56 saturation=13 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 33, round 78 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-53 saturation=80 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 33, round 79 (long=0): 480x360 mode=0 rate=8000000 stretch=1 brightness=-7 saturation=96 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 33, round 80 (long=1): 480x360 mode=0 rate=17000000 stretch=0 brightness=-59 saturation=-2 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 37, round 81 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-66 saturation=-30 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 37, round 82 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=63 saturation=70 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 37, round 83 (long=0): 480x360 mode=0 rate=10000000 stretch=1 brightness=92 saturation=63 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 37, round 84 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-37 saturation=70 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 37, round 85 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=-31 saturation=72 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 37, round 86 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=53 saturation=-31 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 38, round 87 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=-4 saturation=48 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 38, round 88 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-87 saturation=62 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 38, round 89 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=41 saturation=13 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 38, round 90 (long=1): 480x360 mode=0 rate=17000000 stretch=1 brightness=-76 saturation=-80 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 41, round 91 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-5 saturation=65 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 41, round 92 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-56 saturation=40 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 42, round 93 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-74 saturation=52 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 42, round 94 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=-52 saturation=-5 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 42, round 95 (long=0): 720x480 mode=0 rate=9000000 stretch=1 brightness=74 saturation=-75 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 42, round 96 (long=0): 480x360 mode=0 rate=9000000 stretch=1 brightness=-61 saturation=23 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 42, round 97 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=16 saturation=-5 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 42, round 98 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=79 saturation=87 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 43, round 99 (long=0): 480x360 mode=0 rate=14000000 stretch=0 brightness=-36 saturation=-62 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 43, round 100 (long=1): 480x360 mode=0 rate=16000000 stretch=0 brightness=-51 saturation=-56 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 46, round 101 (long=0): 480x360 mode=0 rate=11000000 stretch=1 brightness=-20 saturation=76 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 46, round 102 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=70 saturation=-51 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 46, round 103 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-47 saturation=88 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 46, round 104 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=11 saturation=-36 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 47, round 105 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=100 saturation=90 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 47, round 106 (long=0): 720x480 mode=0 rate=16000000 stretch=1 brightness=-68 saturation=-48 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 47, round 107 (long=0): 640x480 mode=0 rate=14000000 stretch=0 brightness=-74 saturation=-57 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 47, round 108 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=33 saturation=-83 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 47, round 109 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=63 saturation=87 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 47, round 110 (long=1): 720x480 mode=0 rate=9000000 stretch=1 brightness=-20 saturation=-67 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 50, round 111 (long=0): 640x480 mode=0 rate=16000000 stretch=0 brightness=-67 saturation=96 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 51, round 112 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-28 saturation=-93 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 51, round 113 (long=0): 640x480 mode=0 rate=14000000 stretch=1 brightness=-100 saturation=18 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 51, round 114 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-44 saturation=-35 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 51, round 115 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=63 saturation=-50 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 51, round 116 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=-5 saturation=94 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 52, round 117 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-52 saturation=-77 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 52, round 118 (long=0): 720x480 mode=0 rate=17000000 stretch=0 brightness=80 saturation=96 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 52, round 119 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-40 saturation=-78 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 52, round 120 (long=1): 640x480 mode=0 rate=14000000 stretch=0 brightness=-24 saturation=82 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 55, round 121 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=54 saturation=-60 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 55, round 122 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=-71 saturation=73 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 55, round 123 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=-93 saturation=-96 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 56, round 124 (long=0): 480x360 mode=0 rate=8000000 stretch=1 brightness=59 saturation=-34 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 56, round 125 (long=0): 720x480 mode=0 rate=13000000 stretch=0 brightness=-56 saturation=14 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 56, round 126 (long=0): 480x360 mode=0 rate=18000000 stretch=1 brightness=30 saturation=-79 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 56, round 127 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-20 saturation=-85 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 56, round 128 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-87 saturation=-37 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 57, round 129 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-94 saturation=-51 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 57, round 130 (long=1): 720x480 mode=1 rate=10000000 stretch=1 brightness=-24 saturation=54 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 60, round 131 (long=0): 480x360 mode=0 rate=14000000 stretch=0 brightness=6 saturation=-35 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 60, round 132 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-8 saturation=84 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 60, round 133 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=-28 saturation=72 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 60, round 134 (long=0): 720x480 mode=0 rate=11000000 stretch=1 brightness=-30 saturation=2 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 60, round 135 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-73 saturation=-86 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 61, round 136 (long=0): 480x360 mode=0 rate=18000000 stretch=1 brightness=-51 saturation=-20 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 61, round 137 (long=0): 480x360 mode=0 rate=14000000 stretch=1 brightness=88 saturation=-36 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 61, round 138 (long=0): 720x480 mode=0 rate=11000000 stretch=0 brightness=-57 saturation=13 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 61, round 139 (long=0): 480x360 mode=0 rate=15000000 stretch=0 brightness=95 saturation=64 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 61, round 140 (long=1): 640x480 mode=0 rate=9000000 stretch=0 brightness=29 saturation=96 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 64, round 141 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-65 saturation=-44 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 65, round 142 (long=0): 720x480 mode=0 rate=18000000 stretch=1 brightness=5 saturation=-39 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 65, round 143 (long=0): 720x480 mode=0 rate=15000000 stretch=1 brightness=-65 saturation=19 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 65, round 144 (long=0): 480x360 mode=0 rate=16000000 stretch=0 brightness=-57 saturation=35 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 65, round 145 (long=0): 640x480 mode=0 rate=8000000 stretch=0 brightness=18 saturation=-71 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 65, round 146 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-96 saturation=-56 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 65, round 147 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=57 saturation=-95 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 66, round 148 (long=0): 720x480 mode=1 rate=11000000 stretch=0 brightness=16 saturation=-38 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 66, round 149 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-1 saturation=-34 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 66, round 150 (long=1): 720x480 mode=1 rate=10000000 stretch=1 brightness=9 saturation=-98 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 69, round 151 (long=0): 720x480 mode=0 rate=10000000 stretch=1 brightness=90 saturation=51 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 69, round 152 (long=0): 640x480 mode=1 rate=10000000 stretch=1 brightness=-70 saturation=-72 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 69, round 153 (long=0): 480x360 mode=0 rate=12000000 stretch=1 brightness=89 saturation=83 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 70, round 154 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=65 saturation=97 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 70, round 155 (long=0): 480x360 mode=0 rate=19000000 stretch=0 brightness=-97 saturation=-14 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 70, round 156 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=69 saturation=43 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 70, round 157 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=-49 saturation=99 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 70, round 158 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-60 saturation=-23 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 70, round 159 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-69 saturation=91 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 71, round 160 (long=1): 480x360 mode=0 rate=10000000 stretch=0 brightness=-68 saturation=63 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 74, round 161 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-54 saturation=0 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 74, round 162 (long=0): 720x480 mode=1 rate=10000000 stretch=0 brightness=-72 saturation=2 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 74, round 163 (long=0): 480x360 mode=0 rate=12000000 stretch=0 brightness=89 saturation=-75 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 74, round 164 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=60 saturation=-34 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 74, round 165 (long=0): 720x480 mode=1 rate=11000000 stretch=1 brightness=-6 saturation=-80 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 75, round 166 (long=0): 720x480 mode=0 rate=16000000 stretch=0 brightness=0 saturation=-86 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 75, round 167 (long=0): 480x360 mode=0 rate=18000000 stretch=0 brightness=32 saturation=-31 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 75, round 168 (long=0): 720x480 mode=0 rate=18000000 stretch=0 brightness=-93 saturation=87 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 75, round 169 (long=0): 640x480 mode=0 rate=17000000 stretch=1 brightness=-49 saturation=-11 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 75, round 170 (long=1): 480x360 mode=0 rate=11000000 stretch=0 brightness=83 saturation=8 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 78, round 171 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-28 saturation=38 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 78, round 172 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-73 saturation=17 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 79, round 173 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-77 saturation=50 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 79, round 174 (long=0): 640x480 mode=0 rate=17000000 stretch=0 brightness=-38 saturation=-85 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 79, round 175 (long=0): 480x360 mode=0 rate=19000000 stretch=1 brightness=-69 saturation=6 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 79, round 176 (long=0): 640x480 mode=0 rate=12000000 stretch=0 brightness=39 saturation=41 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 79, round 177 (long=0): 480x360 mode=0 rate=17000000 stretch=1 brightness=-25 saturation=-95 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 80, round 178 (long=0): 640x480 mode=0 rate=11000000 stretch=1 brightness=43 saturation=-83 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 80, round 179 (long=0): 640x480 mode=0 rate=9000000 stretch=0 brightness=-23 saturation=-99 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 80, round 180 (long=1): 640x480 mode=1 rate=11000000 stretch=1 brightness=41 saturation=-77 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 83, round 181 (long=0): 480x360 mode=0 rate=15000000 stretch=1 brightness=21 saturation=-54 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 83, round 182 (long=0): 720x480 mode=0 rate=14000000 stretch=0 brightness=-28 saturation=-33 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 83, round 183 (long=0): 640x480 mode=0 rate=12000000 stretch=0 brightness=38 saturation=-11 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 83, round 184 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-69 saturation=-28 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 84, round 185 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=96 saturation=-77 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 84, round 186 (long=0): 640x480 mode=1 rate=10000000 stretch=0 brightness=-20 saturation=47 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 84, round 187 (long=0): 480x360 mode=0 rate=13000000 stretch=0 brightness=-21 saturation=-48 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 84, round 188 (long=0): 640x480 mode=0 rate=16000000 stretch=1 brightness=86 saturation=12 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 84, round 189 (long=0): 720x480 mode=0 rate=9000000 stretch=0 brightness=-97 saturation=-2 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 85, round 190 (long=1): 720x480 mode=1 rate=11000000 stretch=1 brightness=4 saturation=27 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 88, round 191 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=30 saturation=23 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 88, round 192 (long=0): 640x480 mode=0 rate=10000000 stretch=1 brightness=66 saturation=24 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 88, round 193 (long=0): 480x360 mode=0 rate=9000000 stretch=0 brightness=-57 saturation=43 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 88, round 194 (long=0): 640x480 mode=0 rate=8000000 stretch=0 brightness=37 saturation=-93 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 88, round 195 (long=0): 640x480 mode=0 rate=13000000 stretch=1 brightness=-60 saturation=-17 change-during=0
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 88, round 196 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=-26 saturation=-10 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 89, round 197 (long=0): 640x480 mode=1 rate=11000000 stretch=1 brightness=-82 saturation=7 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 89, round 198 (long=0): 640x480 mode=1 rate=11000000 stretch=0 brightness=-52 saturation=-24 change-during=2
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 89, round 199 (long=0): 720x480 mode=1 rate=10000000 stretch=1 brightness=94 saturation=93 change-during=1
PASS | step 2 90 minutes of rounds with random settings (PAL) | stop completed: minute 89, round 200 (long=1): 640x480 mode=0 rate=12000000 stretch=0 brightness=-63 saturation=-61 change-during=2
