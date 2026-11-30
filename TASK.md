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

## Hardware test (maintainer)

HDMI deep again with 0.6.2 (`fix/hdmi-level31`, suite 0.5.2). To keep it
short, answer yes only for the modes of the level 3.1 case (60 Hz: 480p,
720p60; 50 Hz: 576p, 720p50) and no for the others; everything else
passed:

```sh
cd ~ && git -C elgato-gchd fetch origin
rm -rf gchd-tests && mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch fix/hdmi-level31 hdmi deep
```

Paste the summary.

## Maintainer comments

There is an unnecessary question in the HDMI deep test. The analog audio test is no required here and it's not necessary to ask the user for a steady sound.

== development (--repo): installing the driver of /home/ff5/elgato-gchd (fix/hdmi-level31) before the test
commit: af7295d HDMI: "H.264 Level 3.1" at 720p halves the frame rate, reporte
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.6.2[0m

[1m==> 1/3 Firmware[0m
[32mFirmware found in /lib/firmware/gchd.[0m

[1m==> 2/3 Building the driver[0m
[32mBuilt /home/ff5/elgato-gchd/build/elgato_gchd.ko.[0m

[1m==> 3/3 Installing[0m
Sign command: /usr/bin/kmodsign
Signing key: /var/lib/shim-signed/mok/MOK.priv
Public certificate (MOK): /var/lib/shim-signed/mok/MOK.der

Building module:
Cleaning build area...
make -j4 KERNELRELEASE=6.8.0-146-generic KDIR=/lib/modules/6.8.0-146-generic/build...
Signing module /var/lib/dkms/elgato-gchd/0.6.2/build/elgato_gchd.ko
Cleaning build area...

elgato_gchd.ko.zst:
Running module version sanity check.
 - Original module
   - This kernel never originally had a module by this name
 - Installation
   - Installing to /lib/modules/6.8.0-146-generic/updates/dkms/
depmod...
[32mInstalled with DKMS (rebuilt automatically after kernel updates).[0m
[32mudev rules installed (settings are remembered; device name /dev/elgato-gchd).[0m
[32mProfile command installed: gchd-profile (named sets of all settings).[0m
[32mDriver loaded. Plug in the Game Capture HD; it appears as a /dev/video device.[0m
Watch: v4l2-ctl -d /dev/elgato-gchd -v pixelformat=MPEG && ffplay -f mpegts /dev/elgato-gchd

   installed (0.6.2); its output is in the log
gchd-test hdmi deep 20261130-031907; suite 0.5.2 (2026-11-30); device /dev/elgato-gchd USB 0fd9:005d; driver 0.6.2; kernel 6.8.0-146-generic

##### HDMI (deep test)
ASKED: Is the HDMI source a computer (it sends RGB, e.g. a laptop's HDMI output)? -> yes
$ v4l2-ctl -d /dev/elgato-gchd -i 0
Video input set to 0 (HDMI: Camera, no signal)
ASKED: Do you have a 60 Hz (NTSC) source for HDMI (a console or player of that TV system, or a computer)? -> yes
ASKED: Can the 60 Hz (NTSC) source output 480p? -> yes
ASKED: Can the 60 Hz (NTSC) source output 720p60? -> yes
ASKED: Can the 60 Hz (NTSC) source output 1080i? -> no
ASKED: Can the 60 Hz (NTSC) source output 1080p60? -> no
ASKED: Can the 60 Hz (NTSC) source output 1080p30? -> no
ASKED: Do you have a 50 Hz (PAL) source for HDMI (a console or player of that TV system, or a computer)? -> yes
ASKED: Can the 50 Hz (PAL) source output 576p? -> yes
ASKED: Can the 50 Hz (PAL) source output 720p50? -> yes
ASKED: Can the 50 Hz (PAL) source output 1080i50? -> no
ASKED: Can the 50 Hz (PAL) source output 1080p50? -> no
ASKED: Can the 50 Hz (PAL) source output 1080p25? -> no
ASKED: Can you play a steady sound (a constant tone, e.g. from a phone with a 3.5 mm to RCA cable) into the red/white audio input for the audio level test? -> yes
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
----- 480p
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Connect the 60 Hz (NTSC) source to the Elgato's HDMI input, switch it on and set its output to 480p. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 12754944 bytes, ~15845 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15845 kbit/s, decode errors 1
[PASS] stream 720x480 (60/1|60000/1001) progressive
frames/s and pictures/s (not repeats): 59.7 59.7
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 480 	Total width: 858 	Total height: 525 	Frame format: progressive 	Polarities: -vsync -hsync 	Pixelclock: 27000000 Hz (59.94 frames per second) 	Horizontal frontporch: 16 	Horizontal sync: 62 	Horizontal backporch: 60 	Vertical frontporch: 9 	Vertical sync: 6 	Vertical backporch: 30 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 2 	Flags: CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 480 lines, progressive
--- kernel messages
[53873.572004] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146299 comm=v4l2-ctl
[53873.580008] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146309 comm=bash
[53873.596970] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[53873.596978] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[53873.596981] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[53873.596987] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[53874.739497] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53874.753893] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53874.754082] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53874.754995] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53874.755503] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[53874.756001] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53874.759770] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[53874.760388] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.760635] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.760895] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.761355] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.761611] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.761933] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.762330] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.762575] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.762852] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.763260] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.763523] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.763798] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.764061] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.764308] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.764558] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.764983] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.787314] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.816730] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53874.825912] elgato_gchd 1-2:1.0: START poll=234 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[53874.826290] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53875.140234] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53875.175620] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53875.208956] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53875.242581] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53875.275040] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53883.163929] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146378 comm=v4l2-ctl

=== hdmi: output sizes (480p)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9224192 bytes, ~11902 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30/1  ~11902 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2289664 bytes, ~2832 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30/1  ~2832 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[53883.806127] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146398 comm=v4l2-ctl
[53883.810830] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146401 comm=v4l2-ctl
[53883.825673] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146414 comm=bash
[53883.847861] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[53883.847867] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[53883.847870] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[53883.847875] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[53885.236932] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53885.252222] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53885.252458] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53885.254773] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53885.255307] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[53885.256045] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53885.258118] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[53885.258878] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.259173] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.259480] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.259784] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.260078] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.260359] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.260687] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.260999] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.261315] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.261614] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.261933] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.262212] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.262504] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.262807] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.263110] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.263397] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.287734] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.317032] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53885.324251] elgato_gchd 1-2:1.0: START poll=218 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0152 ack=0
[53885.324616] elgato_gchd 1-2:1.0: START poll=219 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0152 ack=1
[53885.325142] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53885.662590] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[53885.662948] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53885.711213] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53885.754299] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53885.800829] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53885.845383] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53893.161951] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146459 comm=v4l2-ctl
[53893.165858] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146462 comm=v4l2-ctl
[53893.172546] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146473 comm=bash
[53893.190480] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[53893.190487] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[53893.190490] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[53893.190495] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[53894.326176] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53894.341301] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53894.341499] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53894.342391] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53894.342933] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[53894.343309] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53894.347191] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53894.347964] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.348204] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.348446] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.348744] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.349233] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.349496] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.349937] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.350272] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.350607] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.350976] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.351284] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.351709] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.352008] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.352246] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.352489] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.353015] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.374411] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.399581] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53894.413642] elgato_gchd 1-2:1.0: START poll=244 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53894.414509] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53894.840368] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[53894.840528] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53895.012951] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53895.263163] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53895.514073] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53895.641029] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53903.225049] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146518 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 480p
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16617472 bytes, ~15810 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15810 kbit/s, decode errors 0
[PASS] stream 720x480 (60/1|60000/1001) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15810 kbit/s)
frames/s 59.8, pictures/s (not repeats) 59.8
[PASS] level 3.1 1: 60 frames per second (59.8 frames/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16683008 bytes, ~15809 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15809 kbit/s, decode errors 1
[PASS] stream 720x480 (60/1|60000/1001) progressive
$ c_level
30
[PASS] level 3.1 0: H.264 level 30
[PASS] level 3.1 0: CBR 15000 kbit/s measured (15809 kbit/s)
frames/s 59.8, pictures/s (not repeats) 59.8
[PASS] level 3.1 0: 60 frames per second (59.8 frames/s)
--- kernel messages
[53903.910569] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146537 comm=v4l2-ctl
[53903.918012] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146542 comm=v4l2-ctl
[53903.929183] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146553 comm=v4l2-ctl
[53903.934156] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146560 comm=v4l2-ctl
[53903.938373] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146563 comm=v4l2-ctl
[53903.945735] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146576 comm=bash
[53903.964446] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[53903.964458] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[53903.964462] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[53903.964468] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[53905.196542] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53905.212570] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53905.212818] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53905.214458] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53905.215193] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[53905.215741] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53905.218512] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53905.219229] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.219754] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.220099] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.220449] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.220839] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.221201] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.221568] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.221947] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.222319] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.222692] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.223039] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.223391] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.223751] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.224104] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.224446] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.224822] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.249096] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53905.267930] elgato_gchd 1-2:1.0: START poll=171 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53905.268350] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53905.581021] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53905.615997] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53905.650078] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53905.684003] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53905.717863] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53915.532980] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146648 comm=v4l2-ctl
[53915.536926] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146654 comm=v4l2-ctl
[53915.540828] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146657 comm=v4l2-ctl
[53915.547993] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146672 comm=bash
[53915.562864] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[53915.562870] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[53915.562872] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[53915.562877] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[53916.731432] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53916.746701] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53916.746929] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53916.748008] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53916.748549] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[53916.748979] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53916.752551] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53916.753546] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.754043] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.754377] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.754778] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.755142] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.755467] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.755777] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.756155] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.756495] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.756877] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.757244] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.757560] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.757886] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.758156] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.758417] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.758700] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.781578] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53916.802146] elgato_gchd 1-2:1.0: START poll=178 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53916.802550] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53917.115747] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53917.151662] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53917.185460] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53917.219488] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53917.252416] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: bitrate: CBR measured (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 12s
capture: 20410368 bytes, ~15836 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15836 kbit/s, decode errors 1
[PASS] CBR 15000 kbit/s measured (15836 kbit/s)
--- kernel messages
[53928.065484] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146758 comm=v4l2-ctl
[53928.071109] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146764 comm=v4l2-ctl
[53928.073489] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146766 comm=v4l2-ctl
[53928.078984] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146777 comm=bash
[53928.095526] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[53928.095532] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[53928.095534] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[53928.095538] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[53929.363659] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53929.383521] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53929.383732] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53929.384881] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53929.385576] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[53929.386208] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53929.389540] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53929.390559] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.390880] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.391166] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.391484] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.391789] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.392079] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.392376] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.392669] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.392978] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.393279] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.393563] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.393890] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.394184] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.394564] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.394893] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.395184] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.418465] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.448456] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53929.455754] elgato_gchd 1-2:1.0: START poll=223 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53929.456179] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53929.768970] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53929.805114] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53929.838624] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53929.872981] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53929.905578] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 720p60
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 60 Hz (NTSC) source's output to 720p60. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 21913600 bytes, ~27391 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1  ~27391 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
frames/s and pictures/s (not repeats): 59.8 59.8
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1280 	Active height: 720 	Total width: 1650 	Total height: 750 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (60.00 frames per second) 	Horizontal frontporch: 110 	Horizontal sync: 40 	Horizontal backporch: 220 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 20 	Standards: CTA-861 	CTA-861 VIC: 4 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 720 lines, progressive
--- kernel messages
[53971.432443] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146908 comm=v4l2-ctl
[53971.439998] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146918 comm=bash
[53971.456573] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba94 samples6463=1 avg6463=0xb05c rgb=1
[53971.456578] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[53971.456581] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[53971.456586] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[53972.609982] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53972.624935] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53972.625121] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53972.626831] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53972.627531] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[53972.628016] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53972.630853] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53972.631562] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.631823] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.632096] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.632345] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.632607] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.632887] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.633139] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.633389] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.633652] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.633914] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.634202] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.634482] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.634774] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.635059] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.635331] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.635597] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.658646] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.685413] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53972.697068] elgato_gchd 1-2:1.0: START poll=243 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53972.697448] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53973.019755] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53973.039779] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53973.058031] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53973.078843] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53973.097902] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53981.428728] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=146987 comm=v4l2-ctl

