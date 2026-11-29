# TASK T-107 — The device hangs at a stream stop

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** parked (maintainer 2026-11-29); diagnostics merged into `dev` as 0.5.19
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

- Parked (maintainer, 2026-11-29): not reproducible in about 430 stops
  over three targeted runs (plain, without signal, mode changes, random
  settings, a 90-minute soak); the fourth run (TV system change while
  capturing) not run. To be looked at again if it recurs, after the work
  before the master merge. The diagnostics (the state a stream state
  change stopped at) are merged; the suite's `kernel.log` keeps the whole
  kernel log of a run. If it recurs: that file and the suite's log, and
  the minutes since the start of the run.

- T-107 third run (bd08914): no hang in a 90-minute soak, 200 rounds with
  random settings, 20 of them 3-minute captures. Session length is not
  the cause; about 430 stops without a hang so far. Not yet tested alone:
  the TV system change while capturing (NTSC source swapped for the PAL
  one) that starts the PAL half of every deep run. Fourth run: three
  cycles of NTSC -> PAL while capturing, 40 PAL rounds, PAL -> NTSC.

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

Fourth run of `tools/tests/T-107.sh`: three cycles of an NTSC capture,
the change to the PAL source while capturing (the window shows it), 40
automatic PAL rounds with random settings (every 10th a 1-minute
capture), and the change back to NTSC while capturing. About 10 minutes
per cycle.

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-107.sh > tests/T-107.sh
bash gchd-test.sh T-107 --branch feat/stop-diag
```

Needs an NTSC and a PAL source for composite (swapped three times each way).

## Maintainer comments

