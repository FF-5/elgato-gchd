# TASK T-108 — Component: compliance, signal lost while capturing

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** in progress, branch `fix/component-signal` (0.5.22); waiting for R18
- **From:** T-102 component deep run (suite 0.4.1, 2026-11-29): 92 PASS,
  3 FAIL (Allow 50/60 fps: a test error, fixed in suite 0.4.2; the two
  below). T-102 continues on `feat/test-suite` once this is merged.
- **T-107** (stop hang): parked, see TODO "Later" (its TASK.md is in the
  history of `feat/stop-diag`).

## Why

- v4l2-compliance on component: two G/S_CTRL failures (bitrate value
  outside its range).
- The green component cable pulled while capturing: nothing detected,
  the stream went on with the last picture frozen. Maintainer: the
  picture should be black while the cable is out.

## Goal

1. v4l2-compliance on component: 0 failures.
2. A cable pulled while capturing (component; HDMI the same where the
   stream goes on): "input N: signal lost" logged, a black picture while
   it is out, the picture back by itself ("signal detected") when it is
   put back, at 60 and 50 Hz.

## Done so far

- 0.5.20: the bitrate control's range after `VIDIOC_S_DV_TIMINGS` (the
  compliance failures); the HD poll's "no signal" logged as "signal
  lost"; the polled values logged (debug).
- 0.5.21: no signal recognized by the field rate (`0x9C:66/65`); black
  picture by the colour conversion while it is gone, the capture going
  on; the picture settings back with the same mode.
- 0.5.22: the black colour conversion removed (no effect, see run 2);
  detection, log lines and `V4L2_CID_DV_RX_POWER_PRESENT` 0 kept.

## Findings

- T-108 run 1 (0.5.20, 2026-11-29): compliance 0 failures (PASS). The
  three pulls (green at 720p60, all three cables at 720p60, green at
  576p): no "signal lost", the last picture frozen (FAIL), the picture
  back by itself (PASS). The polled values: `0x9C:68/67` kept the last
  mode's value the whole time (BF58, A6B7); `0x9C:66/65` read B4A8 or
  B459 exactly while the cable was out, BA95 (720p) / BB75 (576p) with
  the signal. In the component deep run's detections 66/65 is BA95 in
  every 60 Hz mode (480i ... 1080p) and BB75 in every 50 Hz mode: the
  field rate, as on HDMI. The driver only took AD4D (the value during
  the detection) as no signal. Data flowed all the time (the front end
  keeps sending the last picture).

- T-108 run 2 (0.5.21, 2026-11-29): compliance 0 failures; all three
  pulls: "input 1: signal lost; black picture until it is back" 1.5 s
  after the pull, "signal detected" at the first poll after the cable
  was back (PASS). The picture stayed frozen the whole time (10 s at
  720p60), only a brief black picture just before it came back (FAIL).
  So the colour conversion acts on the new frames from the source only;
  the device repeats its stored last picture after it, and the first
  frames after the cable was back went through the black matrix until
  the poll restored it. The black has to come from a later stage (the
  device's own "no signal" output or the encoder): not in any recording.
  The dmesg WARN lines were the runner flagging "signal lost" (expected
  here; fixed in the test file).

## Hardware test (maintainer)

Needed first: Windows recording **R18**. Component, capturing a 720p60 (or
576p) source in the Windows software: pull the green (Y) cable for 5 s and
put it back, twice; then all three video cables for 5 s. Note what the
Windows preview shows while the cable is out (black, a "no signal"
screen, or the last picture frozen) and the seconds of each pull. Record
with USBPcap, reduce, upload to the top of the `traces` branch:

`tshark -r big.pcapng -Y "usb.transfer_type != 0x03 || usb.endpoint_address.direction == 0" -w small.pcapng`

If Windows also keeps the last picture, there is nothing to copy and the
black picture is a question for you (the driver could stop the capture
instead, but a viewer then keeps the last picture as well).

## Maintainer comments