=== hdmi: output sizes (720p60)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9486336 bytes, ~11857 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~11857 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2224128 bytes, ~2751 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~2751 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[53982.081963] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147007 comm=v4l2-ctl
[53982.089102] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147010 comm=v4l2-ctl
[53982.096234] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147021 comm=bash
[53982.115313] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb05c rgb=1
[53982.115321] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[53982.115324] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[53982.115330] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[53983.347243] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53983.364079] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53983.364344] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53983.365821] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53983.366636] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[53983.367072] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53983.369967] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53983.370618] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.370908] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.371181] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.371441] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.371726] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.372010] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.372270] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.372574] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.372856] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.373142] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.373422] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.373693] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.373975] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.374239] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.374512] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.374791] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.397515] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.430351] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53983.436305] elgato_gchd 1-2:1.0: START poll=219 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53983.436787] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53983.774514] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[53983.774670] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53983.822465] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53983.865641] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53983.912383] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53983.956795] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53991.601515] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147067 comm=v4l2-ctl
[53991.605053] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147070 comm=v4l2-ctl
[53991.614782] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147081 comm=bash
[53991.635846] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba94 samples6463=1 avg6463=0xb05c rgb=1
[53991.635853] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[53991.635855] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[53991.635860] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[53992.861764] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53992.881609] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53992.881908] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53992.883128] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53992.883946] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[53992.884486] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53992.888145] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53992.889201] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.889527] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.889948] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.890273] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.890632] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.890960] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.891275] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.891657] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.892002] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.892314] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.892686] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.893032] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.893352] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.893687] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.894442] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.895141] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.922050] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.950401] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53992.953833] elgato_gchd 1-2:1.0: START poll=212 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53992.954258] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53993.382527] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[53993.382714] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53993.555749] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53993.809385] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53994.063665] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53994.313973] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54001.440693] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147126 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 720p60
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16683008 bytes, ~15763 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~15763 kbit/s, decode errors 1
[PASS] stream 1280x720 (30/1|30000/1001) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15763 kbit/s)
frames/s 29.8, pictures/s (not repeats) 29.8
[PASS] level 3.1 1: 30 frames per second (29.8 frames/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 10s
capture: 28524544 bytes, ~27274 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1  ~27274 kbit/s, decode errors 0
[PASS] stream 1280x720 (60/1|60000/1001) progressive
$ c_level
40
[PASS] level 3.1 0: H.264 level 40
[PASS] level 3.1 0: CBR 26250 kbit/s measured (27274 kbit/s)
frames/s 59.8, pictures/s (not repeats) 59.8
[PASS] level 3.1 0: 60 frames per second (59.8 frames/s)
--- kernel messages
[54002.095295] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147145 comm=v4l2-ctl
[54002.101069] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147150 comm=v4l2-ctl
[54002.108111] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147161 comm=v4l2-ctl
[54002.111958] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147168 comm=v4l2-ctl
[54002.115337] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147171 comm=v4l2-ctl
[54002.125062] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147184 comm=bash
[54002.145825] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb05c rgb=1
[54002.145832] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[54002.145835] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[54002.145841] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[54003.257572] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54003.272065] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54003.272302] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54003.273727] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54003.274335] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[54003.274721] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54003.277965] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54003.278572] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.278847] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.279098] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.279344] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.279593] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.279860] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.280096] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.280349] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.280594] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.281446] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.281811] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.282054] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.282307] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.282556] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.283072] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.283347] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.306973] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54003.328015] elgato_gchd 1-2:1.0: START poll=171 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54003.328506] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54003.679843] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54003.712583] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54003.745233] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54003.783127] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54003.816344] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54014.142236] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147257 comm=v4l2-ctl
[54014.146228] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147263 comm=v4l2-ctl
[54014.149463] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147266 comm=v4l2-ctl
[54014.156705] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147280 comm=bash
[54014.172796] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba94 samples6463=1 avg6463=0xb05c rgb=1
[54014.172804] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[54014.172807] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[54014.172814] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[54015.396600] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54015.411607] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54015.411809] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54015.412944] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54015.413508] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[54015.413944] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54015.417524] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54015.418236] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.418514] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.418859] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.419153] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.419429] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.419700] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.419969] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.420224] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.420477] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.420738] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.421023] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.421285] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.421557] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.421850] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.422107] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.422403] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.445705] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.473539] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54015.483596] elgato_gchd 1-2:1.0: START poll=233 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54015.484038] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54015.806607] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54015.826441] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54015.844925] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54015.864985] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54015.884862] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: bitrate: CBR measured (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 12s
capture: 35328000 bytes, ~27439 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1  ~27439 kbit/s, decode errors 1
[PASS] CBR 26250 kbit/s measured (27439 kbit/s)
--- kernel messages
[54027.257059] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147367 comm=v4l2-ctl
[54027.262965] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147373 comm=v4l2-ctl
[54027.265565] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147375 comm=v4l2-ctl
[54027.271718] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147385 comm=bash
[54027.298235] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb05c rgb=1
[54027.298244] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[54027.298247] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[54027.298254] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[54028.512631] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54028.530467] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54028.530779] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54028.532217] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54028.532812] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[54028.533904] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54028.536482] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54028.537295] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.537627] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.537952] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.538275] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.538584] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.538943] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.539213] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.539494] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.539780] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.540060] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.540332] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.540622] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.540904] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.541191] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.541467] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.541737] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.564694] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.591357] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54028.602444] elgato_gchd 1-2:1.0: START poll=240 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54028.602859] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54028.925412] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54028.944703] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54028.964103] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54028.983231] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54029.002512] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 576p
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. The 60 Hz (NTSC) modes are done. Connect the 50 Hz (PAL) source to the Elgato's HDMI input (or switch the same source to 50 Hz) and set its output to 576p. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 12558336 bytes, ~15796 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15796 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
frames/s and pictures/s (not repeats): 49.8 42.4
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 576 	Total width: 864 	Total height: 625 	Frame format: progressive 	Polarities: -vsync -hsync 	Pixelclock: 27000000 Hz (50.00 frames per second) 	Horizontal frontporch: 12 	Horizontal sync: 64 	Horizontal backporch: 68 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 39 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 17 	Flags: CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 576 lines, progressive
--- kernel messages
[54068.770343] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147516 comm=v4l2-ctl
[54068.778625] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147526 comm=bash
[54068.795710] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54068.795716] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54068.795718] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54068.795722] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54070.041520] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54070.058191] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54070.058422] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54070.059369] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54070.059893] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54070.060408] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54070.064137] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54070.065488] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.066077] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.066403] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.066930] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.067194] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.067505] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.068191] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.068673] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.068983] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.069277] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.069585] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.069860] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.070150] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.070432] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.070824] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.071118] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.098050] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54070.125967] elgato_gchd 1-2:1.0: START poll=178 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54070.126761] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54070.455213] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54070.488018] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54070.524595] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54070.558481] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54070.591928] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54078.672249] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147595 comm=v4l2-ctl

