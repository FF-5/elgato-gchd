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

## Hardware test (maintainer)

`tools/tests/T-107.sh`: each condition separately, the stop checked after
each; a hang is recorded with its condition and you are asked to replug:
A) PAL, 30 plain captures; B) PAL, stop after 30 s without signal (5
rounds, pulling the cable); C) PAL, stop after 576i/288p changes (5
rounds); D) NTSC, the same for comparison.

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-107.sh > tests/T-107.sh
bash gchd-test.sh T-107 --branch feat/stop-diag
```

Needs a PAL source that can change to 288p (e.g. the PS1) and an NTSC
source on composite. About 25 minutes.

## Maintainer comments

gchd-test T-107 20261128-234843 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-107-20261128-234843.log
== build
$ git fetch -q origin
$ git checkout -q feat/stop-diag
$ git pull -q --ff-only
commit: 83a3214 T-107: log where a stream state change stopped when it times out; TASK and reproduction test for the stop hang
commit: 83a3214 T-107: log where a stream state change stopped when it times out; TASK and reproduction test for the stop hang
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

PROMPT: PAL source (576i) on composite. Unplug the Elgato and plug it in again; wait 5 s.
$ v4l2-ctl -d /dev/video0 -i 2
Video input set to 2 (Composite: Camera, no signal)
$ v4l2-ctl -d /dev/video0 -v width=720,height=480,pixelformat=MPEG
--- dmesg step 1
[11564.289985] usbcore: deregistering interface driver elgato_gchd
[11574.692824] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[11574.692859] usbcore: registered new interface driver elgato_gchd
[11577.667038] usb 1-2: USB disconnect, device number 20
[11582.190795] usb 1-2: new high-speed USB device number 21 using xhci_hcd
[11582.598432] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[11582.598455] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[11582.598461] usb 1-2: Product: GameCapture HD
[11582.598466] usb 1-2: Manufacturer: Elgato
[11582.598470] usb 1-2: SerialNumber: 04107F1267
[11582.606349] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[11582.608367] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[11685.280856] elgato_gchd 1-2:1.0: input switch requested: old=3 new=2 hw_initialized=0 streaming=0
[11685.280899] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open

=== step 2: A: PAL, 30 plain captures
[PASS] stop completed: A PAL plain 1
[PASS] stop completed: A PAL plain 2
[PASS] stop completed: A PAL plain 3
[PASS] stop completed: A PAL plain 4
[PASS] stop completed: A PAL plain 5
[PASS] stop completed: A PAL plain 6
[PASS] stop completed: A PAL plain 7
[PASS] stop completed: A PAL plain 8
[PASS] stop completed: A PAL plain 9
[PASS] stop completed: A PAL plain 10
[PASS] stop completed: A PAL plain 11
[PASS] stop completed: A PAL plain 12
[PASS] stop completed: A PAL plain 13
[PASS] stop completed: A PAL plain 14
[PASS] stop completed: A PAL plain 15
[PASS] stop completed: A PAL plain 16
[PASS] stop completed: A PAL plain 17
[PASS] stop completed: A PAL plain 18
[PASS] stop completed: A PAL plain 19
[PASS] stop completed: A PAL plain 20
[PASS] stop completed: A PAL plain 21
[PASS] stop completed: A PAL plain 22
[PASS] stop completed: A PAL plain 23
[PASS] stop completed: A PAL plain 24
[PASS] stop completed: A PAL plain 25
[PASS] stop completed: A PAL plain 26
[PASS] stop completed: A PAL plain 27
[PASS] stop completed: A PAL plain 28
[PASS] stop completed: A PAL plain 29
[PASS] stop completed: A PAL plain 30
[PASS] A: done (0 hangs so far)
--- dmesg step 2
[11944.137122] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[11944.304598] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[11944.307563] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[11944.307568] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[11944.307573] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[11944.307576] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[11944.590215] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[11944.612462] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[11944.612804] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[11944.619531] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[11944.619983] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[11944.620642] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[11944.738387] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[11949.686666] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=99 bytes=6488064 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=10

=== step 3: B: PAL, stop after 30 s without signal (5 times)
PROMPT: Round 1/5: the window shows the PAL source. Pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter.
[PASS] stop completed: B PAL 30 s without signal, round 1
PROMPT: Round 2/5: the window shows the PAL source. Pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter.
[PASS] stop completed: B PAL 30 s without signal, round 2
PROMPT: Round 3/5: the window shows the PAL source. Pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter.
[PASS] stop completed: B PAL 30 s without signal, round 3
PROMPT: Round 4/5: the window shows the PAL source. Pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter.
[PASS] stop completed: B PAL 30 s without signal, round 4
PROMPT: Round 5/5: the window shows the PAL source. Pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter.
[PASS] stop completed: B PAL 30 s without signal, round 5
--- dmesg step 3
[12219.938559] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[12220.144521] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[12220.146882] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[12220.228941] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[12220.266489] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[12220.268501] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[12220.268502] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[12220.268504] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[12220.268506] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[12220.477372] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[12220.493484] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[12220.493718] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[12220.499781] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[12220.500451] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[12220.501060] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[12220.639678] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[12225.504350] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=21
[12227.301334] elgato_gchd 1-2:1.0: input 2: signal lost; detecting again
[12230.538236] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=218 bytes=14286848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[12235.576856] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=333 bytes=21823488 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[12240.615793] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=448 bytes=29360128 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[12245.654788] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=563 bytes=36896768 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[12250.692739] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=678 bytes=44433408 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=46
[12255.730732] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=793 bytes=51970048 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=46
[12260.769533] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=908 bytes=59506688 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=46
[12262.518940] elgato_gchd 1-2:1.0: decoder status changed while capturing (FA=f CA=ee E7=f9); configuring again
[12264.085068] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[12264.085306] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[12264.090514] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[12264.091293] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[12264.091860] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[12264.231849] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[12264.231854] elgato_gchd 1-2:1.0: analog mode now 576i, output 0
[12269.095103] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[WARN] dmesg: elgato_gchd 1-2:1.0: input 2: signal lost; detecting again

=== step 4: C: PAL, stop after 576i <-> 288p changes (5 times)
PROMPT: Round 1/5: change the PAL source to 288p and back to 576i (e.g. start a game, return to the menu); when the 576i picture is back, press Enter.
[PASS] stop completed: C PAL 576i/288p change, round 1
PROMPT: Round 2/5: change the PAL source to 288p and back to 576i (e.g. start a game, return to the menu); when the 576i picture is back, press Enter.
[PASS] stop completed: C PAL 576i/288p change, round 2
PROMPT: Round 3/5: change the PAL source to 288p and back to 576i (e.g. start a game, return to the menu); when the 576i picture is back, press Enter.
[PASS] stop completed: C PAL 576i/288p change, round 3
PROMPT: Round 4/5: change the PAL source to 288p and back to 576i (e.g. start a game, return to the menu); when the 576i picture is back, press Enter.
[PASS] stop completed: C PAL 576i/288p change, round 4
PROMPT: Round 5/5: change the PAL source to 288p and back to 576i (e.g. start a game, return to the menu); when the 576i picture is back, press Enter.
[PASS] stop completed: C PAL 576i/288p change, round 5
--- dmesg step 4
[12487.503829] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[12487.639666] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[12487.641560] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[12487.641565] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[12487.641567] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[12487.641569] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[12487.848321] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[12487.865739] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[12487.865948] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[12487.871962] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[12487.873198] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[12487.874147] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[12488.011692] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[12492.876150] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=21
[12497.901963] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=218 bytes=14286848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45

=== step 5: D: NTSC, the same (comparison)
PROMPT: Connect the NTSC source to composite instead.
PROMPT: Round 1/3 (NTSC): pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter.
[PASS] stop completed: D NTSC 30 s without signal, round 1
PROMPT: Round 2/3 (NTSC): pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter.
[PASS] stop completed: D NTSC 30 s without signal, round 2
PROMPT: Round 3/3 (NTSC): pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter.
[PASS] stop completed: D NTSC 30 s without signal, round 3
PROMPT: Round 1/3 (NTSC): change the source to 240p and back to 480i; when the 480i picture is back, press Enter.
[PASS] stop completed: D NTSC 480i/240p change, round 1
PROMPT: Round 2/3 (NTSC): change the source to 240p and back to 480i; when the 480i picture is back, press Enter.
[PASS] stop completed: D NTSC 480i/240p change, round 2
PROMPT: Round 3/3 (NTSC): change the source to 240p and back to 480i; when the 480i picture is back, press Enter.
[PASS] stop completed: D NTSC 480i/240p change, round 3
[PASS] stop completed: D NTSC plain 1
[PASS] stop completed: D NTSC plain 2
[PASS] stop completed: D NTSC plain 3
[PASS] stop completed: D NTSC plain 4
[PASS] stop completed: D NTSC plain 5
[PASS] stop completed: D NTSC plain 6
[PASS] stop completed: D NTSC plain 7
[PASS] stop completed: D NTSC plain 8
[PASS] stop completed: D NTSC plain 9
[PASS] stop completed: D NTSC plain 10
[PASS] stop completed: D NTSC plain 11
[PASS] stop completed: D NTSC plain 12
[PASS] stop completed: D NTSC plain 13
[PASS] stop completed: D NTSC plain 14
[PASS] stop completed: D NTSC plain 15
[PASS] stop completed: D NTSC plain 16
[PASS] stop completed: D NTSC plain 17
[PASS] stop completed: D NTSC plain 18
[PASS] stop completed: D NTSC plain 19
[PASS] stop completed: D NTSC plain 20
[PASS] stop completed: D NTSC plain 21
[PASS] stop completed: D NTSC plain 22
[PASS] stop completed: D NTSC plain 23
[PASS] stop completed: D NTSC plain 24
[PASS] stop completed: D NTSC plain 25
[PASS] stop completed: D NTSC plain 26
[PASS] stop completed: D NTSC plain 27
[PASS] stop completed: D NTSC plain 28
[PASS] stop completed: D NTSC plain 29
[PASS] stop completed: D NTSC plain 30
hangs: 0
Device hangs in this test: 0
--- dmesg step 5
[13125.012021] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[13125.109545] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[13125.316313] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[13125.407963] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[13125.435757] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x06 masked_mode=0x6
[13125.438144] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[13125.516932] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x16 masked_mode=0x6
[13125.519608] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[13125.603467] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x06 masked_mode=0x6
[13125.605714] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[13125.689600] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x16 masked_mode=0x6
[13125.691951] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[13125.691953] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[13125.691956] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x480 fps=60/1 interlaced=1
[13125.691959] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x480 fps=60/1 interlaced=1
[13125.953335] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[13125.968683] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[13125.968899] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[13125.974586] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[13125.975205] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x480 fps=60/1 interlaced=1
[13125.975656] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[13126.074559] elgato_gchd 1-2:1.0: gchd-diag START transition completed

=== summary (T-107, 83a3214 T-107: log where a stream state change stopped when it times out; TASK and reproduction test for the stop hang)
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 1
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 2
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 3
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 4
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 5
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 6
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 7
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 8
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 9
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 10
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 11
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 12
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 13
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 14
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 15
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 16
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 17
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 18
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 19
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 20
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 21
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 22
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 23
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 24
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 25
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 26
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 27
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 28
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 29
PASS | step 2 A: PAL, 30 plain captures | stop completed: A PAL plain 30
PASS | step 2 A: PAL, 30 plain captures | A: done (0 hangs so far)
PASS | step 3 B: PAL, stop after 30 s without signal (5 times) | stop completed: B PAL 30 s without signal, round 1
PASS | step 3 B: PAL, stop after 30 s without signal (5 times) | stop completed: B PAL 30 s without signal, round 2
PASS | step 3 B: PAL, stop after 30 s without signal (5 times) | stop completed: B PAL 30 s without signal, round 3
PASS | step 3 B: PAL, stop after 30 s without signal (5 times) | stop completed: B PAL 30 s without signal, round 4
PASS | step 3 B: PAL, stop after 30 s without signal (5 times) | stop completed: B PAL 30 s without signal, round 5
WARN | step 3 B: PAL, stop after 30 s without signal (5 times) | dmesg: elgato_gchd 1-2:1.0: input 2: signal lost; detecting again
PASS | step 4 C: PAL, stop after 576i <-> 288p changes (5 times) | stop completed: C PAL 576i/288p change, round 1
PASS | step 4 C: PAL, stop after 576i <-> 288p changes (5 times) | stop completed: C PAL 576i/288p change, round 2
PASS | step 4 C: PAL, stop after 576i <-> 288p changes (5 times) | stop completed: C PAL 576i/288p change, round 3
PASS | step 4 C: PAL, stop after 576i <-> 288p changes (5 times) | stop completed: C PAL 576i/288p change, round 4
PASS | step 4 C: PAL, stop after 576i <-> 288p changes (5 times) | stop completed: C PAL 576i/288p change, round 5
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC 30 s without signal, round 1
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC 30 s without signal, round 2
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC 30 s without signal, round 3
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC 480i/240p change, round 1
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC 480i/240p change, round 2
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC 480i/240p change, round 3
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 1
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 2
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 3
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 4
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 5
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 6
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 7
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 8
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 9
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 10
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 11
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 12
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 13
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 14
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 15
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 16
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 17
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 18
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 19
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 20
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 21
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 22
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 23
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 24
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 25
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 26
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 27
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 28
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 29
PASS | step 5 D: NTSC, the same (comparison) | stop completed: D NTSC plain 30
