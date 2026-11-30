# TASK T-102 — Test suite

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** pieces (a) and (b) written (composite, S-video, component, HDMI); component and HDMI hardware tests next
- **Type:** test suite (stage 5), on the orphan branch `tests`
- **Branch:** `feat/test-suite` (from `dev`, now 0.5.16) for TASK/TODO; the
  suite itself on `tests` (RULES B3)
- **TODO items:** T-102 (stage 5), T-090 (runs it)

## Why

One test file per task tested what changed. Before the release the whole
driver and its programs need deep tests, a quick check, and a way for
other people to test what the maintainer cannot (the original GCHD
models, HDMI 1080i) and report it in an issue (maintainer, 2026-11-27).

## Goal (acceptance criteria, draft)

1. Orphan branch `tests`, separate from development and releases; a
   tester fetches only it.
2. One launcher, `gchd-test`, with a menu: one input (composite,
   S-video, component, HDMI) or program (settings window, text menu, OBS
   plugin, installer), the full deep test, the full fast test, and the
   cases that need outside testers with a direct link to their GitHub
   issue.
3. Driver tests per input, automated: the tester is only asked to change
   cables/inputs or the source's mode (with a viewer window open, as with
   the PS3). Everything for that input: each source mode the tester has
   and mode changes while capturing, output sizes, stretch / Allow
   50/60 fps / color range, bitrate modes and limits, picture settings
   and audio gain, formats, close and reopen, unplug while capturing,
   settings kept after replug and module reload, v4l2-compliance.
4. Program tests (settings window, text menu, OBS plugin, installer): the
   tester uses the program as told; the suite checks the result through
   the driver.
5. Each test case is tagged deep or fast in one place; the fast test runs
   the fast ones of every part (general function in a short time).
6. At the end a summary to paste into an issue: device (USB ID), kernel,
   distribution, driver version, PASS/FAIL/SKIP per case, the log file.
7. A README for testers: what each part needs (sources, cables, OBS),
   how to run it, how to report.

## Plan (proposed; open points below)

1. **Layout** of `tests`:
   `gchd-test` (launcher), `lib/runner.sh` (the helpers of today's
   `gchd-test.sh`: steps, `expect`, `capture`, `prompt`, `confirm`,
   dmesg check, summary), `lib/links.conf` (issue links, in one place:
   the repository URL may change with T-093), `parts/` one file per part
   (`composite`, `svideo`, `component`, `hdmi`, `window`, `menu`, `obs`,
   `install`), `README.md`.
2. **Test cases** as functions registered with a tag:
   `case fast "composite: capture 480i" t_composite_capture`; a part runs
   its cases in order; the fast test only those tagged fast.
3. **What is tested:** one driver build for everybody, no separate
   development version. The detailed log messages the tests rely on move
   behind a `debug` module parameter (T-103), off by default and
   switchable while the driver runs
   (`/sys/module/elgato_gchd/parameters/debug`). The fast test checks
   function only, on the driver as installed, with the default (quiet)
   logging; the deep test switches `debug` on for its run and off at the
   end, so it gets the detailed messages from a release build too. The
   maintainer can still build and install a checkout first (`--repo DIR
   --branch NAME`, as today).
4. **Sources the tester has:** at the start of each part the suite asks
   which sources and modes are available (e.g. composite: NTSC 480i, PAL
   576i, 240p/288p; component: 480i … 1080p; HDMI: which modes the
   source can output); cases for missing ones are SKIP, not FAIL.