=== hdmi: output sizes (576p)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x576
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9613312 bytes, ~11868 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~11868 kbit/s, decode errors 1
[PASS] stream 640x480 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x576
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2875392 bytes, ~3639 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~3639 kbit/s, decode errors 1
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[54079.318630] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147615 comm=v4l2-ctl
[54079.325737] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147618 comm=v4l2-ctl
[54079.333742] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147629 comm=bash
[54079.350594] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54079.350600] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54079.350603] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54079.350608] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54080.482176] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54080.496947] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54080.497179] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54080.498895] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54080.499471] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54080.500062] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54080.502808] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54080.503434] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.503881] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.504131] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.504386] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.504906] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.505180] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.505429] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.505969] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.506206] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.506442] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.506912] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.507152] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.507393] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.507858] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.508106] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.508355] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.531396] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.555479] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.581985] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54080.582236] elgato_gchd 1-2:1.0: START poll=301 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54080.583208] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54080.939361] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[54080.939758] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54080.981314] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54081.030842] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54081.076328] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54081.120474] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54088.950700] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147677 comm=v4l2-ctl
[54088.954559] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147680 comm=v4l2-ctl
[54088.962745] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147691 comm=bash
[54088.981037] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54088.981042] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54088.981045] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54088.981049] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54090.155223] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54090.170469] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54090.170837] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54090.171989] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54090.172746] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54090.173275] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54090.176370] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54090.177094] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.177336] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.177733] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.177996] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.178245] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.178496] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.179065] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.179325] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.179727] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.179996] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.180253] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.180524] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.181161] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.181680] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.182005] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.182258] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.206298] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.232695] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54090.255911] elgato_gchd 1-2:1.0: START poll=290 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54090.256322] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54090.625669] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[54090.625998] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54090.833820] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54091.048064] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54091.106217] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54091.318827] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54099.092484] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147736 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 576p
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16551936 bytes, ~15763 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15763 kbit/s, decode errors 0
[PASS] stream 720x576 (50/1) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15763 kbit/s)
frames/s 49.8, pictures/s (not repeats) 49.8
[PASS] level 3.1 1: 50 frames per second (49.8 frames/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16027648 bytes, ~15868 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15868 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
$ c_level
30
[PASS] level 3.1 0: H.264 level 30
[PASS] level 3.1 0: CBR 15000 kbit/s measured (15868 kbit/s)
frames/s 49.8, pictures/s (not repeats) 43.1
[PASS] level 3.1 0: 50 frames per second (49.8 frames/s)
--- kernel messages
[54099.764530] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147755 comm=v4l2-ctl
[54099.771945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147760 comm=v4l2-ctl
[54099.778981] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147771 comm=v4l2-ctl
[54099.782972] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147778 comm=v4l2-ctl
[54099.786319] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147781 comm=v4l2-ctl
[54099.792339] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147794 comm=bash
[54099.808008] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54099.808017] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54099.808021] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54099.808029] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54101.004162] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54101.021940] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54101.022298] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54101.023692] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54101.024433] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54101.024983] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54101.028039] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54101.029071] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.029501] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.029951] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.030390] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.031131] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.031770] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.032226] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.032675] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.033126] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.033606] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.034044] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.034471] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.034814] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.035107] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.035391] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.035689] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.059812] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54101.087517] elgato_gchd 1-2:1.0: START poll=199 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54101.087938] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54101.416880] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54101.452296] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54101.485798] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54101.519294] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54101.553576] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54111.425478] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147867 comm=v4l2-ctl
[54111.430586] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147873 comm=v4l2-ctl
[54111.436019] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147876 comm=v4l2-ctl
[54111.444509] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147891 comm=bash
[54111.460729] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54111.460737] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54111.460740] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54111.460746] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54112.890246] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54112.912153] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54112.912520] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54112.913854] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54112.914502] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54112.915017] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54112.918557] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54112.919292] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.919674] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.920110] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.920408] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.920723] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.921015] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.921305] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.921871] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.922615] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.922939] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.923338] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.923668] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.923994] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.924321] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.924936] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.925502] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.951448] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.980240] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54112.997658] elgato_gchd 1-2:1.0: START poll=260 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54112.998099] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54113.329668] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54113.362653] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54113.399163] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54113.433073] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54113.466295] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: bitrate: CBR measured (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 12s
capture: 20279296 bytes, ~15843 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15843 kbit/s, decode errors 1
[PASS] CBR 15000 kbit/s measured (15843 kbit/s)
--- kernel messages
[54124.475145] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147977 comm=v4l2-ctl
[54124.481542] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147983 comm=v4l2-ctl
[54124.484702] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147985 comm=v4l2-ctl
[54124.491160] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=147996 comm=bash
[54124.507303] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54124.507308] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54124.507310] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54124.507315] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54125.791990] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54125.810568] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54125.810774] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54125.812138] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54125.812731] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54125.813169] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54125.816521] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54125.817235] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.817528] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.817855] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.818148] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.818431] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.818732] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.819019] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.819303] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.819602] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.819892] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.820171] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.820452] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.820735] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.821017] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.821306] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.821603] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.846391] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.874725] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54125.896004] elgato_gchd 1-2:1.0: START poll=266 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54125.896457] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54126.228701] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54126.260382] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54126.297699] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54126.331484] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54126.364731] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 720p50
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 50 Hz (PAL) source's output to 720p50. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (720p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 21327872 bytes, ~27169 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27169 kbit/s, decode errors 1
[PASS] stream 1280x720 (50/1) progressive
frames/s and pictures/s (not repeats): 49.8 49.8
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1280 	Active height: 720 	Total width: 1980 	Total height: 750 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (50.00 frames per second) 	Horizontal frontporch: 440 	Horizontal sync: 40 	Horizontal backporch: 220 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 20 	Standards: CTA-861 	CTA-861 VIC: 19 	Flags: CE-video, has CTA-861 VIC 
[PASS] DV timings: 720 lines, progressive
--- kernel messages
[54169.013969] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148125 comm=v4l2-ctl
[54169.024610] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148135 comm=bash
[54169.043955] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54169.043961] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54169.043964] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54169.043968] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54170.347392] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54170.363757] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54170.364059] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54170.365292] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54170.365975] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54170.366441] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54170.369661] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54170.370351] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.370671] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.370940] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.371234] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.371539] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.371841] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.372135] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.372421] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.372722] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.373004] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.373295] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.373574] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.373847] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.374123] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.374420] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.374710] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.398662] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.426259] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54170.449141] elgato_gchd 1-2:1.0: START poll=277 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54170.449568] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54170.784561] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54170.803716] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54170.822839] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54170.843152] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54170.862500] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54178.867794] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148203 comm=v4l2-ctl

=== hdmi: output sizes (720p50)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9289728 bytes, ~11909 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~11909 kbit/s, decode errors 0
[PASS] stream 640x480 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2224128 bytes, ~2888 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~2888 kbit/s, decode errors 0
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[54179.526305] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148223 comm=v4l2-ctl
[54179.533560] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148226 comm=v4l2-ctl
[54179.542411] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148237 comm=bash
[54179.558630] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54179.558635] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54179.558638] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54179.558643] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54180.898394] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54180.913544] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54180.913767] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54180.915221] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54180.915875] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54180.916279] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54180.919407] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54180.920099] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.920364] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.920637] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.920896] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.921177] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.921442] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.921737] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.922004] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.922256] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.922517] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.922785] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.923048] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.923302] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.923562] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.923851] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.924134] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.946067] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.972719] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.998430] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54180.998951] elgato_gchd 1-2:1.0: START poll=302 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54180.999359] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54181.354050] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[54181.354236] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54181.401279] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54181.445698] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54181.490804] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54181.535951] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54188.997776] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148283 comm=v4l2-ctl
[54189.001206] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148286 comm=v4l2-ctl
[54189.007775] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148297 comm=bash
[54189.025045] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54189.025051] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54189.025053] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54189.025058] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54190.362795] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54190.381489] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54190.381794] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54190.383160] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54190.384057] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54190.384782] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54190.387539] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54190.389030] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.389341] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.389653] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.389968] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.390265] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.390561] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.390870] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.391165] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.391459] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.391803] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.392116] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.392686] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.392997] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.393299] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.393622] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.393927] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.421841] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.450900] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54190.466924] elgato_gchd 1-2:1.0: START poll=255 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54190.467346] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54190.895763] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[54190.895917] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54191.061802] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54191.291027] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54191.522912] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54191.752845] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54198.951175] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148342 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (720p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 720p50
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16420864 bytes, ~15789 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~15789 kbit/s, decode errors 1
[PASS] stream 1280x720 (25/1) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15789 kbit/s)
frames/s 24.8, pictures/s (not repeats) 24.8
[PASS] level 3.1 1: 25 frames per second (24.8 frames/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 10s
capture: 28393472 bytes, ~27301 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27301 kbit/s, decode errors 0
[PASS] stream 1280x720 (50/1) progressive
$ c_level
40
[PASS] level 3.1 0: H.264 level 40
[PASS] level 3.1 0: CBR 26250 kbit/s measured (27301 kbit/s)
frames/s 50.0, pictures/s (not repeats) 50.0
[PASS] level 3.1 0: 50 frames per second (50.0 frames/s)
--- kernel messages
[54199.582197] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148361 comm=v4l2-ctl
[54199.586397] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148366 comm=v4l2-ctl
[54199.593470] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148377 comm=v4l2-ctl
[54199.598594] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148383 comm=v4l2-ctl
[54199.601985] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148387 comm=v4l2-ctl
[54199.609003] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148400 comm=bash
[54199.629554] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54199.629561] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54199.629563] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54199.629588] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54200.844134] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54200.859278] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54200.859511] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54200.860823] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54200.861506] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54200.861956] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54200.865234] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54200.865941] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.866241] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.866522] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.866837] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.867109] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.867381] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.867665] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.867949] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.868231] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.868516] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.868802] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.869063] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.869353] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.869675] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.869947] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.870236] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.894149] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.922366] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54200.944760] elgato_gchd 1-2:1.0: START poll=280 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54200.945167] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54201.313718] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54201.346172] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54201.378767] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54201.416865] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54201.450304] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54211.651428] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148472 comm=v4l2-ctl
[54211.657133] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148478 comm=v4l2-ctl
[54211.663078] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148482 comm=v4l2-ctl
[54211.670459] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148496 comm=bash
[54211.687386] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54211.687392] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54211.687394] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54211.687399] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54212.911062] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54212.926384] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54212.926611] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54212.927437] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54212.928021] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54212.928480] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54212.932313] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54212.933019] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.933311] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.933599] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.933886] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.934172] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.934477] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.934748] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.935025] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.935311] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.935597] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.935872] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.936145] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.936427] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.936687] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.936972] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.937245] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.960851] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54212.988025] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54213.011849] elgato_gchd 1-2:1.0: START poll=286 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54213.012245] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54213.348040] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54213.367335] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54213.386295] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54213.406973] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54213.426156] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: bitrate: CBR measured (720p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 12s
capture: 34869248 bytes, ~27241 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27241 kbit/s, decode errors 1
[PASS] CBR 26250 kbit/s measured (27241 kbit/s)
--- kernel messages
[54224.608739] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148582 comm=v4l2-ctl
[54224.614982] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148588 comm=v4l2-ctl
[54224.617877] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148590 comm=v4l2-ctl
[54224.622789] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148600 comm=bash
[54224.638310] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54224.638315] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54224.638317] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54224.638322] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54225.952270] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54225.972981] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54225.973349] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54225.974960] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54225.975662] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54225.976077] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54225.979597] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54225.980676] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.980998] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.981333] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.981853] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.982150] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.982474] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.982806] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.983104] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.983403] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.983935] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.984258] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.984590] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.984908] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.985211] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.985635] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54225.985966] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54226.010393] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54226.039498] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54226.058760] elgato_gchd 1-2:1.0: START poll=259 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54226.059208] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54226.394360] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54226.413900] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54226.433128] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54226.453811] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54226.472749] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: color range (RGB source) measured
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=0
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 18382848 bytes, ~27437 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27437 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 98.8 8.0 137.1 29.0 189.0
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 98.8, saturation 8.0, hue 137.1, Y 10-90% 29.0-189.0
$ v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=1
$ v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=1
capturing 7s
capture: 18251776 bytes, ~27446 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27446 kbit/s, decode errors 1
picture hdmi_color_range=1: 96.5 9.3 136.7 16.0 201.0
  picture hdmi_color_range=1: Y 96.5, saturation 9.3, hue 136.7, Y 10-90% 16.0-201.0
