# TASK T-108 — Component: compliance, signal lost while capturing

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** in progress, branch `fix/component-signal` (0.5.24)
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
2. A cable pulled while capturing (component): "input N: signal lost"
   logged, the input reporting no signal while it is out, a black
   picture in OBS (a plain viewer keeps its last picture: no data
   comes), the picture back by itself ("signal detected") when it is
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
- 0.5.23 (from R18): no signal from the signal flags `0x9C:2B/2A` (not
  F8/FA) as the Windows software; then stop and detect again (start when
  the source is back), the input reporting no signal meanwhile, so the
  OBS source shows its black picture.
- 0.5.24: the detection accepts a component source only with 2B/2A at
  F8/FA and a field rate in 66/65 (it took the held timing value for a
  source and started with the cable out, run 3).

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

- R18 (maintainer, 2026-11-29, 720p60, green cable pulled three times):
  the Windows preview shows the software's own "no signal" screen, never
  the last picture. Windows polls `0x9C:2B/2A` (F8/FA with a source,
  B2/B2 from the pull; F8/FA in every mode of every other component
  recording), at the first B2 writes the back-end neutral block, stops
  (STOP, NULL), and at F8/FA configures and starts again (about 1.6 s
  later). `66/65` and `68/67` do not change in its poll. Analysis on
  `traces` (component analysis, signal lost while capturing).

- T-108 run 3 (0.5.23, 2026-11-29): compliance PASS; at every pull the
  poll read 2B/2A = B2/B2 and logged "signal lost; detecting again"
  (PASS), the picture came back by itself (PASS); but the input never
  reported no signal (FAIL) and OBS kept its last picture (FAIL). The
  detection, run right after the stop, read 68/67 (the last mode's
  value, held with the cable out) and 66/65 B490 ... B4BE, took it for
  the old mode, configured and started with the cable out; that START
  timed out after about 25 s (state-change timeout, -110, the dmesg
  WARN lines) and the next one, with the cable back, worked. So the
  device was never "without signal" for the input status or OBS.

## Hardware test (maintainer)

T-108, fourth run (0.5.24, the same steps): each pull in two prompts (out, back), the
input's no-signal status checked while out; at the end one pull with OBS
(its Elgato source on component, 576p) to look at the black picture:

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-108.sh > tests/T-108.sh
bash gchd-test.sh T-108 --branch fix/component-signal
```

The test's own window keeps its last picture while the cable is out
(no data comes; a plain viewer cannot show anything else). Paste the
summary (and the log if something fails).

## Maintainer comments

=== summary (T-108, fec3bb4 TASK: T-108 run 3 to Findings (the detection took the held timing for a source); fourth run; comments emptied)
PASS | step 2 v4l2-compliance on component | v4l2-compliance: 0 failures
PASS | step 3 green cable pulled while capturing (60 Hz) | signal lost logged
PASS | step 3 green cable pulled while capturing (60 Hz) | input reports no signal
PASS | step 3 green cable pulled while capturing (60 Hz) | source found again after the loss
PASS | step 3 green cable pulled while capturing (60 Hz) | The picture came back by itself after the cable was put back?
PASS | step 4 all three video cables pulled while capturing (60 Hz) | signal lost logged
PASS | step 4 all three video cables pulled while capturing (60 Hz) | input reports no signal
PASS | step 4 all three video cables pulled while capturing (60 Hz) | source found again after the loss
PASS | step 4 all three video cables pulled while capturing (60 Hz) | The picture came back by itself after the cable was put back?
PASS | step 5 green cable pulled while capturing (50 Hz) | signal lost logged
PASS | step 5 green cable pulled while capturing (50 Hz) | input reports no signal
PASS | step 5 green cable pulled while capturing (50 Hz) | source found again after the loss
PASS | step 5 green cable pulled while capturing (50 Hz) | The picture came back by itself after the cable was put back?
PASS | step 6 green cable pulled while capturing in OBS (50 Hz) | While the cable was out, OBS showed a black picture (not the last picture frozen)?
PASS | step 6 green cable pulled while capturing in OBS (50 Hz) | The picture came back by itself in OBS?

FAIL: 0  WARN: 0
