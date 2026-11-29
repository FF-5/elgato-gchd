# TASK T-108 — Component: compliance, signal lost while capturing

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** in progress, branch `fix/component-signal` (0.5.21)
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

## Hardware test (maintainer)

T-108 again (0.5.21; the same steps):

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-108.sh > tests/T-108.sh
bash gchd-test.sh T-108 --branch fix/component-signal
```

Paste the summary (and the log if something fails).

## Maintainer comments