[PASS] Expanded: wider luma spread than Standard (spread 160 -> 185)
capturing 8s
during capture: v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=0
capture: 21524480 bytes, ~27419 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27419 kbit/s, decode errors 1
$ kcount encoder restart
0
[PASS] no encoder restart for a range change
$ v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=0
--- kernel messages
[54239.625413] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148653 comm=v4l2-ctl
[54239.632318] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148656 comm=v4l2-ctl
[54239.636425] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148659 comm=v4l2-ctl
[54239.643754] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148670 comm=bash
[54239.656804] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54239.656809] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54239.656811] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54239.656818] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54240.860164] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54240.874880] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54240.875219] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54240.876711] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54240.877331] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54240.877804] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54240.880792] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54240.881415] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.881700] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.881943] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.882200] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.882466] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.882754] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.883000] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.883255] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.883532] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.883794] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.884042] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.884296] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.884550] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.884821] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.885083] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.885342] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.908572] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.936087] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54240.940354] elgato_gchd 1-2:1.0: START poll=214 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54240.940784] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54241.276731] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54241.295756] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54241.315743] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54241.335270] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54241.354633] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54249.680053] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148742 comm=v4l2-ctl
[54249.690609] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148745 comm=v4l2-ctl
[54249.698843] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148756 comm=bash
[54249.717174] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54249.717180] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54249.717182] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54249.717187] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54250.940964] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54250.956014] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54250.956225] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54250.957724] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54250.958719] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54250.959156] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54250.961925] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54250.962657] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.962954] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.963236] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.963525] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.963824] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.964115] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.964391] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.964671] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.964949] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.965233] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.965536] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.965824] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.966083] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.966356] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.966615] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.966876] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54250.989663] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54251.018869] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54251.021467] elgato_gchd 1-2:1.0: START poll=209 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54251.021894] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54251.358634] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54251.376853] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54251.396241] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54251.416251] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54251.435435] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54260.563186] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148841 comm=bash
[54260.583215] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54260.583229] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54260.583235] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54260.583245] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54261.840508] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54261.857295] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54261.857654] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54261.859736] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54261.860546] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54261.860972] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54261.863289] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54261.864057] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.864343] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.864665] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.864972] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.865284] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.865638] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.865941] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.866271] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.866629] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.867000] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.867305] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.867594] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.867899] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.868195] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.868518] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.868810] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.897070] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.929879] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54261.942814] elgato_gchd 1-2:1.0: START poll=239 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54261.943245] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54262.278975] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54262.297965] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54262.317460] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54262.337974] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54262.356908] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54264.573885] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148844 comm=v4l2-ctl
[54270.673232] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148890 comm=v4l2-ctl

=== hdmi: picture settings measured
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 18251776 bytes, ~27446 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27446 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 98.8 8.0 137.1 29.0 189.0
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 98.8, saturation 8.0, hue 137.1, Y 10-90% 29.0-189.0
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=100
capturing 7s
capture: 18448384 bytes, ~27129 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27129 kbit/s, decode errors 1
picture brightness=100: 228.9 8.0 137.1 187.0 254.0
  picture brightness=100: Y 228.9, saturation 8.0, hue 137.1, Y 10-90% 187.0-254.0
[PASS] brightness +100: brighter (Y 98.8 -> 228.9)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=-100
capturing 7s
capture: 18120704 bytes, ~27249 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27249 kbit/s, decode errors 1
picture brightness=-100: 7.3 8.0 137.1 1.0 29.0
  picture brightness=-100: Y 7.3, saturation 8.0, hue 137.1, Y 10-90% 1.0-29.0
[PASS] brightness -100: darker (Y 98.8 -> 7.3)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,saturation=-100
capturing 7s
capture: 18448384 bytes, ~27330 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27330 kbit/s, decode errors 1
picture brightness=0,saturation=-100: 98.8 0.0 0.0 29.0 189.0
  picture brightness=0,saturation=-100: Y 98.8, saturation 0.0, hue 0.0, Y 10-90% 29.0-189.0
[PASS] saturation -100: no color (saturation 8.0 -> 0.0)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=100
capturing 7s
capture: 18120704 bytes, ~27249 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27249 kbit/s, decode errors 1
picture saturation=100: 98.8 16.1 135.6 29.0 189.0
  picture saturation=100: Y 98.8, saturation 16.1, hue 135.6, Y 10-90% 29.0-189.0
[PASS] saturation +100: more color (saturation 8.0 -> 16.1)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0,contrast=100
capturing 7s
capture: 17989632 bytes, ~27257 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27257 kbit/s, decode errors 0
picture saturation=0,contrast=100: 155.2 8.0 137.1 43.0 254.0
  picture saturation=0,contrast=100: Y 155.2, saturation 8.0, hue 137.1, Y 10-90% 43.0-254.0
[PASS] contrast +100: levels further from black (bright picture, the top clipped) (10% 29.0 -> 43.0, 90% 189.0 -> 254.0)
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=-100
capturing 7s
capture: 18120704 bytes, ~27249 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27249 kbit/s, decode errors 0
picture contrast=-100: 16.0 8.0 137.0 16.0 16.0
  picture contrast=-100: Y 16.0, saturation 8.0, hue 137.0, Y 10-90% 16.0-16.0
[PASS] contrast -100: narrower luma spread (spread 160 -> 0)
$ sh -c v4l2-ctl -d /dev/elgato-gchd -l | grep -E '^ *hue ' | grep -v inactive
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=slider
[PASS] hue control active
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=0,hue=90
capturing 7s
capture: 18055168 bytes, ~27150 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27150 kbit/s, decode errors 1
picture contrast=0,hue=90: 98.8 8.1 167.3 29.0 189.0
  picture contrast=0,hue=90: Y 98.8, saturation 8.1, hue 167.3, Y 10-90% 29.0-189.0
[PASS] hue +90: colors shifted (hue 137.1 -> 167.3)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=-90
capturing 7s
capture: 18120704 bytes, ~27249 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27249 kbit/s, decode errors 1
picture hue=-90: 98.8 7.8 106.0 29.0 189.0
  picture hue=-90: Y 98.8, saturation 7.8, hue 106.0, Y 10-90% 29.0-189.0
