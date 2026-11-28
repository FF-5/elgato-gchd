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
- Signal loss logged by the mode worker's polls (T-105 goal 2).
- `.soft_unbind = 1`; `gchd_hw_init()`: a device still running is shut
  down before the boot.
- Build without warnings.

## Findings

- T-106 second run (89dbf31): 9 PASS, 0 FAIL: two driver reloads (the
  shutdown on release without error, the boot from the boot state,
  captures after it). Suite composite deep on this build (with T-105):
  70 PASS, 1 FAIL, no lockup. Everything of both TV systems, NTSC hue
  shifted (144 -> 160 / 127 degrees, the suite's new measure), PAL hue
  inactive, audio gain, close/reopen, replug, settings after replug and
  reload, compliance. FAIL: "signal lost" not logged for the pulled
  cable: the mode worker reacts only to the other TV system, not to none,
  so nothing happened while the cable was out; on its return the
  decoder's re-check reconfigured with PAL already back (FA=7), so the
  T-105 message (in that branch) did not fire; it had passed before only
  because the reconfiguration then came during the loss. Fixed: the mode
  worker logs "signal lost" once after two polls without a TV system
  (counter capped, reset when a TV system is back).

- T-106 first run (3ca67f8): 8 PASS, 2 FAIL, 1 WARN. PASS: the first
  capture boots, no shutdown after it; 60 captures of 4 s in a row with a
  PAL source, all with data, no boot, no shutdown, no failure (293 s);
  the replug. FAIL: the driver reload: the shutdown on release failed at
  its first command (-2, -ENOENT): the USB core cancels a driver's
  transfers before disconnect() unless the driver declares
  `soft_unbind`; the next load then found the device still running
  (STOP), booted it with the path for a shut-down device, and the capture
  had no data. Fixed: `.soft_unbind = 1`; and `gchd_hw_init()` shuts a
  device found still running (STOP, START, NULL, IDLE) down first, then
  boots it as after any shutdown (state 0x12, the path every capture used
  before T-106). The still-running path itself cannot be caused on
  purpose (the release now shuts down).

- T-105 (merged in): its program test passed (second run, hue hidden in
  the window, text menu and OBS, also when the source changes while
  open; title). In the suite's composite deep run its hue check failed on
  NTSC (7 degrees measured for +-90): the suite averaged each pixel's
  hue, which nearly grey pixels swamp; now the direction of the average
  colour (suite 0.2.9; checked with known rotations: 30/90/-90 measured
  30.0/90.3/90.9). Its signal-loss case was not reached (lockup).

## Hardware test (maintainer)

Third run: the signal-loss message (three cable pulls); then T-105 and
T-106 are merged.

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-106.sh > tests/T-106.sh
bash gchd-test.sh T-106 --branch feat/keep-running
```

Needs a PAL source on composite.

## Maintainer comments

I think this was mostly my fault. In the deep test I didn't read carefully and I unplugged the USB cable instead of the composite cable.

=== summary (T-106, 5ae95aa T-105/T-106: 'signal lost' logged by the mode worker after two polls without a TV system)
PASS | step 2 cable pulled while capturing (1) | signal lost logged once
PASS | step 2 cable pulled while capturing (1) | source found again
PASS | step 2 cable pulled while capturing (1) | The picture came back by itself?
WARN | step 2 cable pulled while capturing (1) | dmesg: elgato_gchd 1-2:1.0: input 2: signal lost; detecting again
PASS | step 3 cable pulled while capturing (2) | signal lost logged once
PASS | step 3 cable pulled while capturing (2) | source found again
PASS | step 3 cable pulled while capturing (2) | The picture came back by itself?
WARN | step 3 cable pulled while capturing (2) | dmesg: elgato_gchd 1-2:1.0: input 2: signal lost; detecting again
PASS | step 4 cable pulled while capturing (3) | signal lost logged once
PASS | step 4 cable pulled while capturing (3) | source found again
PASS | step 4 cable pulled while capturing (3) | The picture came back by itself?
WARN | step 4 cable pulled while capturing (3) | dmesg: elgato_gchd 1-2:1.0: input 2: signal lost; detecting again

FAIL: 0  WARN: 3