5. **Automatic checks where eyes were needed so far:** picture settings
   measured on captured frames (`ffmpeg` `signalstats`: brightness moves
   the average luma, saturation −100 gives zero saturation, contrast
   widens the luma spread); audio gain measured as the level difference
   with a steady sound (when the tester has one, else only "louder /
   quieter"). `confirm` stays for what cannot be measured.
6. **Outside-tester cases:** the menu lists "Original Game Capture HD
   (0044/004e/0051)" and "HDMI 1080i" with their issue links; each runs
   the matching part and ends with the summary for the issue. The issues
   are created at the first `master` merge (T-100); until then the links
   point to the repository's issue list.
7. **Delivered in pieces**, each tested on hardware before the next:
   (a) framework, launcher, composite deep and fast; (b) S-video,
   component, HDMI; (c) settings window, text menu, OBS plugin,
   installer; (d) outside-tester cases, README, issue texts for T-100.

## Decisions (maintainer, 2026-11-28)

- What is tested: the maintainer asked whether the deep test needs a
  development build with the log messages. Agreed instead (proposal,
  2026-11-28): the same build for everyone, the detailed messages behind
  a `debug` parameter (T-103): quiet by default for users, on for the
  deep test and for troubleshooting (an issue can ask for a log with
  `debug` on). A second build would be one more thing to install and to
  keep equal to the release.
- Everything that can be measured is checked automatically (picture from
  captured frames, audio levels); the tester checks only the rest.
- `tools/gchd-test.sh` and `tools/tests/` stay for task tests until the
  suite replaces them.

## Done so far

- Piece (a) on `tests` (suite 0.1):
  - `gchd-test`: menu (parts, full fast, full deep, cases for other
    testers with their issue links, case list), or `PART|all fast|deep`
    on the command line; `--repo DIR --branch NAME` installs a checkout
    first (its installer, core part); summary with device, driver,
    distribution, kernel, PASS/FAIL/WARN/SKIP per case; log and captures
    in `~/gchd-test-logs/`.
  - `lib/runner.sh`: results, `prompt`, `confirm`, `ask_yn`, `have` /
    `needs` (sources the tester has; missing ones SKIP), `expect`,
    `check` (numbers), `capture` (stream size, rate, field order, audio,
    bitrate), viewer window, the kernel log read from a mark (never
    cleared), `debug` on for the deep test only, off at the end.
  - `lib/measure.sh`: picture statistics of captured frames (ffmpeg
    `signalstats`: luma average and spread, saturation, hue), audio level
    (`volumedetect`), aspect ratio.
  - `parts/analog.sh` (shared by composite and S-video) and
    `parts/composite.sh`: 17 cases, 6 fast (capture at the source's mode,
    output sizes, CBR measured, brightness/saturation measured, H.264,
    v4l2-compliance) and 11 deep only (every source mode, mode change and
    60/50 Hz change while capturing, stretch, VBR / limits / per output
    size / change while capturing, contrast / saturation / hue and a
    change while capturing, audio gain with a steady sound, close and
    reopen, signal lost, USB unplugged while capturing with the ready
    message, settings kept after replug and reload).
  - `README.md` for testers, `lib/links.conf` (issue links in one place).
  - Maintainer (2026-11-28, first attempts): the device was not found
    (the suite looked for the wrong device name; now `/dev/elgato-gchd` or
    any device of the driver); a window shows the source whenever the
    tester has to set it; the analog parts run in rounds, one per TV
    system: every NTSC case, then every PAL case (switching between them
    often means another device), the 60/50 Hz change while capturing
    between the rounds, the TV-system-independent cases once at the end
    (suite 0.2).
- Checked offline (a recorded stream as the device, a simulated
  `v4l2-ctl`): the whole flow of the fast and deep test, the
  measurements on real captured frames; shellcheck clean.

## Findings

- Composite deep, first run (suite 0.2, driver 0.5.16), stopped by the
  maintainer in the stretch case. PASS: capture 480i (720x480, 60000/1001,
  top field first, NTSC), every mode (480i, 240p detected), output sizes
  640x480 and 480x360 (progressive, 30000/1001). FAIL: the mode change
  back to 480i (the driver did follow it: "analog mode now 480i" logged;
  the test's mark came after it). Stretch: both captures without data
  (after 480x360 and back to 720x480): cause unknown, the case's kernel
  messages were not in the log: the kernel log buffer was full, so its
  line count (the suite's mark) no longer grew. Fixed in suite 0.2.1:
  marks by time stamp, a capture without data logs the driver's last
  messages at once, Ctrl-C keeps them and prints the summary. To see in
  the next run whether the driver gives no data after 480x360 -> 720x480.
- Maintainer: the mode change test should not ask to change the source
  with a window; it should ask whether the source changes between 240p
  and 480i (576i/288p) and check the changes. Now: the question in the
  setup, then a capture of up to 90 s while the source changes as in use,
  both directions checked in the driver's messages, the stream checked.
- Maintainer: the stretch case took long (the two captures without data,
  each retried).

- Composite deep, second run (suite 0.2.1, driver 0.5.16), stopped by
  the maintainer after the device stopped responding. PASS: NTSC and PAL
  capture (720x480 60000/1001 and 720x576 50/1, top field first,
  standards), every mode (480i, 240p, 576i, 288p detected), the
  480i/240p changes while capturing (followed both ways), output sizes
  (640x480 and 480x360, progressive, 30000/1001 and 25/1), the TV system
  change 480i -> 576i while capturing (followed; meanwhile one "capture
  start failed: -110" / "state-change timeout" while the cables were
  swapped, the driver retried). Suite problems, fixed in 0.2.2: every
  measured number had a decimal comma (the maintainer's locale), so the
  comparisons failed (now C locale); the stream check of the mode change
  read two lines; stretch gives a 20:11 display aspect (the Windows
  software's width), the check wanted exactly 16:9 (now: wider than 1.7);
  CBR measured 8.9 Mbit/s for 11.25 because the bitrate was taken over
  the capture time including the device's start (now over the stream's
  duration); the first picture measurement was dark (the device's first
  pictures; now measured after 2.5 s). The PAL 576i/288p change failed:
  the source did not switch by itself (maintainer: a PS1's start screen
  is 576i and goes to 288p; to retry).
- The device stopped responding after the 576i CBR capture: the stop
  sequence failed at 'IDLE' (-5, state 0xffff) and every later open hung
  60 s. New driver task T-104 (`feat/device-reset`): reset the device on
  the USB bus after a failed stop. Cause of the lockup unknown (once).

- Maintainer (2026-11-28): every test must work on any machine, e.g. a
  decimal comma. Suite 0.2.3: `LC_ALL=C` in the launcher and the runner
  library; checked with the German locale (the second run's "Y 4,0 ->
  120,6" failures reproduced without it, correct with it), with mawk
  (Debian/Ubuntu) and gawk (Fedora/Arch), and with a kernel log without
  time stamps (read by line count then). README: any distribution, any
  language setting.

- Maintainer (2026-11-28): divert the kernel log to a file for the whole
  test instead of reading the kernel's buffer. Suite 0.2.4: `dmesg
  --follow` writes every message to `kernel.log` (next to the suite's log)
  as it appears, so the buffer's size no longer matters; the marks are
  line numbers in that file; the follower stops at the end and on Ctrl-C.
  Fallback where `dmesg` cannot follow: the direct reading (time stamp or
  line count). Checked with a simulated kernel log (new messages found
  after each mark, follower stopped) and the fallback.

- Composite deep, third run (suite 0.2.5, driver feat/device-reset):
  62 PASS, 7 FAIL, complete. PASS: everything of both TV systems (480i,
  240p, 576i, 288p, changes both ways while capturing, the 60/50 Hz
  change, output sizes, stretch 15:11 / 20:11, CBR 11.99 Mbit/s for
  11.25), audio gain (-6, -12, +6, +12 dB measured exactly), contrast,
  saturation, a change while capturing without restart, H.264, close and
  reopen, the replug (ready message), settings after replug and reload,
  compliance. FAIL, all of the suite (fixed in 0.2.6): brightness -100 on
  the PS2's dark menu (Y 4.2 -> 1.6: a dark picture cannot get darker;
  now also compared with +100, and a warning for dark or colorless
  pictures; the prompts ask for a bright screen); bitrate out of range:
  the driver refuses it (the value stays), the test wanted it limited
  (now either); 640x480 shares the bitrate of 480i/576i by design (now
  480x360 against 720x480); hue +-90 had no effect on the PAL source.
  I first changed the test to only report hue on PAL; wrong (maintainer
  2026-11-28: hue does not work on PAL in OBS either, and a test is never
  adapted to its result, RULES G8). It is a driver problem: T-105 (the
  Windows recording R15 was NTSC; R17 with a PAL source needed). The hue
  check is per TV system and fails on PAL until fixed. The pulled cable
  was noticed only as "decoder status changed while capturing" (debug),
  no "signal lost": a driver gap too (T-105 logs it now); the test still
  expects "signal lost". The brightness -100 check stays strict: a
  picture too dark or colorless to measure makes the tester show a
  brighter screen once, else SKIP, never PASS (suite 0.2.7).
- Maintainer: the composite test should run only composite tests, not
  install/uninstall. The installation at the start came from `--repo`
  (development: installing a branch); it now says so and keeps the
  installer's output in the log. Installer tests become their own part
  (piece c), run only when chosen.

- Suite 0.2.7: S-video part (the analog cases, input 3; sources asked
  again per input).

- Composite deep on 0.5.18 (`feat/keep-running`, suite 0.2.9): 70 PASS,
  1 FAIL (signal lost, a driver gap fixed in T-105/T-106), no lockup: the
  composite part is complete. S-video added (0.2.7), not yet run on
  hardware.

- S-video deep, first run (0.5.18, suite 0.2.9): every 480i/240p case
  and the 576i/288p cases up to the output sizes PASS (the analog cases
  as on composite, hue on NTSC shifted, PAL inactive); then the device
  hung at the stream stop when the viewer closed (T-107; the 640x480
  capture only waited for it). The rest of the run is not meaningful.

- T-107 (the stop hang) parked by the maintainer (2026-11-29), see
  TODO "Later"; the suite keeps the whole kernel log for when it recurs.
- Piece (b), suite 0.4: component part (rounds per source mode: capture
  at the source size with the DV timings, the offered output sizes with
  captures, Allow 50/60 fps (720p at 30/25 off; 480p/576p keep their
  rate), CBR measured; once: picture settings with contrast and hue,
  bitrate VBR/limits/per output size/change while capturing, a source
  mode change while capturing, audio gain, H.264, reopen, the green cable
  pulled, USB unplug, settings after replug and reload, compliance) and
  HDMI part (the same cases, modes 480p ... 1080p25 and 1080i for outside
  testers; color range of RGB sources measured, Expanded wider than
  Standard and without an encoder restart; no analog audio gain). Frame
  rates are patterns (60/1 or 60000/1001). Dry run of the component flow
  with a simulated device.
- Composite deep and S-video deep (dev 9851436, driver 0.5.19, suite
  0.4): 71 PASS, 0 FAIL each. NTSC 480i/240p and PAL 576i/288p: captures,
  mode detection, the mode change while capturing, output sizes, stretch,
  CBR, picture measured (hue shifted on NTSC, inactive on PAL), the TV
  system change while capturing; once: bitrate VBR/limits, contrast and
  saturation, audio, H.264, reopen, signal loss, unplug, persistence,
  compliance. No device hang (T-107) in either run.
- Component deep (same build, suite 0.4) stopped by the maintainer after
  the 480i round (7 PASS, 1 SKIP: Allow 50/60 fps does not apply to
  480i): the suite asked for 576i next, a swap to the PAL console and
  back to the NTSC one for 480p. Suite 0.4.1: component and HDMI ask for
  a 60 Hz and a 50 Hz source and their modes, run every 60 Hz mode
  first and every 50 Hz mode at the end (one swap); the mode change
  while capturing uses a mode of the same source; mode names carry the
  TV system (720p60/50, 1080i/1080i50, 1080p60/50), so each expected
  frame rate is its system's.

- Component deep (dev 9851436, 0.5.19, suite 0.4.1): 92 PASS, 3 FAIL,
  4 SKIP. Sources: 60 Hz 480i, 480p, 720p60, 1080i, 1080p60; 50 Hz 576i,
  576p. Every capture, DV timings, output size, CBR, picture setting
  (hue shifted), bitrate, mode change while capturing (576p -> 576i),
  audio gain, H.264, reopen, unplug and persistence case PASS.
  - FAIL Allow 50/60 fps off at 720p60: a test error. The stream
    signals 60000/1001 also when it carries 30 frames per second (the
    documented behavior, as Windows), and the case read the signaled
    rate; the bitrate fell from 27.3 to 11.9 Mbit/s with the option off.
    Suite 0.4.2 counts the frames from their time stamps (checked on
    test streams: 30.0 and 59.9).
  - FAIL signal lost: the green cable pulled at 576p (twice) while
    capturing; no "signal lost", the stream went on (data all the time,
    the last picture frozen; maintainer: it should be black). The
    driver's poll (`0x9C:66/65`, `68/67` every 0.75 s) saw nothing
    (no restart). Also: the HD poll logged no signal only as the debug
    "source mode changed". And the case's "source found again" PASS
    proved nothing: it matched the detection logged when the window
    opened, before the pull (also on composite/S-video). Driver 0.5.20
    (`fix/component-signal`, T-108): "signal lost" logged by the poll,
    the polled values logged (debug). Suite 0.4.2: found again must come
    after the loss; the black picture is a question of its own. R18
    (Windows) wanted.
  - FAIL v4l2-compliance (G/S_CTRL, bitrate 0x009909cf, value out of
    range): `VIDIOC_S_DV_TIMINGS` set a new source mode without updating
    the bitrate control's range. Fixed in 0.5.20.

- T-108 done (`fix/component-signal`, merged into `dev` as 0.5.24,
  2026-11-29; its TASK.md on `dev`): compliance fixed; signal lost while
  capturing from the signal flags `0x9C:2B/2A` (R18), stop, the input
  reporting no signal (OBS shows black), start when the source is back.
  Run 4: 15 PASS, 0 FAIL. Suite 0.4.3: the signal-loss case asks for the
  pull and the return separately and checks the no-signal status; the
  black-window question is gone (the test's window is a plain viewer,
  which keeps its last picture while no data comes); the black picture
  is an OBS case for piece (c).

- Component deep, second run (dev 88831c0, 0.5.24, suite 0.4.3): 98
  PASS, 2 FAIL, 4 SKIP. The signal-loss case (no-signal status, back by
  itself) and everything else PASS. Maintainer: "some of the same
  errors as before".
  - FAIL v4l2-compliance, the same two G/S_CTRL bitrate failures, this
    time after the driver reload of the persistence case (T-108 ran it
    on a fresh install and passed): `VIDIOC_S_INPUT` starts the
    detection in the background, which sets the source mode (another
    output mode) without updating the bitrate range; compliance's
    `S_DV_TIMINGS` had set another one. Fixed in 0.5.25
    (`fix/compliance-allow`): the range follows every detection.
  - FAIL Allow 50/60 fps off at 720p60: 59.8 frames per second counted
    from the time stamps (the time stamps pass through the driver
    unchanged). The driver programs the Windows software's half-rate
    encoder fields (GOP 8, 15000 kbit/s, 60000/1001 on the _bl stream);
    "30 frames per second" was read from those fields, never measured
    in a stream. Open: whether the device sends 60 frames with every
    second one a repeat (the bitrate does drop, 27.3 -> 11.9 Mbit/s) or
    60 real pictures. Suite 0.4.4 counts pictures (repeats apart) and
    logs both counts; the captures of this run can answer it now.

- Component deep, shortened (720p60 only; 0.5.25 `fix/compliance-allow`,
  suite 0.4.4): 39 PASS, 3 FAIL, 2 SKIP. Compliance 0 failures also
  after the reload (PASS): 0.5.25 merged into `dev`.
  - FAIL Allow 50/60 fps, off and on: no numbers ("none"): the picture
    counter used a gawk function, Linux Mint's awk is mawk. Fixed in
    suite 0.4.5 (checked with mawk). Maintainer: the Windows software
    reports the output as 30p with the option off, the bitrate range
    15.0 down to 4 Mbit/s (the driver: 15000 kbit/s, lowest VBR average
    4.0, the same). Still open whether the device's 60 frames per
    second carry 30 pictures (repeats) or 60.
  - FAIL contrast +100 (spread 120.1 -> 90.9): a bright picture (90% of
    luma 203.4); contrast +100 scaled it away from black (10% 83.3 ->
    163.1, 2.2 times) and the top was cut off at 254, so the spread
    shrank. A measurement error, not the driver: suite 0.4.5 checks the
    dark end's distance from black when the top clips.

- Component deep, 720p60 (dev 1310d1e, 0.5.25, suite 0.4.5): 41 PASS,
  1 FAIL, 2 SKIP. Contrast (now measured on the bright picture),
  compliance after the reload and everything else PASS. FAIL Allow
  50/60 fps off: 59.9 frames and 59.9 pictures per second (on: 59.7 /
  59.7): 60 real pictures, no repeats. The emulator (`tools/drvemu`)
  runs the driver's programming against the Windows recording
  (`gchd_component_modes_output-sizes_5060fps_small_part2`): 720p60
  off (99-106.5 s) and on (86-92.3 s) 110 encoder fields each, none
  different; for the option change Windows makes no front-end writes.
  The driver programs what Windows programs; with the option off the
  only timing fields are `time_scale_l_bl = 60000`,
  `num_units_in_tick_bl = 1001` (by the H.264 convention 29.97 frames
  per second: probably the Windows software's "30p"). Not known: whether
  Windows' own stream carries 30 or 60 pictures per second. Until then
  the expectation (30 pictures per second off) stays.

- Allow 50/60 fps settled (maintainer, 2026-11-30): the Windows
  software's recording with the option off is 59.94 frames per second at
  a lower bitrate (VLC), as the driver's. The option encodes within
  H.264 level 3.1; renamed "H.264 Level 3.1" with the inverse sense, and
  help for every setting: T-109 (`feat/level31`, 0.6.0). Suite 0.5.0
  needs 0.6.0 (the new control). The quick count of the earlier
  captures is no longer needed.

- T-109 done (0.6.0 on `dev`, 2026-11-30): "H.264 Level 3.1", tooltips
  for every setting, en-US everywhere (RULES C7). Suite 0.5.1 (en-US).

- Component deep (dev f03c7db, 0.6.0, suite 0.5.1): 126 PASS, 1 FAIL.
  Every mode of both sources, H.264 Level 3.1, signal loss, contrast:
  PASS. FAIL v4l2-compliance again (bitrate, G/S_CTRL, on two of the
  four inputs, after the reload of the persistence case). Maintainer:
  why does it keep failing? The two earlier fixes (0.5.20, 0.5.25) were
  real range bugs but not this one. v4l2-compliance (v4l-utils 1.26.1,
  testSimpleControls) reads the control, writes the same value back and
  checks the value the write returns (line 498). The bitrate control is
  volatile; V4L2 never updates a volatile control's stored value (not
  on a set, not on a range change) but returns it from a set: the
  driver's was the value from its load, from the remembered settings
  (e.g. 30 Mbit/s of a 1080 source), outside the range of composite and
  S-video (up to 19.98 Mbit/s). It fails only after loads with such a
  value remembered: hence some runs only. Fix 0.6.1
  (`fix/bitrate-cur`): the stored value follows the bitrate in use.
  T-110 shows the failure with 0.6.0 and checks the fix.

- T-110 (2026-11-30): the installed 0.6.0 failed compliance as
  predicted after a load with the 1080i top bitrate remembered (the same
  two G/S_CTRL bitrate failures); 0.6.1 passed after loads with the 1080i
  and the 720p bitrates and without a reload (0 failures each). Merged
  into `dev` (0.6.1). Component deep is complete.

- HDMI deep (dev 75c995e, 0.6.1, suite 0.5.1, the laptop): 142 PASS,
  5 FAIL, all in the H.264 Level 3.1 case. Maintainer: mostly test
  assumptions; on HDMI level 3.1 does halve the frame rate. Confirmed:
  720p60 29.8 and 720p50 24.8 frames per second with it on; the Windows
  recording `gchd_hdmi_720p60_input_small` programs HDMI 720p with the
  option off at 60/1 on both streams (as its 640x480 output), component
  only signals 60000/1001 on the second stream (60 pictures per second).
  The driver programs both as Windows; it reported HDMI 720p at level 3.1
  at the source rate since 0.6.0: half again in 0.6.2
  (`fix/hdmi-level31`), help "(HDMI 720p: also half the frame rate)",
  docs (hdmi.md §4). The test expected the source rate on both inputs
  (wrong for HDMI) and counted pictures: a still desktop gives small real
  frames that the count took for repeats (576p: 49.8 frames, 43.2
  "pictures"); suite 0.5.2: HDMI 720p half, frames per second from the
  time stamps.

- HDMI deep with 0.6.2 (the level 3.1 modes 480p, 720p60, 576p, 720p50):
  107 PASS, 0 FAIL. 0.6.2 merged into `dev` (T-111). Maintainer: no
  steady-sound question in HDMI (the analog audio case is component's):
  suite 0.5.3. Composite, S-video, component and HDMI deep complete.
- Piece (c), suite 0.6.0: the program parts. Settings window, text menu
  and OBS plugin: the tester uses the program as told (input, size,
  bitrate, stretch, picture and audio gain, profiles), the suite checks
  the result through the driver; what needs eyes (follows other
  programs, hidden settings, help, OBS black on signal loss) is a
  question. Installer: an update with every part (the source folder's
  version loaded, files present, the menu entry in Preferences >
  Hardware, settings kept), and in the deep test uninstall (firmware
  too) and install again (needs `GameCaptureSetup*.msi` in `firmware/`,
  else SKIP). Dry run with a stand-in device.

## Hardware test (maintainer)

The program parts (suite 0.6.0), the source on composite. The installer
first (its fast case updates every part from the checkout, `dev`), its
deep case (uninstall and install again) last:

```sh
cd ~ && git -C elgato-gchd fetch origin
rm -rf gchd-tests && mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch dev install fast
bash gchd-tests/gchd-test window deep
bash gchd-tests/gchd-test menu deep
bash gchd-tests/gchd-test obs deep
bash gchd-tests/gchd-test install deep
```

Paste the summaries (and anything awkward).

## Maintainer comments