[PASS] hue -90: colors shifted (hue 137.1 -> 106.0)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=0
capturing 10s
during capture: v4l2-ctl -d /dev/elgato-gchd -c saturation=-100
capture: 28196864 bytes, ~27375 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27375 kbit/s, decode errors 1
$ kcount encoder restart
0
[PASS] no encoder restart for a picture change
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0
--- kernel messages
[54271.317575] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148907 comm=v4l2-ctl
[54271.322202] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148910 comm=v4l2-ctl
[54271.328000] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=148919 comm=bash
[54271.341748] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54271.341753] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54271.341755] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54271.341759] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54272.536806] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54272.552098] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54272.552300] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54272.553475] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54272.554238] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54272.554673] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54272.558019] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54272.559171] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.559772] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.560082] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.560367] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.560709] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.561011] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.561307] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.561616] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.561932] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.562236] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.562534] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.562890] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.563199] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.563519] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.563864] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.564171] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.589461] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.618418] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54272.637491] elgato_gchd 1-2:1.0: START poll=267 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54272.637956] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54272.973310] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54272.992660] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54273.011997] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54273.032129] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54273.051242] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54281.407916] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149004 comm=v4l2-ctl
[54281.415479] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149013 comm=bash
[54281.429780] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54281.429789] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54281.429792] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54281.429798] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54282.603607] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54282.618880] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54282.619110] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54282.621121] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54282.622025] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54282.622511] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54282.624876] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54282.625825] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.626186] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.626887] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.627359] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.627763] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.628057] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.628332] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.628607] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.628885] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.629156] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.629471] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.629784] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.630060] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.630338] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.630630] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.630907] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.654292] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.681440] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54282.684218] elgato_gchd 1-2:1.0: START poll=210 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54282.684659] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54283.019347] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54283.039035] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54283.058251] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54283.077392] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54283.097347] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54291.383231] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149087 comm=v4l2-ctl
[54291.389501] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149096 comm=bash
[54291.409537] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54291.409548] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54291.409551] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54291.409557] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54292.649910] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54292.667983] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54292.668212] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54292.670902] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54292.671733] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54292.672230] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54292.673973] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54292.675101] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.675679] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.675970] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.676263] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.676840] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.677125] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.677438] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.678046] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.678342] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.678986] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.679751] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.680094] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.680434] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.680749] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.681033] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.681345] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.707543] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.738472] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54292.753482] elgato_gchd 1-2:1.0: START poll=250 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54292.754142] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54293.084454] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54293.103000] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54293.124050] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54293.142797] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54293.162253] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54300.819573] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149169 comm=v4l2-ctl
[54300.826547] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149178 comm=bash
[54300.839936] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54300.839940] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54300.839943] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54300.839947] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54301.989764] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54302.004397] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54302.004717] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54302.006646] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54302.007279] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54302.007876] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54302.010255] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54302.010942] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.011197] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.011459] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.011716] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.011974] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.012231] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.012507] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.012769] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.013022] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.013268] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.013571] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.013813] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.014061] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.014343] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.014635] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.014892] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.036769] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.062823] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.089456] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54302.089708] elgato_gchd 1-2:1.0: START poll=301 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54302.090100] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54302.423850] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54302.443349] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54302.462482] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54302.482530] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54302.501921] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54310.507997] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149256 comm=v4l2-ctl
[54310.513173] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149265 comm=bash
[54310.531287] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54310.531295] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54310.531299] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54310.531306] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54311.770832] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54311.786455] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54311.786714] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54311.788102] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54311.788656] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54311.789145] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54311.792494] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54311.793184] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.793513] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.793908] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.794194] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.794527] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.794828] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.795138] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.795428] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.795758] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.796048] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.796323] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.796642] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.796914] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.797231] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.797538] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.797834] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.822638] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.853789] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54311.871819] elgato_gchd 1-2:1.0: START poll=268 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54311.872209] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54312.207773] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54312.227470] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54312.246702] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54312.267240] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54312.286131] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54320.361482] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149339 comm=v4l2-ctl
[54320.368250] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149348 comm=bash
[54320.391884] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54320.391893] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54320.391897] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54320.391905] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54321.681918] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54321.700725] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54321.701045] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54321.701946] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54321.702480] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54321.702997] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54321.706644] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54321.707347] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.707692] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.708065] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.708489] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.708887] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.709279] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.709686] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.709979] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.710243] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.710548] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.710827] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.711104] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.711392] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.711677] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.711949] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.712237] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.741522] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.772752] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54321.786121] elgato_gchd 1-2:1.0: START poll=246 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54321.786561] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54322.121655] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54322.141259] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54322.160325] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54322.180525] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54322.199609] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54330.301802] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149430 comm=v4l2-ctl
[54330.307200] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149439 comm=bash
[54330.323850] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54330.323856] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54330.323858] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54330.323863] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54331.564170] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54331.580940] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54331.581179] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54331.582483] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54331.583241] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54331.583820] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54331.586969] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54331.587838] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.588150] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.588465] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.588743] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.589025] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.589309] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.589618] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.589894] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.590182] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.590464] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.590741] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.591027] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.591310] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.591626] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.591937] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.592211] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.618375] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.645890] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54331.666520] elgato_gchd 1-2:1.0: START poll=272 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54331.666957] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54331.996296] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54332.015555] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54332.035985] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54332.054987] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54332.074429] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54339.374150] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149516 comm=v4l2-ctl
[54339.377722] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149521 comm=v4l2-ctl
[54339.383764] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149530 comm=bash
[54339.400315] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54339.400323] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54339.400326] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54339.400337] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54340.666125] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54340.681571] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54340.681780] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54340.683043] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54340.683757] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54340.684277] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54340.687926] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54340.688650] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.688938] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.689224] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.689553] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.689852] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.690167] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.690468] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.690778] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.691081] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.691421] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.691796] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.692171] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.692593] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.693040] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.693474] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.693841] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.717369] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.744686] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54340.767055] elgato_gchd 1-2:1.0: START poll=280 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54340.767465] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54341.103003] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54341.122819] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54341.141748] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54341.162046] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54341.181290] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54349.350287] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149603 comm=v4l2-ctl
[54349.358659] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149612 comm=bash
[54349.373944] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54349.373949] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54349.373951] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54349.373956] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54350.608306] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54350.625749] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54350.626033] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54350.626963] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54350.627422] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54350.627890] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54350.631661] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54350.632392] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.632897] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.633458] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.633765] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.634067] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.634377] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.634673] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.634966] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.635278] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.635576] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.635888] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.636168] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.636479] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.636787] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.637112] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.637419] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.662449] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.690884] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54350.711174] elgato_gchd 1-2:1.0: START poll=266 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54350.711766] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54351.047071] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54351.066578] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54351.085750] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54351.106072] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54351.125539] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54359.211929] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149684 comm=v4l2-ctl
[54359.543817] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149700 comm=bash
[54359.561167] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54359.561174] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54359.561176] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54359.561181] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54360.839961] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54360.856065] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54360.856268] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54360.857377] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54360.858101] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54360.858674] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54360.861992] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54360.862914] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.863185] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.863490] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.864010] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.864289] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.864597] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.864900] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.865192] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.865613] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.865911] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.866231] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.866773] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.867062] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.867353] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.867882] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.868160] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.892162] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.919940] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54360.941430] elgato_gchd 1-2:1.0: START poll=276 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54360.941836] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54361.277892] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54361.296844] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54361.316247] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54361.336420] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54361.355717] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54363.557073] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149703 comm=v4l2-ctl
[54372.033408] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149749 comm=v4l2-ctl

=== hdmi: bitrate: VBR, limits, per output size, change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 10s
capture: 28196864 bytes, ~27375 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27375 kbit/s, decode errors 1
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=10000000
capturing 10s
capture: 9875456 bytes, ~9634 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~9634 kbit/s, decode errors 0
[PASS] VBR at the lowest: lower than CBR at the highest (VBR 9634, CBR 27375 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
$ v video_bitrate
26250000
[PASS] above the highest: refused or limited
$ v video_bitrate
10000000
[PASS] below the lowest: refused or limited
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=8000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=25250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
$ v video_bitrate
8000000
[PASS] 480x360 kept its bitrate
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v video_bitrate
25250000
[PASS] source size kept its bitrate
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=26250000
capturing 14s
during capture: v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=24250000
capture: 37552128 bytes, ~38123 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 5
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~38123 kbit/s, decode errors 5
$ v video_bitrate
24250000
[PASS] bitrate changed while capturing
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149945 comm=bash
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=275 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149948 comm=v4l2-ctl
elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=261 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: HDMI output now 0
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=222 bytes=14548992 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149986 comm=v4l2-ctl
[PASS] encoder restarted for it
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=26250000
--- kernel messages
[54372.686156] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149768 comm=v4l2-ctl
[54372.695965] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149773 comm=v4l2-ctl
[54372.700509] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149778 comm=v4l2-ctl
[54372.707610] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149788 comm=bash
[54372.725217] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54372.725225] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54372.725227] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54372.725233] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54373.999576] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54374.019692] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54374.020028] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54374.021241] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54374.021928] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54374.022750] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54374.025892] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54374.026815] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.027173] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.027545] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.027916] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.028275] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.028771] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.029628] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.029980] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.030352] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.030774] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.031145] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.031558] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.031923] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.032285] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.032697] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.033530] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.062404] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.099664] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54374.105246] elgato_gchd 1-2:1.0: START poll=215 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54374.105812] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54374.441255] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54374.460580] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54374.479933] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54374.500053] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54374.520016] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54384.839861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149823 comm=v4l2-ctl
[54384.845793] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149832 comm=bash
[54384.864037] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54384.864042] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54384.864045] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54384.864049] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54386.071074] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54386.086710] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54386.086924] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54386.089387] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54386.090493] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54386.090922] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54386.092653] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54386.093504] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.093805] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.094093] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.094398] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.094978] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.095276] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.095593] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.095871] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.096240] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.096677] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.096971] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.097241] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.097714] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.097989] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.098270] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.098557] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.124390] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.151904] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54386.172062] elgato_gchd 1-2:1.0: START poll=275 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54386.172498] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54386.509162] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54386.534163] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54386.566041] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54386.733780] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54386.758670] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54397.498117] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149873 comm=v4l2-ctl
[54397.502507] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149877 comm=v4l2-ctl
[54397.504746] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149879 comm=v4l2-ctl
[54397.506850] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149881 comm=v4l2-ctl
[54397.512168] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149887 comm=v4l2-ctl
[54397.514506] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149889 comm=v4l2-ctl
[54397.519539] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149895 comm=v4l2-ctl
[54397.523271] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149899 comm=v4l2-ctl
[54397.526990] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149904 comm=v4l2-ctl
[54397.530898] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149908 comm=v4l2-ctl
[54397.534671] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149912 comm=v4l2-ctl
[54397.541728] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149917 comm=v4l2-ctl
[54397.544992] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149921 comm=v4l2-ctl
[54397.548916] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149926 comm=v4l2-ctl
[54397.552588] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149930 comm=v4l2-ctl
[54397.867964] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149945 comm=bash
[54397.884362] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54397.884367] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54397.884370] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54397.884374] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54399.091192] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54399.106402] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54399.106668] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54399.107825] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54399.108312] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54399.108831] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54399.112346] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54399.113094] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.113399] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.113706] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.113971] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.114265] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.114578] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.114856] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.115139] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.115423] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.115734] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.116049] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.116332] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.116618] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.116918] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.117200] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.117509] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.141546] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.170642] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54399.191732] elgato_gchd 1-2:1.0: START poll=275 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54399.192158] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54399.527615] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54399.547339] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54399.566094] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54399.586320] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54399.605821] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54402.878680] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149948 comm=v4l2-ctl
[54402.879390] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[54403.584733] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54403.584962] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54403.586818] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54403.587503] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54403.588215] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54403.589103] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.589571] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.590302] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.590951] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54403.591884] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.592295] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.592654] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.593005] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.593376] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.593736] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.594096] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.594479] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.594805] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.595118] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.595448] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.595761] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.596063] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.596367] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.596668] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.596962] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.624319] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.653095] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54403.670119] elgato_gchd 1-2:1.0: START poll=261 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54403.670572] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54403.670580] elgato_gchd 1-2:1.0: HDMI output now 0
[54404.007382] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54404.028523] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54404.049209] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54404.071432] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54404.091876] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54414.339747] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149986 comm=v4l2-ctl
[54414.670301] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=149998 comm=v4l2-ctl

