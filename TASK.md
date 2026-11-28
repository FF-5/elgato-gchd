# TASK T-105 — Analog inputs: hue on PAL, signal loss message

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** implemented; hardware test next
- **Type:** driver (stage 5)
- **Branch:** `feat/analog-fixes` (from `dev` 0.5.17)
- **TODO items:** T-105

## Why

From the T-102 composite deep run (2026-11-28):

1. The hue setting has no effect with a PAL source: the suite measured no
   colour shift at hue ±90 on 576i; the maintainer confirmed it in OBS.
   NTSC works (T-080). The driver writes the hue to the decoder
   (`0x88:15`, from recording R15), but R15 was made with an NTSC source
   (`0x88:FA` low nibble 6), so it is unknown what the Windows software
   writes for PAL.
2. Pulling the cable while capturing logged no "signal lost" (a main event
   since T-103): the loss went through the decoder-status path, which
   logged only a debug message.

## Goal (acceptance criteria)

1. Hue: shifts the colours with an NTSC source; with a PAL source the
   device cannot (recording R17: the Windows software writes the same
   register without effect), so the hue control is inactive in the driver
   (`V4L2_CTRL_FLAG_INACTIVE`) and hidden in the settings window, text
   menu and OBS plugin while a PAL source is on composite/S-video, at
   once when it changes (maintainer 2026-11-28: greyed out with a note
   looked bad); its value is kept for NTSC. Component and HDMI keep it.
2. A lost signal on composite/S-video while capturing logs "input N:
   signal lost; detecting again".
3. The T-102 suite's hue and signal-loss checks pass for both TV systems.
4. The settings window's title is "Elgato Game Capture HD".

## Done so far

- (2) `core.c` mode worker: "signal lost" logged when the decoder reports
  no TV system (`0x88:FA` neither 6 nor 7) in the decoder-status path.
  Build without warnings.
- (1) `gchd_hue_active()` (core.c): the hue control inactive while
  composite/S-video has a PAL source (at load, on an input change, when
  detection notes the standard), under the control handler's lock.
  Settings window, text menu, OBS plugin: the hue hidden while the driver
  marks it inactive (the OBS plugin reads the flag with the device's
  values; a change rebuilds the open properties). Window title "Elgato
  Game Capture HD". Checked: window and text menu with a simulated device
  (flag on/off), plugin properties in a test program. Docs: composite.md §12, driver README, README. Build without
  warnings, plugin without warnings.

## Findings

- T-105 first run (22457b4): 9 PASS, 0 FAIL, 2 WARN (the runner flags
  every "signal lost" line; here it was expected: the cable pull and the
  source swap). Maintainer: the greyed-out hue with "no effect on PAL"
  looks bad: hide it instead, dynamically in all programs (the OBS
  plugin's properties follow the device every 1.5 s, so they hide it at
  once too); the window's title still ended in "Settings". Hue on
  component: available (the colour conversion of the front end, recorded
  on component, works with every source).

- Recording R17 (2026-11-28, `traces/composite/gchd_composite_PAL_hue_small`,
  analysis §9): PAL source (`0x88:FA` 07/17); every hue step writes
  `0x88:10`-`15` with only `0x88:15` changing, `08` ... `F7`, exactly the
  NTSC values and the driver's; `0x88:12` stays `D0` (no slider ever
  changes it, so it is not a PAL hue). The maintainer saw no change in the
  Windows preview. The decoder's hue has no effect with PAL (PAL decoding
  cancels phase errors; hue is an NTSC adjustment): a device limit, not a
  driver problem. Goal 1 as written cannot be met.

- T-105 second run (6f0429b): 8 PASS, 0 FAIL, 1 WARN (an expected
  "signal lost" line): hue hidden in the window, text menu and OBS with
  PAL, back by itself with NTSC and gone again, while the programs were
  open; title. The suite's composite deep run on this branch: PAL hue
  control inactive PASS; NTSC hue FAIL (7 degrees for +-90: the suite's
  measurement, fixed in suite 0.2.9); the device locked up in the audio
  case (the per-capture shutdown, T-106); the signal-loss case not
  reached. Goal 3 is tested with T-106 (this branch merged into
  `feat/keep-running`).

## Hardware test (maintainer)

The programs (`tools/tests/T-105.sh`) and then the suite's composite deep
test (hue per TV system, signal loss):

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-105.sh > tests/T-105.sh
bash gchd-test.sh T-105 --branch feat/analog-fixes
mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test composite deep
```

The first test installs this branch; the suite's composite deep test then
checks goal 3 on it (hue per TV system, signal loss).

Needs a PAL and an NTSC source on composite and OBS with the plugin.

## Maintainer comments

