# TASK T-109 — "H.264 Level 3.1" instead of "Allow 50/60 fps"; help for every setting

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** done (2026-11-30), merged into `dev` as 0.6.0
- **From:** T-102 component deep runs (2026-11-29/30) and the
  maintainer's decision. T-102 continues on `feat/test-suite` once this
  is merged.

## Why

"Allow 50/60 fps" off was documented as 720p at 30 frames per second. It
is not: the driver's capture has 60 pictures per second, a recording of
the Windows software with the option off is 59.94 frames per second
(maintainer, VLC), and the driver's encoder fields equal the Windows
recording's (drvemu, 110 of 110, on and off). What the option does: for
480p/576p/720p sources a stream within H.264 level 3.1, for older players
(720p up to 15 Mbit/s with GOP 8, 480p/576p the long GOP); the stream
signals 60000/1001 (by H.264 29.97, the Windows software's "30p").

Maintainer: name it for what it does, "H.264 Level 3.1", on meaning level
3.1; floating help or help icons for the settings in the settings window
and the OBS plugin, saying how a setting helps (e.g. compatibility with
older players).

## Goal

1. Control "H.264 Level 3.1" (default off), the inverse of the old one;
   inactive (hidden in the programs) for the sources it does not change.
2. Settings files and profiles of 0.5 keep their meaning (inverted on
   load); OBS scenes of 0.5 converted.
3. The frame rate reported for 720p at level 3.1 is the source's.
4. Every setting has a help text: tooltip and icon in the settings
   window, OBS's help icon in the plugin, the menu text in the text menu
   (level 3.1, color range, stretch).
5. Docs say what the option does.

## Done so far

- 0.6.0: all of the goal (driver, gchd-profile, settings window, text
  menu, OBS plugin, udev rule, docs). Build without warnings (driver,
  OBS plugin); settings window rendered with a stand-in device (the
  help icons shown).
- Test suite 0.5.0 (`tests`): the case "H.264 Level 3.1" (active for
  480p/576p/720p, inactive otherwise; on and off: highest bitrate, H.264
  level in the stream, CBR, the source's frame rate); persistence with
  level 3.1 on.

## Findings

- T-109 run 1 (0.6.0, stopped by the maintainer at step 4): PASS the
  control (bool, default off, no allow_50_60_fps), H.264 level 31 in the
  stream with it on and 40 off, a 0.5 settings file with allow_5060=0
  loads as level 3.1 on and is rewritten with level31, a 0.5 profile
  with allow_50_60_fps=0 loads as level 3.1 on, new profiles hold
  h_264_level_3_1. FAIL the frame rate reported (30): asked before any
  capture, no source detected yet, so the last source seen was reported
  (a test error; "active with 720p" passed for the same reason: active
  while no source is known). Maintainer: no window to set the PS3's
  output (added); the help texts too long and technical: now one short
  sentence each ("H.264 Level 3.1": makes the video playable on older
  devices, at a lower bitrate).

- T-109 run 2 (0.6.0, 2026-11-30): 25 PASS, 0 FAIL. The control (level
  31 on, 40 off in the stream, the frame rate reported 60), 0.5 settings
  files and profiles inverted, inactive with 1080i and active with 720p
  (detected with the window open), the settings window, text menu and
  OBS switch it and hide it with 1080i, help shown everywhere.
  Maintainer: the help icons, not aligned with each other, do not look
  nice; the tooltip is enough, also over the control the user
  interacts with: icons removed, the tooltip on the name and on its
  control (slider, list, switch; checked in a rendered window: 12 names,
  12 controls). Maintainer: everything in en-US (driver, programs,
  documentation, development files, communication): converted
  (color, gray, behavior, license, analyze, signaled, canceled, labeled,
  acknowledgment, synchronizes); the driver's machine code identical
  (compare-objs), one log message's text changed; H.264 syntax names
  (`colour_primaries`) keep the standard's spelling; RULES C7.

## Hardware test (maintainer)

Done (run 2). The tooltips on the controls are seen in the next test of
the settings window (T-102 piece c).

## Maintainer comments