=== hdmi: source mode change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source in 720p50. Change the source's output to 576p while it shows, and wait until the picture is back in 576p (close the window if it freezes; it reopens).
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150057 comm=read_thread
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=281 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=240 bytes=15728640 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=501 bytes=32833536 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=2
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=762 bytes=49938432 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1023 bytes=67043328 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1284 bytes=84148224 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb0c3 rate6665=0xbb75
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1545 bytes=101253120 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
elgato_gchd 1-2:1.0: HDMI source mode changed while capturing; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=306 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[PASS] change to 576p followed
capturing 8s
capture: 12427264 bytes, ~15830 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15830 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 50 Hz (PAL) source's output to 720p50. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.
--- kernel messages
[54415.338835] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150034 comm=v4l2-ctl
[54415.765628] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150057 comm=read_thread
[54415.780681] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54415.780686] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54415.780689] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54415.780694] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54416.938239] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54416.954961] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54416.955311] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54416.956521] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54416.957024] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54416.957619] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54416.960975] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54416.961719] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.961993] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.962279] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.962737] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.963060] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.963317] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.963811] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.964061] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.964339] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.964771] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.965026] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.965278] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.965731] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.966001] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.966281] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.966740] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54416.988847] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54417.018031] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54417.040327] elgato_gchd 1-2:1.0: START poll=281 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54417.040890] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54417.376874] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54417.395867] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54417.415672] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54417.435639] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54417.454745] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54446.523941] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb0c3 rate6665=0xbb75
[54447.293330] elgato_gchd 1-2:1.0: HDMI source mode changed while capturing; detecting again
[54447.297072] elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
[54448.259185] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54448.259191] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54448.259194] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54448.259200] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54449.325197] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54449.340048] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54449.340248] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54449.342172] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54449.342998] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54449.343398] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54449.344143] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.344456] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.344738] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.345009] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.345281] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.345573] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.345823] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54449.346481] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.346738] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.347517] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.347836] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.348114] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.348419] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.348677] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.348922] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.349174] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.349457] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.349753] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.350009] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.350259] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.350580] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.350864] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.351135] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.373834] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.398835] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.423833] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54449.425332] elgato_gchd 1-2:1.0: START poll=306 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54449.425793] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54449.757755] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54449.789759] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54449.826647] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54449.859955] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54449.893326] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54464.086918] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150113 comm=bash
[54464.106525] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54464.106532] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54464.106535] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54464.106540] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54465.366663] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54465.385893] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54465.386137] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54465.389196] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54465.389942] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54465.390615] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54465.391966] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54465.392691] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.392966] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.393248] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.393545] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.393874] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.394130] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.394496] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.394799] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.395077] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.395572] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.395843] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.396126] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.396417] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.396688] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.396967] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.397248] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.421172] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.449335] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54465.471424] elgato_gchd 1-2:1.0: START poll=279 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54465.471835] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54465.803654] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54465.836410] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54465.872728] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54465.907027] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54465.940063] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54474.110576] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150158 comm=v4l2-ctl
[54474.215830] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150179 comm=read_thread
[54474.229710] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[54474.229715] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[54474.229717] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[54474.229723] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[54475.361117] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54475.375547] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54475.375787] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54475.376953] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54475.377638] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[54475.378183] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54475.381407] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54475.382047] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.382295] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.382607] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.382870] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.383117] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.383440] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.383703] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.383960] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.384207] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.384489] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.384742] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.384988] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.385255] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.385516] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.385787] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.386033] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.407373] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.432209] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.457347] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54475.460866] elgato_gchd 1-2:1.0: START poll=314 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54475.461275] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54475.793383] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54475.826507] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54475.862730] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54475.895782] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54475.930066] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54492.925238] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb05c rate6665=0xbb75
[54493.693193] elgato_gchd 1-2:1.0: HDMI source mode changed while capturing; detecting again
[54493.718117] elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
[54494.426490] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54494.426496] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54494.426498] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54494.426503] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54495.511911] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54495.527686] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54495.527875] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54495.529274] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54495.529881] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54495.530418] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54495.531559] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.531884] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.532208] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.532549] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.532861] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.533165] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.533451] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54495.534124] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.534413] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.534656] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.534898] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.535152] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.535396] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.535646] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.535892] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.536146] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.536460] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.536719] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.536973] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.537231] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.537518] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.537775] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.538022] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.561896] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.587787] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54495.613132] elgato_gchd 1-2:1.0: START poll=298 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54495.613516] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54495.948861] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54495.968189] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54495.987521] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54496.007730] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54496.027030] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=H264
capturing 6s
capture: 14475264 bytes, ~19300 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=100/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=100/1  ~19300 kbit/s, decode errors 1
$ ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 /home/ff5/gchd-test-logs/suite-hdmi-deep-20261130-031907/hdmi-H_264_format_-9066.ts
h264
[PASS] H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[54501.089862] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150228 comm=v4l2-ctl
[54501.097818] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150237 comm=bash
[54501.116215] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54501.116225] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54501.116228] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54501.116233] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54502.247844] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54502.262904] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54502.263139] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54502.264436] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54502.265309] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54502.265656] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54502.268765] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54502.269407] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.269690] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.269942] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.270186] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.270473] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.270734] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.270963] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.271194] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.271469] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.271716] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.271959] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.272229] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.272576] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.272857] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.273161] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.274093] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.297621] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.327536] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54502.348319] elgato_gchd 1-2:1.0: START poll=273 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54502.348701] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54502.684578] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54502.703607] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54502.722937] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54502.743564] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54502.762485] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54508.572796] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150271 comm=v4l2-ctl

=== hdmi: close and reopen
capturing 4s
capture: 8175616 bytes, ~27252 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27252 kbit/s, decode errors 0
[PASS] first capture
capturing 4s
capture: 8306688 bytes, ~27235 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27235 kbit/s, decode errors 1
[PASS] second capture right after
capturing 4s
capture: 7782400 bytes, ~27306 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27306 kbit/s, decode errors 1
[PASS] third capture
--- kernel messages
[54509.213589] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150296 comm=bash
[54509.229574] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54509.229578] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54509.229580] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54509.229585] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54510.379762] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54510.394165] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54510.394399] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54510.395597] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54510.396065] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54510.396511] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54510.400137] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54510.400850] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.401147] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.401434] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.401726] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.402000] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.402371] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.402737] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.403289] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.403573] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.403855] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.404125] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.404422] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.404707] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.404975] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.405258] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.405542] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.429022] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.456709] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54510.479532] elgato_gchd 1-2:1.0: START poll=287 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54510.479912] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54510.816151] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54510.835055] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54510.854134] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54510.874588] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54510.893419] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54514.482846] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150337 comm=bash
[54514.496179] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54514.496184] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54514.496186] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54514.496191] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54515.629468] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54515.644025] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54515.644252] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54515.645748] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54515.646316] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54515.646799] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54515.649925] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54515.650611] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.650862] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.651106] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.651553] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.651801] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.652052] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.652554] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.652821] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.653063] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.653538] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.653799] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.654053] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.654303] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.654829] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.655083] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.655365] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.676808] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.701706] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.726056] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54515.729334] elgato_gchd 1-2:1.0: START poll=313 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54515.729709] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54516.065791] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54516.084997] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54516.104037] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54516.124441] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54516.143436] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54520.903010] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150378 comm=bash
[54520.921566] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54520.921576] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54520.921580] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54520.921589] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54522.205364] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54522.220547] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54522.220750] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54522.222152] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54522.222917] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54522.223345] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54522.226516] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54522.227244] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.227886] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.228201] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.228529] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.228834] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.229174] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.229486] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.229812] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.230180] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.230567] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.230913] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.231234] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.231557] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.231896] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.232200] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.232521] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.257443] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.287679] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54522.306056] elgato_gchd 1-2:1.0: START poll=256 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54522.306572] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54522.642145] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54522.661601] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54522.680469] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54522.700666] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54522.721486] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: signal lost and back while capturing
PROMPT: A window 'Elgato HDMI' shows the source. Pull the HDMI cable from the Elgato's HDMI input now and leave it out.
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150446 comm=read_thread
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=240 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=240 bytes=15728640 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=501 bytes=32833536 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=762 bytes=49938432 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1023 bytes=67043328 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1284 bytes=84148224 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1545 bytes=101253120 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb099 rate6665=0xb58b
elgato_gchd 1-2:1.0: input 0: signal lost; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=1
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[PASS] signal lost logged
$ v4l2-ctl -d /dev/elgato-gchd --list-inputs
ioctl: VIDIOC_ENUMINPUT
	Input       : 0
	Name        : HDMI
	Type        : 0x00000002 (Camera)
	Audioset    : 0x00000000
	Tuner       : 0x00000000
	Standard    : 0x0000000000000000 ()
	Status      : 0x00000002 (no signal)
	Capabilities: 0x00000002 (DV timings)

	Input       : 1
	Name        : Component
	Type        : 0x00000002 (Camera)
	Audioset    : 0x00000000
	Tuner       : 0x00000000
	Standard    : 0x0000000000000000 ()
	Status      : 0x00000000 (ok)
	Capabilities: 0x00000002 (DV timings)

	Input       : 2
	Name        : Composite
	Type        : 0x00000002 (Camera)
	Audioset    : 0x00000000
	Tuner       : 0x00000000
	Standard    : 0x00000000000010FF (PAL-B/B1/G/H/I/D/D1/K NTSC-M)
	Status      : 0x00000000 (ok)
	Capabilities: 0x00000004 (SDTV standards)

	Input       : 3
	Name        : S-Video
	Type        : 0x00000002 (Camera)
	Audioset    : 0x00000000
	Tuner       : 0x00000000
	Standard    : 0x00000000000010FF (PAL-B/B1/G/H/I/D/D1/K NTSC-M)
	Status      : 0x00000000 (ok)
	Capabilities: 0x00000004 (SDTV standards)
