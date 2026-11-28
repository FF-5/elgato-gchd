# TASK T-106 — Keep the device running between captures

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** implemented; hardware test next (with T-105, merged in)
- **Type:** driver (stage 5)
- **Branch:** `feat/keep-running` (from `dev` 0.5.17, with
  `feat/analog-fixes` (T-105) merged in so one build tests both)
- **TODO items:** T-106, T-105, T-104 (the lockup)

## Why

The device locked up twice in the suite's composite deep runs
(2026-11-28), both times at the end of a capture with a PAL source: the
driver's shutdown sequence after the last close (processor off, SCMD IDLE)
failed with -5 and the state read 0xffff. In the second run the T-104 USB
reset re-registered the device, but its processor reported state 0x1f and
could not be started again: only a replug (a power cycle) recovers it.

The driver ran that full shutdown (and a firmware reload at the next
start) after every capture. It is the driver's own sequence
(docs/hardware.md §8 "Shutdown (Driver)"); the Windows recordings show no
shutdown between captures, only STOP and a new start with SCMD INIT `A0`
(no reload). The suite runs hundreds of captures, so a rare failure of the
shutdown shows.

## Goal (acceptance criteria)

1. After the last close the stream is stopped and the device stays
   initialized (STOP, encoder loaded); the next capture starts without a
   boot or firmware reload. Closes without a capture (v4l2-ctl, the
   settings window's polling) send nothing to the device.
2. The full shutdown runs only when the driver releases a device that is
   still attached (module unload, unbind) and at system shutdown; a driver
   reload then boots the device as before.
3. Many captures in a row (60) work without a failure; the suite's
   composite deep test runs through without a lockup.
4. A start failure tells the user to unplug and plug in the device.

## Done so far

- `core.c` last close: `gchd_capture_stop()` only when a capture ran; no
  `gchd_hw_shutdown()`; `encoder_started` kept. `gchd_disconnect()`: the
  full shutdown when the device is still attached (not after a failed
  stop, `unresponsive`). Start failure message. docs/hardware.md §8.
- Build without warnings.

## Findings

- T-105 (merged in): its program test passed (second run, hue hidden in
  the window, text menu and OBS, also when the source changes while
  open; title). In the suite's composite deep run its hue check failed on
  NTSC (7 degrees measured for +-90): the suite averaged each pixel's
  hue, which nearly grey pixels swamp; now the direction of the average
  colour (suite 0.2.9; checked with known rotations: 30/90/-90 measured
  30.0/90.3/90.9). Its signal-loss case was not reached (lockup).

## Hardware test (maintainer)

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-106.sh > tests/T-106.sh
bash gchd-test.sh T-106 --branch feat/keep-running
mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test composite deep
```

The first test installs this branch and runs 60 captures in a row with a
PAL source; the suite's composite deep test then checks everything
(including T-105's hue and signal loss) on it. Needs a PAL and an NTSC
source on composite.

## Maintainer comments

gchd-test T-106 20261128-223605 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-106-20261128-223605.log
== build
$ git fetch -q origin
$ git checkout -q feat/keep-running
$ git pull -q --ff-only
commit: 3ca67f8 Merge feat/analog-fixes (T-105) into feat/keep-running; TASK T-106; TODO
commit: 3ca67f8 Merge feat/analog-fixes (T-105) into feat/keep-running; TASK T-106; TODO
build rc=0 warnings=0

=== step 1: install
$ sudo rmmod elgato_gchd
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.5.17[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.5.17/build/elgato_gchd.ko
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

PROMPT: PAL source on composite. Unplug the Elgato and plug it in again; wait 5 s.
$ v4l2-ctl -d /dev/video0 -i 2
Video input set to 2 (Composite: Camera, no signal)
$ v4l2-ctl -d /dev/video0 -v width=720,height=480,pixelformat=MPEG
--- dmesg step 1
[ 7209.783473] usbcore: deregistering interface driver elgato_gchd
[ 7220.056302] usbcore: registered new interface driver elgato_gchd
[ 7225.451548] workqueue: hub_event hogged CPU for >10000us 8 times, consider switching to WQ_UNBOUND
[ 7225.576782] usb 1-2: new high-speed USB device number 10 using xhci_hcd
[ 7225.973828] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[ 7225.973850] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 7225.973856] usb 1-2: Product: GameCapture HD
[ 7225.973860] usb 1-2: Manufacturer: Elgato
[ 7225.973864] usb 1-2: SerialNumber: 04107F1267
[ 7225.979787] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[ 7225.983101] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[ 7276.944751] usb 1-2: USB disconnect, device number 10
[ 7282.216989] usb 1-2: new high-speed USB device number 11 using xhci_hcd
[ 7282.617886] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[ 7282.617910] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 7282.617915] usb 1-2: Product: GameCapture HD
[ 7282.617920] usb 1-2: Manufacturer: Elgato
[ 7282.617924] usb 1-2: SerialNumber: 04107F1267
[ 7282.623880] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[ 7282.626571] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[ 7284.096458] elgato_gchd 1-2:1.0: input switch requested: old=2 new=2 hw_initialized=0 streaming=0

=== step 2: first capture: boot, then kept running
capturing 6s to step2-29564.ts
capture: 5754880 bytes, ~7673 kbit/s; codec_name=h264 width=720 height=576 field_order=tt r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 field_order=tt r_frame_rate=50/1 ; ~7673 kbit/s; decode errors 1
audio: mp2
[PASS] stream 720x576 50/1 tt, ~7673 kbit/s
$ sudo dmesg
[ 7284.139556] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=24916 comm=bash
[ 7284.140079] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[ 7284.144513] elgato_gchd 1-2:1.0: firmware chunk offset=0 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.146269] elgato_gchd 1-2:1.0: firmware chunk offset=32768 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.147405] elgato_gchd 1-2:1.0: firmware chunk offset=65536 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.148531] elgato_gchd 1-2:1.0: firmware chunk offset=98304 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.149678] elgato_gchd 1-2:1.0: firmware chunk offset=131072 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.150838] elgato_gchd 1-2:1.0: firmware chunk offset=163840 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.151998] elgato_gchd 1-2:1.0: firmware chunk offset=196608 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.153172] elgato_gchd 1-2:1.0: firmware chunk offset=229376 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.154335] elgato_gchd 1-2:1.0: firmware chunk offset=262144 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.155523] elgato_gchd 1-2:1.0: firmware chunk offset=294912 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.156611] elgato_gchd 1-2:1.0: firmware chunk offset=327680 size=4016 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.204248] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=01 00 00 00
[ 7284.204661] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x01
[ 7284.267594] elgato_gchd 1-2:1.0: transcoder defaults loaded
[ 7284.267835] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 00 00 00
[ 7284.268209] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x04
[ 7284.269708] elgato_gchd 1-2:1.0: firmware chunk offset=0 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.271026] elgato_gchd 1-2:1.0: firmware chunk offset=32768 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.272278] elgato_gchd 1-2:1.0: firmware chunk offset=65536 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.273492] elgato_gchd 1-2:1.0: firmware chunk offset=98304 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.274740] elgato_gchd 1-2:1.0: firmware chunk offset=131072 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.275994] elgato_gchd 1-2:1.0: firmware chunk offset=163840 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.277242] elgato_gchd 1-2:1.0: firmware chunk offset=196608 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.278407] elgato_gchd 1-2:1.0: firmware chunk offset=229376 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.279561] elgato_gchd 1-2:1.0: firmware chunk offset=262144 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.280762] elgato_gchd 1-2:1.0: firmware chunk offset=294912 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.282019] elgato_gchd 1-2:1.0: firmware chunk offset=327680 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.283244] elgato_gchd 1-2:1.0: firmware chunk offset=360448 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.284470] elgato_gchd 1-2:1.0: firmware chunk offset=393216 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.285699] elgato_gchd 1-2:1.0: firmware chunk offset=425984 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.286962] elgato_gchd 1-2:1.0: firmware chunk offset=458752 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.288370] elgato_gchd 1-2:1.0: firmware chunk offset=491520 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.289549] elgato_gchd 1-2:1.0: firmware chunk offset=524288 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.290715] elgato_gchd 1-2:1.0: firmware chunk offset=557056 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.291882] elgato_gchd 1-2:1.0: firmware chunk offset=589824 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.293014] elgato_gchd 1-2:1.0: firmware chunk offset=622592 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.294199] elgato_gchd 1-2:1.0: firmware chunk offset=655360 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.295474] elgato_gchd 1-2:1.0: firmware chunk offset=688128 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.296682] elgato_gchd 1-2:1.0: firmware chunk offset=720896 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.297956] elgato_gchd 1-2:1.0: firmware chunk offset=753664 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.299126] elgato_gchd 1-2:1.0: firmware chunk offset=786432 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.300461] elgato_gchd 1-2:1.0: firmware chunk offset=819200 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.301752] elgato_gchd 1-2:1.0: firmware chunk offset=851968 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.302922] elgato_gchd 1-2:1.0: firmware chunk offset=884736 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.304267] elgato_gchd 1-2:1.0: firmware chunk offset=917504 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.305633] elgato_gchd 1-2:1.0: firmware chunk offset=950272 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.306947] elgato_gchd 1-2:1.0: firmware chunk offset=983040 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.308192] elgato_gchd 1-2:1.0: firmware chunk offset=1015808 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.309480] elgato_gchd 1-2:1.0: firmware chunk offset=1048576 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.310716] elgato_gchd 1-2:1.0: firmware chunk offset=1081344 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.311977] elgato_gchd 1-2:1.0: firmware chunk offset=1114112 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.313177] elgato_gchd 1-2:1.0: firmware chunk offset=1146880 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.314454] elgato_gchd 1-2:1.0: firmware chunk offset=1179648 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.315707] elgato_gchd 1-2:1.0: firmware chunk offset=1212416 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.316969] elgato_gchd 1-2:1.0: firmware chunk offset=1245184 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.318264] elgato_gchd 1-2:1.0: firmware chunk offset=1277952 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.319603] elgato_gchd 1-2:1.0: firmware chunk offset=1310720 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.320836] elgato_gchd 1-2:1.0: firmware chunk offset=1343488 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.322008] elgato_gchd 1-2:1.0: firmware chunk offset=1376256 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.323283] elgato_gchd 1-2:1.0: firmware chunk offset=1409024 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.324560] elgato_gchd 1-2:1.0: firmware chunk offset=1441792 size=32768 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.325887] elgato_gchd 1-2:1.0: firmware chunk offset=1474560 size=26224 OUT ep 0x02 maxpacket=512 speed=3 alt=0
[ 7284.329886] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[ 7284.735842] elgato_gchd 1-2:1.0: gchd-diag detect composite: pre-config raw_status=0x17 mode=0x7
[ 7284.744683] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7284.747073] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7284.747074] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7284.747076] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7284.747089] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7285.543047] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[ 7285.543282] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[ 7285.776737] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7285.792837] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7285.793108] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[ 7285.793214] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7285.798823] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7285.799764] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7285.800304] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7285.800442] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[ 7285.800658] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[ 7285.801154] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0000 ack=1
[ 7285.801922] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.802244] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.802564] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.802854] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.803189] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.803510] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.803822] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.804117] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.804411] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.804704] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.805008] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.805335] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.805643] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.805939] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.806236] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.806541] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.830715] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.858663] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.886478] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[ 7285.918397] elgato_gchd 1-2:1.0: START poll=400 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0010 ack=1
[ 7285.918823] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7286.317476] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[ 7286.363556] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[ 7286.407525] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[ 7286.452608] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[ 7286.498330] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[ 7290.141945] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
[ 7290.142956] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[ 7290.816824] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=97 bytes=6356992 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=9
[ 7290.825854] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
[ 7290.826851] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[PASS] first capture booted the device
$ sh -c sudo dmesg | grep -c 'hardware shutdown'
0
[PASS] no shutdown after the capture
--- dmesg step 2
[ 7284.140079] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[ 7284.267594] elgato_gchd 1-2:1.0: transcoder defaults loaded
[ 7284.329886] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[ 7284.744683] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7284.747073] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7284.747074] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7284.747076] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7284.747089] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7285.543047] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[ 7285.776737] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7285.792837] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7285.793214] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7285.798823] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7285.799764] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7285.800304] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7285.918823] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7290.816824] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=97 bytes=6356992 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=9

=== step 3: 60 captures in a row (no shutdown, no firmware reload)
60 captures of 4 s: 60 with data, 293 s
$ echo 60
60
[PASS] all 60 captures with data
$ sh -c sudo dmesg | grep -c 'starting hardware boot/init'
0
[PASS] no firmware reload (no boot)
$ sh -c sudo dmesg | grep -c 'hardware shutdown'
0
[PASS] no shutdown
$ sh -c sudo dmesg | grep -cE 'failed|timeout|not responding'
0
[PASS] no failure
--- dmesg step 3
[ 7359.921588] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7364.405964] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7364.469669] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7364.581042] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7364.629739] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7364.631967] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7364.631969] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7364.631972] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7364.631974] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7364.866873] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7364.889685] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7364.890086] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7364.896180] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7364.896900] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7364.897482] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7365.035588] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7369.107391] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7369.300393] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7369.302385] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7369.302386] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7369.302389] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7369.302396] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7369.524745] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7369.546981] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7369.547396] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7369.553704] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7369.554336] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7369.554901] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7369.673075] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7374.041690] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7374.152463] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7374.236728] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7374.239107] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[ 7374.308770] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7374.337429] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7374.339903] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7374.339906] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7374.339910] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7374.339912] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7374.570514] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7374.589278] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7374.589483] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7374.594990] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7374.595593] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7374.596220] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7374.715028] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7378.837302] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7378.897546] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7378.899922] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7378.899926] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7378.899930] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7378.899933] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7379.125957] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7379.147760] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7379.148089] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7379.153595] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7379.154488] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7379.154950] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7379.273892] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7383.647746] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7383.789830] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7383.791893] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7383.791896] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7383.791899] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7383.791902] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7384.007734] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7384.022734] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7384.022943] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7384.028526] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7384.029416] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7384.029817] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7384.148475] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7388.503919] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7388.662437] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7388.687657] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7388.689656] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7388.689658] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7388.689660] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7388.689661] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7388.937518] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7388.954626] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7388.954972] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7388.960904] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7388.961559] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7388.962303] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7389.080379] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7393.392923] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7393.654209] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7393.657338] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7393.657342] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7393.657346] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7393.657349] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7393.885805] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7393.903240] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7393.903529] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7393.910109] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7393.910606] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7393.911376] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7394.029061] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7398.350512] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7398.411415] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7398.413326] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7398.413327] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7398.413329] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7398.413331] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7398.637611] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7398.656604] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7398.656816] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7398.662177] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7398.663135] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7398.663554] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7398.802648] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7403.286160] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7403.357124] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7403.383926] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7403.386020] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7403.386022] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7403.386024] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7403.386026] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7403.610317] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7403.632597] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7403.632954] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7403.639891] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7403.640816] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7403.641486] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7403.758708] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7408.100279] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7408.268371] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7408.270622] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7408.270624] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7408.270627] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7408.270629] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7408.500574] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7408.521617] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7408.521828] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7408.527508] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7408.528347] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7408.528881] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7408.667420] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7413.165388] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7413.324247] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7413.326449] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7413.326450] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7413.326452] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7413.326454] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7413.590258] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7413.605459] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7413.605671] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7413.612308] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7413.612893] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7413.613447] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7413.751349] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7418.284754] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7418.412208] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7418.414432] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7418.414435] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7418.414437] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7418.414439] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7418.684657] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7418.703198] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7418.703663] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7418.709259] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7418.710058] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7418.710709] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7418.829123] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7423.220224] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7423.347586] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7423.482879] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7423.526880] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7423.529722] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7423.529724] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7423.529728] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7423.529730] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7423.785718] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7423.805197] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7423.805431] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7423.811524] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7423.812347] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7423.812811] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7423.951081] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7428.097365] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7428.191088] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7428.215069] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7428.217059] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7428.217061] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7428.217063] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7428.217065] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7428.496180] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7428.526859] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7428.527079] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7428.532118] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7428.532692] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7428.533760] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7428.673000] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7432.903789] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7432.969601] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7433.055031] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7433.084571] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7433.086825] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[ 7433.160447] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7433.203068] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7433.206414] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7433.206420] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7433.206424] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7433.206427] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7433.491471] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7433.520211] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7433.520686] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7433.529578] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7433.530980] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7433.531683] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7433.666405] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7437.692221] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7437.839764] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7437.842470] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7437.842473] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7437.842477] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7437.842479] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7438.097525] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7438.115914] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7438.116247] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7438.122069] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7438.122805] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7438.123436] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7438.242080] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7442.612210] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7442.687024] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7442.689210] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7442.689213] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7442.689216] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7442.689218] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7442.969763] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7442.986314] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7442.986529] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7442.992866] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7442.993827] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7442.994888] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7443.112668] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7447.452364] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7447.710019] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7447.712505] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[ 7447.792305] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7447.835610] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7447.838097] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7447.838099] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7447.838102] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7447.838105] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7448.086719] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7448.102275] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7448.102476] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7448.108241] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7448.108831] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7448.109436] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7448.228041] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7452.341025] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7452.419612] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7452.525649] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7452.564231] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7452.566833] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[ 7452.643381] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7452.677464] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7452.679477] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7452.679478] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7452.679480] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7452.679482] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7452.916830] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7452.932203] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7452.932398] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7452.937973] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7452.938571] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7452.939018] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7453.078759] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7457.136686] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7457.202262] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7457.204565] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7457.204567] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7457.204569] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7457.204571] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7457.468104] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7457.485791] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7457.486047] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7457.492157] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7457.492775] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7457.493613] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7457.631733] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7462.139247] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7462.288979] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7462.400764] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7462.449780] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7462.451867] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7462.451868] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7462.451870] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7462.451872] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7462.740900] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7462.765161] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7462.765378] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7462.770882] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7462.771631] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7462.772194] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7462.911012] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7466.954812] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7467.048153] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7467.074889] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7467.077275] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7467.077277] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7467.077280] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7467.077282] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7467.380342] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7467.406638] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7467.407035] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7467.413239] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7467.413799] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7467.414582] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7467.552537] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7471.788029] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7471.855601] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7471.952215] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7472.042744] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7472.045827] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7472.045849] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7472.045854] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7472.045859] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7472.306783] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7472.322141] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7472.322355] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7472.328424] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7472.328956] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7472.329754] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7472.468350] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7476.585253] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7476.765195] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7476.789304] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7476.792305] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7476.792307] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7476.792309] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7476.792310] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7477.063525] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7477.086300] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7477.086660] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7477.093418] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7477.094771] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7477.095779] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7477.232364] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7481.433457] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7481.496135] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7481.498385] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7481.498387] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7481.498389] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7481.498391] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7481.757791] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7481.773237] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7481.773542] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7481.778918] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7481.779520] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7481.780090] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7481.919088] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7486.443503] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7486.509368] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7486.619244] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7486.622027] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[ 7486.698517] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7486.739494] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7486.741482] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7486.741484] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7486.741486] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7486.741488] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7486.995213] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7487.013714] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7487.014457] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7487.020526] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7487.021303] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7487.022219] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7487.159714] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7491.216493] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7491.386480] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7491.391288] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7491.391294] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7491.391300] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7491.391305] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7491.634356] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7491.656377] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7491.656694] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7491.662900] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7491.663550] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7491.664213] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7491.802372] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7496.011768] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7496.098966] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7496.101097] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7496.101099] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7496.101101] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7496.101103] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7496.373327] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7496.388356] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7496.388566] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7496.394002] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7496.394809] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7496.395309] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7496.514388] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7500.941676] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7501.016352] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7501.018970] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7501.018973] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7501.018976] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7501.018993] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7501.281671] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7501.302886] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7501.303468] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7501.309661] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7501.310335] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7501.310866] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7501.429010] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7505.874726] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7505.943648] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7505.945911] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7505.945915] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7505.945918] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7505.945920] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7506.203757] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7506.218740] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7506.218986] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7506.224300] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7506.225094] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7506.225774] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7506.364647] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7510.796557] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7510.857104] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7510.881847] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7510.883969] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7510.883975] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7510.883977] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7510.883979] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7511.159509] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7511.177846] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7511.178078] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7511.183684] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7511.184238] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7511.184729] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7511.323782] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7515.764458] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7515.826237] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7515.828437] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7515.828439] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7515.828441] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7515.828443] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7516.088867] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7516.113416] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7516.113784] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7516.119529] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7516.120151] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7516.121155] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7516.239344] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7520.597591] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7520.853875] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7520.857066] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[ 7520.936156] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7520.990386] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7520.992503] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7520.992505] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7520.992508] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7520.992509] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7521.219180] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7521.234575] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7521.234784] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7521.240453] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7521.241162] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7521.241607] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7521.360772] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7525.468473] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7525.540702] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7525.542827] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7525.542829] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7525.542832] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7525.542834] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7525.806333] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7525.825766] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7525.826258] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7525.831732] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7525.832365] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7525.833041] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7525.951613] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7530.568636] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7530.640333] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7530.642609] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7530.642612] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7530.642614] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7530.642616] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7530.921014] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7530.940248] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7530.940776] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7530.946727] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7530.947356] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7530.947991] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7531.086489] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7535.541740] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7535.712540] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7535.715506] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[ 7535.775321] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7535.803641] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7535.805782] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7535.805784] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7535.805787] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7535.805789] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7536.068821] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7536.085432] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7536.085657] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7536.091155] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7536.091933] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7536.092981] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7536.231321] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7540.346982] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7540.505362] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7540.509257] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7540.509269] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7540.509277] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7540.509283] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7540.750784] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7540.772669] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7540.773031] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7540.778879] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7540.779661] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7540.780198] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7540.918705] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7545.449250] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7545.511454] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7545.538560] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7545.540661] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7545.540663] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7545.540665] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7545.540666] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7545.778043] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7545.793431] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7545.793641] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7545.799134] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7545.799710] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7545.800298] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7545.919946] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7550.367209] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7550.471995] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7550.474256] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7550.474258] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7550.474259] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7550.474261] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7550.729790] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7550.745028] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7550.745234] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7550.750595] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7550.751162] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7550.751670] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7550.870928] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7555.490630] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7555.559856] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7555.562341] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7555.562343] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7555.562345] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7555.562347] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7555.818250] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7555.834124] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7555.834345] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7555.840403] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7555.841280] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7555.841705] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7555.959882] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7560.359336] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7560.418523] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7560.420556] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7560.420557] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7560.420559] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7560.420561] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7560.684780] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7560.706654] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7560.707006] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7560.712597] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7560.713270] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7560.713726] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7560.832487] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7565.253657] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7565.355246] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7565.452724] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7565.455084] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[ 7565.524303] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[ 7565.554648] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7565.556760] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7565.556762] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7565.556764] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7565.556765] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7565.796020] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7565.811167] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7565.811365] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7565.816855] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7565.817683] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7565.818098] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7565.957117] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7570.313388] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7570.441950] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7570.443960] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7570.443962] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7570.443964] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7570.443966] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7570.719877] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7570.735623] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7570.735837] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7570.741292] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7570.742147] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7570.742574] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7570.881417] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7575.094564] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7575.164977] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7575.167350] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7575.167353] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7575.167356] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7575.167359] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7575.447545] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7575.472760] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7575.473151] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7575.480040] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7575.481400] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7575.482008] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7575.598750] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7580.016650] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[ 7580.153897] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x07 masked_mode=0x7
[ 7580.156166] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7580.156168] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7580.156170] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7580.156172] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7580.366026] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7580.381254] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7580.381472] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7580.387375] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7580.388010] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7580.389155] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7580.527201] elgato_gchd 1-2:1.0: gchd-diag START transition completed

=== step 4: driver reload: full shutdown on release, boot again
$ sudo modprobe -r elgato_gchd
$ sudo modprobe elgato_gchd
$ sh -c sudo dmesg | grep -c 'shutdown on driver release failed'
1
[FAIL] no error on release (expected /^0$/, got: 1)
$ v4l2-ctl -d /dev/video0 -i 2
Video input set to 2 (Composite: Camera, no signal)
capturing 6s to step4-24819.ts
  no data; retrying once (source may still be starting)
[FAIL] capture: no data (also after a retry)
$ sudo dmesg
[ 7584.941281] usbcore: deregistering interface driver elgato_gchd
[ 7584.942468] elgato_gchd 1-2:1.0: hardware shutdown failed at step 'decoder and enable writes': -2 (state 0x0001 before, 0x0001 now)
[ 7584.942472] elgato_gchd 1-2:1.0: shutdown on driver release failed: -2
[ 7585.476442] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[ 7585.476466] usbcore: registered new interface driver elgato_gchd
[ 7588.523470] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=25333 comm=v4l2-ctl
[ 7588.523524] elgato_gchd 1-2:1.0: input switch requested: old=2 new=2 hw_initialized=0 streaming=0
[ 7588.528016] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=25339 comm=bash
[ 7588.528595] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[ 7589.141913] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x10 state=0x0001 completion=0x011a
[ 7589.141922] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[ 7594.540530] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=25343 comm=bash
[ 7594.541599] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[ 7595.157858] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x10 state=0x0001 completion=0x011a
[ 7595.157870] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[PASS] booted after the reload
--- dmesg step 4
[ 7584.941281] usbcore: deregistering interface driver elgato_gchd
[ 7584.942468] elgato_gchd 1-2:1.0: hardware shutdown failed at step 'decoder and enable writes': -2 (state 0x0001 before, 0x0001 now)
[ 7584.942472] elgato_gchd 1-2:1.0: shutdown on driver release failed: -2
[ 7585.476442] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[ 7585.476466] usbcore: registered new interface driver elgato_gchd
[ 7588.523524] elgato_gchd 1-2:1.0: input switch requested: old=2 new=2 hw_initialized=0 streaming=0
[ 7588.528595] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[ 7589.141913] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x10 state=0x0001 completion=0x011a
[ 7589.141922] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[ 7594.541599] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[ 7595.157858] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x10 state=0x0001 completion=0x011a
[ 7595.157870] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[WARN] dmesg: elgato_gchd 1-2:1.0: hardware shutdown failed at step 'decoder and enable writes': -2 (state 0x0001 before, 0x0001 now)

=== step 5: replug
PROMPT: Unplug the Elgato's USB cable, wait 3 s, plug it in again; wait 5 s.
$ v4l2-ctl -d /dev/video0 -i 2
Video input set to 2 (Composite: Camera, no signal)
capturing 6s to step5-24531.ts
capture: 5689344 bytes, ~7585 kbit/s; codec_name=h264 width=720 height=576 field_order=tt r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 field_order=tt r_frame_rate=50/1 ; ~7585 kbit/s; decode errors 1
audio: mp2
[PASS] stream 720x576 50/1 tt, ~7585 kbit/s
--- dmesg step 5
[ 7654.854345] usb 1-2: USB disconnect, device number 11
[ 7658.964629] usb 1-2: new high-speed USB device number 12 using xhci_hcd
[ 7659.375556] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[ 7659.375579] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 7659.375585] usb 1-2: Product: GameCapture HD
[ 7659.375590] usb 1-2: Manufacturer: Elgato
[ 7659.375594] usb 1-2: SerialNumber: 04107F1267
[ 7659.381498] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[ 7659.382833] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[ 7662.614920] elgato_gchd 1-2:1.0: input switch requested: old=2 new=2 hw_initialized=0 streaming=0
[ 7662.620661] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[ 7662.772330] elgato_gchd 1-2:1.0: transcoder defaults loaded
[ 7662.851990] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[ 7663.257439] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0x17 masked_mode=0x7
[ 7663.259552] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[ 7663.259554] elgato_gchd 1-2:1.0: gchd-diag detected input=2 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[ 7663.259556] elgato_gchd 1-2:1.0: signal detected: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7663.259558] elgato_gchd 1-2:1.0: capture setup: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7664.033032] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[ 7664.270501] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[ 7664.285816] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[ 7664.286174] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[ 7664.292131] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[ 7664.292897] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=2 mode=720x576 fps=50/1 interlaced=1
[ 7664.293422] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x030e
[ 7664.451779] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[ 7669.362003] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=97 bytes=6356992 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=10

=== summary (T-106, 3ca67f8 Merge feat/analog-fixes (T-105) into feat/keep-running; TASK T-106; TODO)
PASS | step 2 first capture: boot, then kept running | stream 720x576 50/1 tt, ~7673 kbit/s
PASS | step 2 first capture: boot, then kept running | first capture booted the device
PASS | step 2 first capture: boot, then kept running | no shutdown after the capture
PASS | step 3 60 captures in a row (no shutdown, no firmware reload) | all 60 captures with data
PASS | step 3 60 captures in a row (no shutdown, no firmware reload) | no firmware reload (no boot)
PASS | step 3 60 captures in a row (no shutdown, no firmware reload) | no shutdown
PASS | step 3 60 captures in a row (no shutdown, no firmware reload) | no failure
FAIL | step 4 driver reload: full shutdown on release, boot again | no error on release (expected /^0$/, got: 1)
FAIL | step 4 driver reload: full shutdown on release, boot again | capture: no data (also after a retry)
PASS | step 4 driver reload: full shutdown on release, boot again | booted after the reload
WARN | step 4 driver reload: full shutdown on release, boot again | dmesg: elgato_gchd 1-2:1.0: hardware shutdown failed at step 'decoder and enable writes': -2 (state 0x0001 before, 0x0001 now)
PASS | step 5 replug | stream 720x576 50/1 tt, ~7585 kbit/s
