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