[PASS] input reports no signal
PROMPT: Put the cable back and wait until the picture is back (close the window if it stays frozen; it reopens).
$ kmsg_line
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150446 comm=read_thread elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1 elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=240 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=240 bytes=15728640 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=501 bytes=32833536 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=762 bytes=49938432 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1023 bytes=67043328 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1284 bytes=84148224 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1545 bytes=101253120 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5 elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb099 rate6665=0xb58b elgato_gchd 1-2:1.0: input 0: signal lost; detecting again elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=1 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150482 comm=v4l2-ctl elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1 elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=261 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb05c rate6665=0xbb75 elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=240 bytes=15728640 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
[PASS] The picture came back by itself after the cable was put back?
--- kernel messages
[54527.241003] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150446 comm=read_thread
[54527.254877] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54527.254882] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54527.254884] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54527.254889] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54528.489727] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54528.505485] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54528.505692] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54528.506849] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54528.507490] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54528.508029] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54528.511494] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54528.512144] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.512444] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.512713] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.512970] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.513252] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.513523] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.513803] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.514085] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.514365] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.514634] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.514905] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.515171] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.515508] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.515788] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.516045] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.516508] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.545383] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.579227] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54528.590780] elgato_gchd 1-2:1.0: START poll=240 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54528.591212] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54528.927039] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54528.946296] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54528.965431] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54528.984979] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54529.004423] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54560.000803] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb099 rate6665=0xb58b
[54560.770932] elgato_gchd 1-2:1.0: input 0: signal lost; detecting again
[54560.784602] elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
[54561.715600] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=1
[54561.715608] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54561.988101] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54561.988108] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54562.257735] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54562.257741] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54562.535039] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54562.535057] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54562.807172] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54562.807179] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54563.092796] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54563.092807] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54563.369224] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54563.369232] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54563.648295] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54563.648307] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54563.936015] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54563.936023] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54564.235318] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54564.235330] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54564.522163] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54564.816679] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54565.128264] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54565.427226] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54565.719225] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54566.006729] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54566.221201] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150482 comm=v4l2-ctl
[54566.278653] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54566.578112] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54566.867879] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54566.867899] gchd_detection_worker: 8 callbacks suppressed
[54566.867903] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54567.153649] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54567.153660] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54567.437393] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54567.437406] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54567.738912] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54567.738926] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54568.033945] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54568.033959] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54568.331807] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54568.331813] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54568.620454] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54568.620470] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54568.911528] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54568.911538] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54569.187271] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54569.187278] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54569.490216] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54569.490229] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54569.791382] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54570.086013] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54570.371119] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54570.677069] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54570.964686] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54571.262965] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54571.556041] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54571.858192] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54572.152081] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54572.152094] gchd_detection_worker: 8 callbacks suppressed
[54572.152097] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54572.426390] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54572.426400] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54572.716241] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54572.716254] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54573.000761] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54573.000771] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54573.282365] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54573.282376] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54573.556303] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xb58b samples6463=1 avg6463=0xb099 rgb=0
[54573.556313] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54573.830991] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54573.831001] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54573.831006] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54573.831019] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54574.964524] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54574.984709] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54574.984965] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54574.986201] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54574.986868] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54574.987621] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54574.988756] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.989121] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.989500] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.989879] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.990235] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.990638] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54574.991586] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.991999] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.992579] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.993081] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.993454] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.993775] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.994069] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.994386] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.994666] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.994953] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.995273] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.995567] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.995878] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.996328] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.996760] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54574.997172] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54575.021498] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54575.051900] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54575.070087] elgato_gchd 1-2:1.0: START poll=261 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54575.070537] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54575.359757] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb05c rate6665=0xbb75
[54575.406010] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54575.424900] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54575.444518] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54575.464622] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54575.483392] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: USB unplugged while capturing
PROMPT: A window 'Elgato HDMI' shows the source. Unplug the Elgato's USB cable from the computer, wait 5 s, plug it in again.
[PASS] device back after the replug
$ cur_input
0
[PASS] input kept after the replug
capturing 6s
capture: 10924032 bytes, ~27310 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27310 kbit/s, decode errors 1
[PASS] capture after the replug
--- kernel messages
[54594.650057] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150540 comm=read_thread
[54594.663841] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54594.663846] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54594.663847] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54594.663852] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54595.840521] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54595.855164] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54595.855488] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54595.857087] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54595.857688] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54595.858087] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54595.861034] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54595.861711] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.861960] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.862209] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.862511] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.862750] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.862990] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.863255] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.863501] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.863783] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.864060] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.864339] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.864582] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.864832] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.865087] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.865375] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.865633] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.887180] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.913297] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.938979] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[54595.940565] elgato_gchd 1-2:1.0: START poll=305 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[54595.940968] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54596.275982] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54596.295190] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54596.314388] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54596.335537] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54596.354414] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[54603.056399] usb 1-2: USB disconnect, device number 49
[54609.204195] usb 1-2: new high-speed USB device number 50 using xhci_hcd
[54609.614213] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[54609.614240] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[54609.614248] usb 1-2: Product: GameCapture HD
[54609.614253] usb 1-2: Manufacturer: Elgato
[54609.614259] usb 1-2: SerialNumber: 04107F1267
[54609.621489] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[54609.624123] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[54609.638178] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150650 comm=v4l_id
[54609.639429] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[54609.639594] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[54609.640046] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54609.640058] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54609.640418] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54609.640447] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54609.640458] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54609.640467] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54609.640816] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54609.640839] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54610.229644] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150665 comm=read_thread
[54610.229744] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[54610.545496] elgato_gchd 1-2:1.0: transcoder defaults loaded
[54610.617073] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[54610.635309] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54610.635318] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54610.913583] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54610.913592] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54611.231795] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54611.231801] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54611.539348] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54611.539373] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54611.847320] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54611.847334] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54612.191007] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54612.191019] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54612.514528] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54612.514540] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54612.821466] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54612.821474] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54613.123653] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54613.123664] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54613.444204] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54613.444217] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54613.728674] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54614.054678] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54614.329826] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54614.651654] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54614.944903] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54615.279253] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54615.628502] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54615.927840] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54615.927857] gchd_detection_worker: 7 callbacks suppressed
[54615.927861] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54616.242937] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54616.242957] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54616.555311] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54616.555328] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54616.868405] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54616.868423] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54617.173607] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54617.173619] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54617.631661] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54617.631674] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54617.940210] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54617.940224] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54618.240939] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54618.240966] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54618.577611] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54618.577634] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54618.920337] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54618.920354] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54619.293469] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54619.659411] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54619.950447] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54620.279385] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54620.673990] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54620.982700] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54620.982716] gchd_detection_worker: 5 callbacks suppressed
[54620.982719] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54621.318317] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54621.318336] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54621.635383] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54621.635398] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54621.930430] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54621.930442] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54622.231099] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54622.231121] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54622.547006] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54622.547037] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54622.849747] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54622.849761] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54623.159796] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54623.159813] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54623.434637] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54623.434643] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54623.734798] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54623.734816] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54624.026292] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54624.332937] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54624.638363] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54624.960198] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54625.263607] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54625.587853] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54625.877205] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54626.155227] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54626.155246] gchd_detection_worker: 7 callbacks suppressed
[54626.155248] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54626.436154] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54626.436164] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54626.729660] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54626.729675] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54627.028679] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54627.028686] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54627.316427] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54627.316433] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54627.604192] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54627.604209] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54627.901374] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54627.901384] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54628.177703] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54628.177714] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54628.466531] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54628.466540] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54628.761968] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54628.761976] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54629.090752] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54629.372833] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54629.668723] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54629.986449] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54630.317837] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54630.602955] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54630.911268] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54631.207997] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54631.208003] gchd_detection_worker: 7 callbacks suppressed
[54631.208005] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54631.505299] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54631.505310] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54631.799923] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54631.799929] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54632.097614] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54632.097624] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54632.410979] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54632.410996] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54632.873484] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54632.873504] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54633.166722] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54633.166735] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54633.482707] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54633.482727] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54633.782025] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54633.782035] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54634.135594] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54634.135608] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54634.451069] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54634.742896] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54635.065442] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54635.382311] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54635.677423] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54635.967092] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54636.251191] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54636.251202] gchd_detection_worker: 6 callbacks suppressed
[54636.251204] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54636.548473] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54636.548485] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54636.852434] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54636.852445] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54637.140843] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54637.140857] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54637.450126] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54637.450140] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54637.753379] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54637.753388] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54638.038199] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54638.038210] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54638.334154] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54638.334167] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54638.652407] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54638.652417] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54638.949659] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54638.949676] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54639.264021] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54639.565108] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54639.893681] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54640.195993] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54640.492164] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54640.809946] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54641.104356] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54641.396477] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54641.396497] gchd_detection_worker: 7 callbacks suppressed
[54641.396502] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54641.729334] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54641.729357] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54642.040660] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54642.040670] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54642.333499] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54642.333511] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54642.647142] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54642.647165] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54642.958138] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54642.958149] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54643.276950] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54643.276958] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54643.567822] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54643.567833] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54643.897057] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54643.897064] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54644.212650] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54644.212659] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[54644.477990] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54644.768732] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xad4d samples6463=1 avg6463=0xb2b2 rgb=0
[54644.944831] usb 1-2: USB disconnect, device number 50
[54651.757304] usb 1-2: new high-speed USB device number 51 using xhci_hcd
[54652.160948] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[54652.160987] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[54652.160994] usb 1-2: Product: GameCapture HD
[54652.160999] usb 1-2: Manufacturer: Elgato
[54652.161003] usb 1-2: SerialNumber: 04107F1267
[54652.170196] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[54652.173136] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video1
[54652.185756] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150669 comm=v4l_id
[54652.187045] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[54652.187425] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[54652.187875] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54652.187891] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54652.188936] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54652.188969] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54652.188980] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54652.188989] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54652.189124] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54652.189145] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54676.769725] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150683 comm=v4l2-ctl
[54676.779148] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150693 comm=bash
[54676.779746] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[54677.006159] elgato_gchd 1-2:1.0: transcoder defaults loaded
[54677.063660] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[54677.078721] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[54677.078726] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[54677.078728] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[54677.078733] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[54677.871174] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[54679.142019] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[54679.158311] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[54679.158543] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[54679.161368] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[54679.161940] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[54679.162439] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[54679.164417] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0000 ack=1
[54679.165118] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.165428] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.165700] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.165978] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.166277] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.166577] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.166847] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.167137] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.167469] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.167797] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.168116] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.168452] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.168732] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.169021] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.169341] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.169713] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.198216] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.232509] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[54679.243519] elgato_gchd 1-2:1.0: START poll=238 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0010 ack=0
[54679.243808] elgato_gchd 1-2:1.0: START poll=239 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0010 ack=1
[54679.244258] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[54679.565799] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb05c rate6665=0xbb75
[54679.580277] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[54679.598998] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[54679.618377] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[54679.638527] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[54679.657717] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: settings kept after a replug and a driver reload
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1,brightness=20,saturation=-30,analog_audio_gain_db=-3
PROMPT: Unplug the Elgato's USB cable, wait 3 s, plug it in again.
$ c_state
input=0 level31=1 20 -30 -3
[PASS] kept after a replug
$ c_state
input=0 level31=1 20 -30 -3
[PASS] kept after the driver was loaded again
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
--- kernel messages
[54684.908092] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150742 comm=v4l2-ctl
[54687.418459] usb 1-2: USB disconnect, device number 51
[54692.095402] usb 1-2: new high-speed USB device number 52 using xhci_hcd
[54692.474311] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[54692.474408] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[54692.474415] usb 1-2: Product: GameCapture HD
[54692.474420] usb 1-2: Manufacturer: Elgato
[54692.474423] usb 1-2: SerialNumber: 04107F1267
[54692.485522] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[54692.486902] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[54692.500382] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150754 comm=v4l_id
[54692.501688] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[54692.501903] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[54692.502471] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54692.502486] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54692.502788] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54692.502826] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54692.502841] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54692.502854] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54692.503689] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54692.503718] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[54697.366076] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150761 comm=v4l2-ctl
[54697.369396] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150764 comm=v4l2-ctl
[54697.371933] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150767 comm=v4l2-ctl
[54697.374476] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150770 comm=v4l2-ctl
[54697.377695] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150773 comm=v4l2-ctl
[54697.389025] usbcore: deregistering interface driver elgato_gchd
[54697.444808] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[54697.444842] usbcore: registered new interface driver elgato_gchd
[54699.498087] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150817 comm=v4l2-ctl
[54699.502864] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150825 comm=v4l2-ctl
[54699.506491] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150827 comm=v4l2-ctl

