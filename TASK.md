# TASK T-105 — Analog inputs: hue on PAL, signal loss message

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** signal loss message done; hue on PAL: a device limit (R17); how to present it: maintainer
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

1. Hue ±180 shifts the colours with a PAL source as with NTSC (as the
   Windows software does; recording R17).
2. A lost signal on composite/S-video while capturing logs "input N:
   signal lost; detecting again".
3. The T-102 suite's hue and signal-loss checks pass for both TV systems.

## Done so far

- (2) `core.c` mode worker: "signal lost" logged when the decoder reports
  no TV system (`0x88:FA` neither 6 nor 7) in the decoder-status path.
  Build without warnings.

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

First recording R17 (TODO.md): composite or S-video with a **PAL** source,
capturing in the Windows software, hue 0 → −180 → 0 → +180 → 0, a few
seconds each; please note whether the preview's colours change. The test
follows once the hue is fixed.

## Maintainer comments

