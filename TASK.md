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
   register without effect), so the hue control is greyed out
   (maintainer 2026-11-28): inactive in the driver
   (`V4L2_CTRL_FLAG_INACTIVE`), greyed out with a note in the settings
   window, text menu and OBS plugin; its value is kept for NTSC.
2. A lost signal on composite/S-video while capturing logs "input N:
   signal lost; detecting again".
3. The T-102 suite's hue and signal-loss checks pass for both TV systems.

## Done so far

- (2) `core.c` mode worker: "signal lost" logged when the decoder reports
  no TV system (`0x88:FA` neither 6 nor 7) in the decoder-status path.
  Build without warnings.
- (1) `gchd_hue_active()` (core.c): the hue control inactive while
  composite/S-video has a PAL source (at load, on an input change, when
  detection notes the standard), under the control handler's lock.
  Settings window: hue slider greyed out, "- no effect on PAL"; text
  menu: "(no effect on PAL)"; OBS plugin: slider disabled, "no effect on
  PAL". Docs: composite.md §12, driver README, README. Build without
  warnings, plugin without warnings.

## Findings

- Recording R17 (2026-11-28, `traces/composite/gchd_composite_PAL_hue_small`,
  analysis §9): PAL source (`0x88:FA` 07/17); every hue step writes
  `0x88:10`-`15` with only `0x88:15` changing, `08` ... `F7`, exactly the
  NTSC values and the driver's; `0x88:12` stays `D0` (no slider ever
  changes it, so it is not a PAL hue). The maintainer saw no change in the
  Windows preview. The decoder's hue has no effect with PAL (PAL decoding
  cancels phase errors; hue is an NTSC adjustment): a device limit, not a
  driver problem. Goal 1 as written cannot be met.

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

Needs a PAL and an NTSC source on composite and OBS with the plugin. The
first command installs this branch; the suite then tests it as installed.

## Maintainer comments

Comments:
- The note "no effect on PAL" looks bad. If you can't dynamically make the setting inactive across the board, then it might be better to just completely hide the setting whenever composite/S-Video is selected as input with a PAL source (don't know if hue is also unavailable on component).
- The window of the settings GUI still has the word "Settings" at the end. Please remove that.

=== summary (T-105, 22457b4 T-105: hue greyed out with a PAL source (device limit, recording R17): inactive control in the driver, greyed out in the settings window, text menu and OBS plugin (maintainer))
PASS | step 2 PAL source: hue inactive | driver: hue inactive with PAL
PASS | step 2 PAL source: hue inactive | Settings window: the Hue slider is greyed out and its label says 'no effect on PAL'?
PASS | step 2 PAL source: hue inactive | Text menu: the Hue item says '(no effect on PAL)'? (Quit the menu.)
PASS | step 2 PAL source: hue inactive | OBS: the Hue slider is greyed out, named 'Hue (degrees), no effect on PAL'? (Close OBS.)
PASS | step 3 signal lost logged | signal lost logged
WARN | step 3 signal lost logged | dmesg: elgato_gchd 1-2:1.0: input 2: signal lost; detecting again
PASS | step 4 NTSC source: hue active | driver: hue active with NTSC
PASS | step 4 NTSC source: hue active | Settings window: the Hue slider is usable and labelled 'Hue (degrees)' without a note? (Close it.)
WARN | step 4 NTSC source: hue active | dmesg: elgato_gchd 1-2:1.0: input 2: signal lost; detecting again

FAIL: 0  WARN: 2