=== hdmi: v4l2-compliance
$ grep -E ^Total /home/ff5/gchd-test-logs/suite-hdmi-deep-20261130-031907/compliance-hdmi.txt
Total for elgato-gchd device /dev/elgato-gchd: 115, Succeeded: 115, Failed: 0, Warnings: 4
[PASS] v4l2-compliance: 0 failures
--- kernel messages
[54700.165433] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165600] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165623] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165628] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165633] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165637] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165641] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165646] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165651] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165656] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165660] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165668] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165674] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165680] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165684] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165688] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165692] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165696] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165701] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165705] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165709] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165713] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165717] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165721] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165725] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165729] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165732] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165736] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165740] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165744] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165748] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165751] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165755] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165760] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165765] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165769] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165772] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165777] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165781] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165785] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165789] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165793] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165796] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165800] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165804] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165808] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165812] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165815] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165820] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165823] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165827] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165831] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165835] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165840] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165845] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165850] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165862] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165866] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165869] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165874] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165879] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165883] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165887] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165890] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165894] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165898] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165902] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165906] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165911] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165915] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165918] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165922] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165926] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165930] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165934] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165938] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165949] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165953] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165958] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165962] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165966] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165970] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165974] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165979] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165983] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165987] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165992] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.165997] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166001] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166004] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166008] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166012] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166016] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166020] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166024] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166028] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166033] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166037] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166041] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166045] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166049] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.166259] elgato_gchd 1-2:1.0: input switch requested: old=0 new=0 hw_initialized=0 streaming=0
[54700.166264] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[54700.166318] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[54700.166326] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[54700.166344] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[54700.166348] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[54700.166363] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[54700.166367] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[54700.166381] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[54700.166385] elgato_gchd 1-2:1.0: input switch requested: old=0 new=0 hw_initialized=0 streaming=0
[54700.166390] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[54700.166404] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[54700.166408] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[54700.166423] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[54700.166427] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[54700.166441] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[54700.166454] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[54700.166468] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[54700.166476] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[54700.166490] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[54700.166495] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[54700.166509] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[54700.166519] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[54700.166534] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[54700.166544] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[54700.166557] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[54700.166597] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[54700.166610] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[54700.166649] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[54700.166662] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[54700.166667] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[54700.166680] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[54700.166685] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[54700.166699] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[54700.166703] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[54700.166717] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[54700.166720] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[54700.166733] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[54700.166737] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[54700.166750] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[54700.166754] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[54700.166769] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[54700.166783] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[54700.166797] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[54700.166801] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[54700.166814] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[54700.166819] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[54700.166833] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[54700.166838] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[54700.166851] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[54700.169913] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.169979] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.169986] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.170048] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.170054] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[54700.170067] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[54700.171977] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.172021] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.172027] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.172065] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.172070] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[54700.172079] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[54700.173789] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.173838] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.173844] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.173888] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.173893] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[54700.173903] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[54700.176084] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.176134] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.176140] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.176191] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.176198] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.176201] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[54700.176211] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[54700.176248] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.176252] elgato_gchd 1-2:1.0: input switch requested: old=0 new=0 hw_initialized=0 streaming=0
[54700.176254] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance
[54700.176257] elgato_gchd 1-2:1.0: input switch requested: old=0 new=0 hw_initialized=0 streaming=0
[54700.176267] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=150845 comm=v4l2-compliance

=== gchd-test summary
test: hdmi (deep)
device: USB 0fd9:005d; driver: 0.6.2
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.5.2 (2026-11-30)
built: af7295d HDMI: "H.264 Level 3.1" at 720p halves the frame rate, reporte
PASS | hdmi | capture at the source size, DV timings (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | hdmi | capture at the source size, DV timings (480p) | DV timings: 480 lines, progressive
PASS | hdmi | output sizes (480p) | 640x480 offered
PASS | hdmi | output sizes (480p) | stream 640x480 (30/1|30000/1001) progressive
PASS | hdmi | output sizes (480p) | 480x360 offered
PASS | hdmi | output sizes (480p) | stream 480x360 (30/1|30000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (480p) | active for 480p
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | hdmi | H.264 Level 3.1 (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 1: H.264 level 31
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 1: CBR 15000 kbit/s measured (15810 kbit/s)
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 1: 60 frames per second (59.8 frames/s)
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | hdmi | H.264 Level 3.1 (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 0: H.264 level 30
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 0: CBR 15000 kbit/s measured (15809 kbit/s)
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 0: 60 frames per second (59.8 frames/s)
PASS | hdmi | bitrate: CBR measured (480p) | CBR 15000 kbit/s measured (15836 kbit/s)
PASS | hdmi | capture at the source size, DV timings (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | hdmi | capture at the source size, DV timings (720p60) | DV timings: 720 lines, progressive
PASS | hdmi | output sizes (720p60) | 640x480 offered
PASS | hdmi | output sizes (720p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | hdmi | output sizes (720p60) | 480x360 offered
PASS | hdmi | output sizes (720p60) | stream 480x360 (30/1|30000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (720p60) | active for 720p60
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p60) | stream 1280x720 (30/1|30000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 1: H.264 level 31
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 1: CBR 15000 kbit/s measured (15763 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 1: 30 frames per second (29.8 frames/s)
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 0: H.264 level 40
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 0: CBR 26250 kbit/s measured (27274 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 0: 60 frames per second (59.8 frames/s)
PASS | hdmi | bitrate: CBR measured (720p60) | CBR 26250 kbit/s measured (27439 kbit/s)
PASS | hdmi | capture at the source size, DV timings (576p) | stream 720x576 (50/1) progressive
PASS | hdmi | capture at the source size, DV timings (576p) | DV timings: 576 lines, progressive
PASS | hdmi | output sizes (576p) | 640x480 offered
PASS | hdmi | output sizes (576p) | stream 640x480 (25/1) progressive
PASS | hdmi | output sizes (576p) | 480x360 offered
PASS | hdmi | output sizes (576p) | stream 480x360 (25/1) progressive
PASS | hdmi | H.264 Level 3.1 (576p) | active for 576p
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | hdmi | H.264 Level 3.1 (576p) | stream 720x576 (50/1) progressive
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 1: H.264 level 31
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 1: CBR 15000 kbit/s measured (15763 kbit/s)
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 1: 50 frames per second (49.8 frames/s)
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | hdmi | H.264 Level 3.1 (576p) | stream 720x576 (50/1) progressive
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 0: H.264 level 30
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 0: CBR 15000 kbit/s measured (15868 kbit/s)
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 0: 50 frames per second (49.8 frames/s)
PASS | hdmi | bitrate: CBR measured (576p) | CBR 15000 kbit/s measured (15843 kbit/s)
PASS | hdmi | capture at the source size, DV timings (720p50) | stream 1280x720 (50/1) progressive
PASS | hdmi | capture at the source size, DV timings (720p50) | DV timings: 720 lines, progressive
PASS | hdmi | output sizes (720p50) | 640x480 offered
PASS | hdmi | output sizes (720p50) | stream 640x480 (25/1) progressive
PASS | hdmi | output sizes (720p50) | 480x360 offered
PASS | hdmi | output sizes (720p50) | stream 480x360 (25/1) progressive
PASS | hdmi | H.264 Level 3.1 (720p50) | active for 720p50
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p50) | stream 1280x720 (25/1) progressive
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 1: H.264 level 31
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 1: CBR 15000 kbit/s measured (15789 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 1: 25 frames per second (24.8 frames/s)
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p50) | stream 1280x720 (50/1) progressive
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 0: H.264 level 40
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 0: CBR 26250 kbit/s measured (27301 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 0: 50 frames per second (50.0 frames/s)
PASS | hdmi | bitrate: CBR measured (720p50) | CBR 26250 kbit/s measured (27241 kbit/s)
PASS | hdmi | color range (RGB source) measured | Expanded: wider luma spread than Standard (spread 160 -> 185)
PASS | hdmi | color range (RGB source) measured | no encoder restart for a range change
PASS | hdmi | picture settings measured | brightness +100: brighter (Y 98.8 -> 228.9)
PASS | hdmi | picture settings measured | brightness -100: darker (Y 98.8 -> 7.3)
PASS | hdmi | picture settings measured | saturation -100: no color (saturation 8.0 -> 0.0)
PASS | hdmi | picture settings measured | saturation +100: more color (saturation 8.0 -> 16.1)
PASS | hdmi | picture settings measured | contrast +100: levels further from black (bright picture, the top clipped) (10% 29.0 -> 43.0, 90% 189.0 -> 254.0)
PASS | hdmi | picture settings measured | contrast -100: narrower luma spread (spread 160 -> 0)
PASS | hdmi | picture settings measured | hue control active
PASS | hdmi | picture settings measured | hue +90: colors shifted (hue 137.1 -> 167.3)
PASS | hdmi | picture settings measured | hue -90: colors shifted (hue 137.1 -> 106.0)
PASS | hdmi | picture settings measured | no encoder restart for a picture change
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | VBR at the lowest: lower than CBR at the highest (VBR 9634, CBR 27375 kbit/s)
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | above the highest: refused or limited
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | below the lowest: refused or limited
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | 480x360 kept its bitrate
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | source size kept its bitrate
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | bitrate changed while capturing
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | encoder restarted for it
PASS | hdmi | source mode change while capturing | change to 576p followed
PASS | hdmi | source mode change while capturing | stream 720x576 (50/1) progressive
PASS | hdmi | H.264 format | H.264 format
PASS | hdmi | close and reopen | first capture
PASS | hdmi | close and reopen | second capture right after
PASS | hdmi | close and reopen | third capture
PASS | hdmi | signal lost and back while capturing | signal lost logged
PASS | hdmi | signal lost and back while capturing | input reports no signal
PASS | hdmi | signal lost and back while capturing | source found again after the loss
PASS | hdmi | signal lost and back while capturing | The picture came back by itself after the cable was put back?
PASS | hdmi | USB unplugged while capturing | device back after the replug
PASS | hdmi | USB unplugged while capturing | input kept after the replug
PASS | hdmi | USB unplugged while capturing | capture after the replug
PASS | hdmi | settings kept after a replug and a driver reload | kept after a replug
PASS | hdmi | settings kept after a replug and a driver reload | kept after the driver was loaded again
PASS | hdmi | v4l2-compliance | v4l2-compliance: 0 failures
PASS: 107  FAIL: 0  WARN: 0  SKIP: 0
