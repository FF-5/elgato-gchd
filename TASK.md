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

## Hardware test (maintainer)

HDMI deep (driver 0.6.1 on `dev`, suite 0.5.1; the laptop, RGB; it asks
for a 60 Hz and a 50 Hz source and their modes):

```sh
cd ~ && git -C elgato-gchd fetch origin
rm -rf gchd-tests && mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch dev hdmi deep
```

Paste the summary (and anything awkward).

## Maintainer comments

Some issues, I think mostly test assumptions. It seems in HDMI the "level 3.1" option does halve the fps.

== development (--repo): installing the driver of /home/ff5/elgato-gchd (dev) before the test
commit: 75c995e Merge fix/bitrate-cur: the bitrate control's value after a set
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.6.1[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.6.1/build/elgato_gchd.ko
Cleaning build area...

elgato_gchd.ko.zst:
Running module version sanity check.
 - Original module
   - No original module exists within this kernel
 - Installation
   - Installing to /lib/modules/6.8.0-146-generic/updates/dkms/
depmod...
[32mInstalled with DKMS (rebuilt automatically after kernel updates).[0m
[32mudev rules installed (settings are remembered; device name /dev/elgato-gchd).[0m
[32mProfile command installed: gchd-profile (named sets of all settings).[0m
[32mDriver loaded. Plug in the Game Capture HD; it appears as a /dev/video device.[0m
Watch: v4l2-ctl -d /dev/elgato-gchd -v pixelformat=MPEG && ffplay -f mpegts /dev/elgato-gchd

   installed (0.6.1); its output is in the log
gchd-test hdmi deep 20261130-025037; suite 0.5.1 (2026-11-30); device /dev/elgato-gchd USB 0fd9:005d; driver 0.6.1; kernel 6.8.0-146-generic

##### HDMI (deep test)
ASKED: Is the HDMI source a computer (it sends RGB, e.g. a laptop's HDMI output)? -> yes
$ v4l2-ctl -d /dev/elgato-gchd -i 0
Video input set to 0 (HDMI: Camera, no signal)
ASKED: Do you have a 60 Hz (NTSC) source for HDMI (a console or player of that TV system, or a computer)? -> yes
ASKED: Can the 60 Hz (NTSC) source output 480p? -> yes
ASKED: Can the 60 Hz (NTSC) source output 720p60? -> yes
ASKED: Can the 60 Hz (NTSC) source output 1080i? -> no
ASKED: Can the 60 Hz (NTSC) source output 1080p60? -> yes
ASKED: Can the 60 Hz (NTSC) source output 1080p30? -> yes
ASKED: Do you have a 50 Hz (PAL) source for HDMI (a console or player of that TV system, or a computer)? -> yes
ASKED: Can the 50 Hz (PAL) source output 576p? -> yes
ASKED: Can the 50 Hz (PAL) source output 720p50? -> yes
ASKED: Can the 50 Hz (PAL) source output 1080i50? -> no
ASKED: Can the 50 Hz (PAL) source output 1080p50? -> yes
ASKED: Can the 50 Hz (PAL) source output 1080p25? -> yes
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
capture: 12623872 bytes, ~15846 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15846 kbit/s, decode errors 0
[PASS] stream 720x480 (60/1|60000/1001) progressive
frames/s and pictures/s (not repeats): 59.9 59.9
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 480 	Total width: 858 	Total height: 525 	Frame format: progressive 	Polarities: -vsync -hsync 	Pixelclock: 27000000 Hz (59.94 frames per second) 	Horizontal frontporch: 16 	Horizontal sync: 62 	Horizontal backporch: 60 	Vertical frontporch: 9 	Vertical sync: 6 	Vertical backporch: 30 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 2 	Flags: CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 480 lines, progressive
--- kernel messages
[52130.500357] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138309 comm=v4l2-ctl
[52130.508906] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138319 comm=bash
[52130.524919] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[52130.524926] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[52130.524929] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[52130.524934] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[52131.777467] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52131.792441] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52131.792685] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52131.793861] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52131.794376] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[52131.794989] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52131.798481] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[52131.799393] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.799780] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.800128] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.800476] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.800905] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.801263] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.801616] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.802037] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.802375] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.802830] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.803413] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.804081] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.804387] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.804762] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.805103] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.805391] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.836109] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52131.864647] elgato_gchd 1-2:1.0: START poll=186 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[52131.865080] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52132.176764] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52132.209521] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52132.243722] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52132.277784] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52132.311901] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52139.892423] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138388 comm=v4l2-ctl

=== hdmi: output sizes (480p)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9486336 bytes, ~11857 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30/1 ; decode errors 0
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30/1  ~11857 kbit/s, decode errors 0
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 1306624 bytes, ~1685 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30/1  ~1685 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[52140.540601] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138408 comm=v4l2-ctl
[52140.545680] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138411 comm=v4l2-ctl
[52140.561731] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138424 comm=bash
[52140.578797] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[52140.578803] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[52140.578806] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[52140.578811] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[52141.799975] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52141.814886] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52141.815084] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52141.816357] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52141.817022] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[52141.817483] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52141.820820] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[52141.821481] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.821883] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.822147] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.822399] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.822652] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.823271] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.823532] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.823806] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.824095] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.824358] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.824618] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.825048] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.825305] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.825573] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.826021] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.826285] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.849908] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.880743] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[52141.887006] elgato_gchd 1-2:1.0: START poll=220 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0152 ack=1
[52141.887458] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52142.224721] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52142.225091] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52142.269947] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52142.316071] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52142.360379] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52142.404801] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52149.819451] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138468 comm=v4l2-ctl
[52149.822701] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138471 comm=v4l2-ctl
[52149.832546] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138482 comm=bash
[52149.850294] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[52149.850301] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[52149.850304] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[52149.850310] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[52151.114598] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52151.129846] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52151.130152] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52151.131441] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52151.132203] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[52151.132652] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52151.135776] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52151.136450] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.136752] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.137012] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.137273] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.137560] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.137849] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.138126] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.138398] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.138704] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.139003] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.139260] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.139528] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.139967] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.140314] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.140611] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.140927] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.163931] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.190954] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52151.201885] elgato_gchd 1-2:1.0: START poll=239 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52151.202286] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52151.826010] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52151.826161] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52152.305329] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52152.598207] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52152.896902] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52153.226543] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52159.514471] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138527 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 480p
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16809984 bytes, ~15805 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15805 kbit/s, decode errors 1
[PASS] stream 720x480 (60/1|60000/1001) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15805 kbit/s)
frames/s 59.8, pictures/s (not repeats) 59.8
[PASS] level 3.1 1: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16551936 bytes, ~15810 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15810 kbit/s, decode errors 0
[PASS] stream 720x480 (60/1|60000/1001) progressive
$ c_level
30
[PASS] level 3.1 0: H.264 level 30
[PASS] level 3.1 0: CBR 15000 kbit/s measured (15810 kbit/s)
frames/s 59.8, pictures/s (not repeats) 59.8
[PASS] level 3.1 0: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
--- kernel messages
[52160.152980] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138546 comm=v4l2-ctl
[52160.158796] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138551 comm=v4l2-ctl
[52160.162554] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138557 comm=v4l2-ctl
[52160.166213] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138564 comm=v4l2-ctl
[52160.169411] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138567 comm=v4l2-ctl
[52160.174910] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138578 comm=bash
[52160.189818] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[52160.189824] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[52160.189826] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[52160.189831] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[52161.305009] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52161.321345] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52161.321558] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52161.322474] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52161.323258] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[52161.323689] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52161.327200] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52161.327974] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.328282] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.328825] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.329654] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.330088] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.330344] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.330603] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.331041] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.331283] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.331524] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.331952] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.332201] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.332438] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.332699] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.333206] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.333442] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.354589] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.378850] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52161.393446] elgato_gchd 1-2:1.0: START poll=260 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52161.393934] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52161.705711] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52161.739192] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52161.773666] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52161.807453] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52161.841377] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52171.587235] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138650 comm=v4l2-ctl
[52171.590918] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138656 comm=v4l2-ctl
[52171.595210] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138659 comm=v4l2-ctl
[52171.603313] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138671 comm=bash
[52171.621924] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[52171.621930] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[52171.621932] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[52171.621937] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[52172.872135] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52172.886961] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52172.887268] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52172.888682] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52172.889292] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[52172.889894] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52172.892980] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52172.893638] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.893911] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.894183] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.894440] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.895151] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.895541] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.895838] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.896140] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.896416] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.896711] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.897000] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.897266] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.897544] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.897827] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.898111] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.898389] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.924303] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.952360] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52172.959109] elgato_gchd 1-2:1.0: START poll=224 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52172.959541] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52173.271359] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52173.304833] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52173.339248] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52173.373232] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52173.406920] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: bitrate: CBR measured (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 12s
capture: 20738048 bytes, ~15834 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15834 kbit/s, decode errors 1
[PASS] CBR 15000 kbit/s measured (15834 kbit/s)
--- kernel messages
[52183.691295] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138758 comm=v4l2-ctl
[52183.696989] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138764 comm=v4l2-ctl
[52183.700470] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138766 comm=v4l2-ctl
[52183.706970] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138777 comm=bash
[52183.720989] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb0bf rgb=1
[52183.720995] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[52183.720997] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x480 fps=60/1 interlaced=0
[52183.721003] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x480 fps=60/1 interlaced=0
[52184.855595] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52184.870131] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52184.870320] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52184.871542] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52184.872176] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x480 fps=60/1 interlaced=0
[52184.872594] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52184.876018] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52184.876672] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.876920] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.877184] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.877462] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.877743] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.877991] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.878238] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.878493] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.878747] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.878992] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.879239] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.879493] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.880147] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.880405] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.880673] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.880966] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.903673] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.930244] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52184.942285] elgato_gchd 1-2:1.0: START poll=246 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52184.942674] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52185.254571] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52185.287974] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52185.322125] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52185.356322] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52185.390240] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 720p60
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 60 Hz (NTSC) source's output to 720p60. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 21782528 bytes, ~27228 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1  ~27228 kbit/s, decode errors 0
[PASS] stream 1280x720 (60/1|60000/1001) progressive
frames/s and pictures/s (not repeats): 59.8 59.8
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1280 	Active height: 720 	Total width: 1650 	Total height: 750 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (60.00 frames per second) 	Horizontal frontporch: 110 	Horizontal sync: 40 	Horizontal backporch: 220 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 20 	Standards: CTA-861 	CTA-861 VIC: 4 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 720 lines, progressive
--- kernel messages
[52225.525972] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138911 comm=v4l2-ctl
[52225.534549] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138921 comm=bash
[52225.551529] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb05c rgb=1
[52225.551533] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[52225.551536] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[52225.551540] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[52226.744564] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52226.759813] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52226.760130] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52226.761538] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52226.762390] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[52226.762915] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52226.765864] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52226.766512] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.766928] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.767202] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.767456] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.767922] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.768193] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.768443] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.768778] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.769119] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.769388] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.769675] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.770045] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.770325] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.770590] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.771074] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.771391] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.796668] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.828003] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52226.831898] elgato_gchd 1-2:1.0: START poll=210 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52226.832320] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52227.148216] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52227.168440] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52227.187998] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52227.206778] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52227.225953] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52235.185387] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=138990 comm=v4l2-ctl

=== hdmi: output sizes (720p60)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9613312 bytes, ~11892 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~11892 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 1306624 bytes, ~1685 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~1685 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[52235.831155] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139010 comm=v4l2-ctl
[52235.839751] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139013 comm=v4l2-ctl
[52235.847890] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139024 comm=bash
[52235.862597] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb05c rgb=1
[52235.862604] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[52235.862607] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[52235.862612] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[52237.018455] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52237.033127] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52237.033444] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52237.034615] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52237.035262] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[52237.035720] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52237.039147] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52237.039816] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.040100] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.040371] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.040663] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.040940] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.041205] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.041456] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.041743] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.042031] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.042289] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.042566] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.042821] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.043075] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.043337] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.043651] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.043900] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.065771] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.091478] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52237.105503] elgato_gchd 1-2:1.0: START poll=253 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52237.106044] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52237.443247] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52237.443402] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52237.487785] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52237.534553] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52237.579092] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52237.623141] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52244.996236] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139071 comm=v4l2-ctl
[52244.999529] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139074 comm=v4l2-ctl
[52245.006573] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139085 comm=bash
[52245.025229] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb05c rgb=1
[52245.025236] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[52245.025239] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[52245.025249] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[52246.212746] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52246.227780] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52246.227975] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52246.229336] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52246.229918] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[52246.230329] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52246.233694] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52246.234315] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.234568] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.234862] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.235129] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.235406] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.235675] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.235936] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.236202] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.236442] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.236722] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.236992] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.237237] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.237493] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.237997] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.238240] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.238488] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.260321] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.285741] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52246.299912] elgato_gchd 1-2:1.0: START poll=254 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52246.300288] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52246.891101] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52246.891257] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52247.405125] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52247.726665] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52248.058815] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52248.377974] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52254.794413] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139130 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 720p60
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16224256 bytes, ~15700 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~15700 kbit/s, decode errors 0
[FAIL] stream: expected 1280x720 (60/1|60000/1001) progressive, got: codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15700 kbit/s)
frames/s 29.8, pictures/s (not repeats) 29.8
[FAIL] level 3.1 1: 60 pictures per second (the source's rate) (29.8 frames/s, 29.8 pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 10s
capture: 28327936 bytes, ~27304 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1  ~27304 kbit/s, decode errors 0
[PASS] stream 1280x720 (60/1|60000/1001) progressive
$ c_level
40
[PASS] level 3.1 0: H.264 level 40
[PASS] level 3.1 0: CBR 26250 kbit/s measured (27304 kbit/s)
frames/s 60.0, pictures/s (not repeats) 60.0
[PASS] level 3.1 0: 60 pictures per second (the source's rate) (60.0 frames/s, 60.0 pictures/s)
--- kernel messages
[52255.442164] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139149 comm=v4l2-ctl
[52255.448811] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139154 comm=v4l2-ctl
[52255.455838] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139160 comm=v4l2-ctl
[52255.460691] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139167 comm=v4l2-ctl
[52255.464379] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139170 comm=v4l2-ctl
[52255.471528] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139181 comm=bash
[52255.488751] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb05c rgb=1
[52255.488759] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[52255.488763] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[52255.488773] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[52256.825125] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52256.840363] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52256.840674] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52256.842201] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52256.843193] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[52256.843666] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52256.846348] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52256.847158] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.847469] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.848104] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.848429] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.848806] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.849127] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.849429] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.849753] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.850054] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.850348] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.850684] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.850989] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.851270] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.851654] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.851991] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.852273] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.877909] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.908036] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52256.912455] elgato_gchd 1-2:1.0: START poll=216 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52256.912885] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52257.259157] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52257.294814] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52257.328273] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52257.362225] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52257.396759] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52267.126990] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139253 comm=v4l2-ctl
[52267.131347] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139259 comm=v4l2-ctl
[52267.134870] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139262 comm=v4l2-ctl
[52267.140677] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139273 comm=bash
[52267.159028] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba94 samples6463=1 avg6463=0xb05c rgb=1
[52267.159033] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[52267.159036] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[52267.159040] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[52268.453311] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52268.468628] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52268.468843] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52268.470569] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52268.471191] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[52268.471636] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52268.474594] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52268.475300] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.475572] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.475850] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.476121] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.476385] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.476648] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.476942] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.477235] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.477540] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.477846] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.478118] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.478383] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.478673] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.478928] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.479222] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.479491] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.502293] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.529123] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52268.540652] elgato_gchd 1-2:1.0: START poll=243 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52268.541062] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52268.857040] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52268.877228] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52268.896541] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52268.915811] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52268.935003] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: bitrate: CBR measured (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 12s
capture: 35786752 bytes, ~27266 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60/1  ~27266 kbit/s, decode errors 0
[PASS] CBR 26250 kbit/s measured (27266 kbit/s)
--- kernel messages
[52279.551864] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139361 comm=v4l2-ctl
[52279.558287] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139367 comm=v4l2-ctl
[52279.560779] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139369 comm=v4l2-ctl
[52279.565934] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139379 comm=bash
[52279.579995] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb05c rgb=1
[52279.580001] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[52279.580003] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=60/1 interlaced=0
[52279.580007] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=60/1 interlaced=0
[52280.701471] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52280.716980] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52280.717180] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52280.718291] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52280.719183] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=60/1 interlaced=0
[52280.719619] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52280.722885] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52280.723544] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.723812] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.724100] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.724354] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.724614] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.724890] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.725120] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.725374] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.725658] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.725936] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.726195] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.726425] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.726689] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.726989] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.727236] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.727475] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.749479] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.777039] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52280.788984] elgato_gchd 1-2:1.0: START poll=244 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52280.789407] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52281.105502] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52281.126085] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52281.145069] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52281.164901] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52281.183784] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 1080p60
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 60 Hz (NTSC) source's output to 1080p60. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 9224192 bytes, ~11902 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~11902 kbit/s, decode errors 1
[PASS] stream 1920x1080 (30/1|30000/1001) progressive
frames/s and pictures/s (not repeats): 29.8 29.8
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1920 	Active height: 1080 	Total width: 2200 	Total height: 1125 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 148500000 Hz (60.00 frames per second) 	Horizontal frontporch: 88 	Horizontal sync: 44 	Horizontal backporch: 148 	Vertical frontporch: 4 	Vertical sync: 5 	Vertical backporch: 36 	Standards: CTA-861, DMT 	CTA-861 VIC: 16 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 1080 lines, progressive
--- kernel messages
[52338.227048] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139510 comm=v4l2-ctl
[52338.235604] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139520 comm=bash
[52338.255722] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb6d7 rgb=1
[52338.255733] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=60/1 interlaced=0 signal_present=1
[52338.255737] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52338.255744] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52339.543174] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52339.560023] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52339.560246] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52339.561563] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52339.562158] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52339.562733] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52339.565999] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52339.566810] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.567148] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.567464] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.567812] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.568168] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.568817] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.569268] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.569671] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.570130] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.570538] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.570989] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.571358] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.572199] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.572737] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.573461] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.573945] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.604844] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52339.632236] elgato_gchd 1-2:1.0: START poll=179 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52339.632772] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52340.075612] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52340.118868] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52340.160956] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52340.214563] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52340.259685] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52348.026802] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139590 comm=v4l2-ctl

=== hdmi: output sizes (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 1280x720 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=1280,height=720,pixelformat=MPEG
capturing 8s
capture: 12427264 bytes, ~15697 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~15697 kbit/s, decode errors 0
[PASS] stream 1280x720 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9355264 bytes, ~11942 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 0
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~11942 kbit/s, decode errors 0
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 1306624 bytes, ~1668 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 0
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~1668 kbit/s, decode errors 0
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[52348.666059] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139610 comm=v4l2-ctl
[52348.672138] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139613 comm=v4l2-ctl
[52348.679234] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139624 comm=bash
[52348.697865] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb6d7 rgb=1
[52348.697871] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=60/1 interlaced=0 signal_present=1
[52348.697874] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52348.697879] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52349.910133] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52349.925234] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52349.925430] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52349.927325] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52349.927898] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52349.928548] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52349.931208] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52349.932406] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.932814] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.933119] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.933395] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.933950] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.934244] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.934545] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.935096] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.935397] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.935850] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.936148] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.936434] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.936949] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.937249] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.937551] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.938317] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.966265] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52349.997393] elgato_gchd 1-2:1.0: START poll=193 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52349.998661] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52350.394739] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52350.430122] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52350.464077] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52350.497905] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52350.531901] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52358.187055] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139671 comm=v4l2-ctl
[52358.190954] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139674 comm=v4l2-ctl
[52358.198708] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139685 comm=bash
[52358.218855] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb6d7 rgb=1
[52358.218861] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=60/1 interlaced=0 signal_present=1
[52358.218863] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52358.218868] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52359.469307] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52359.491579] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52359.491922] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52359.493836] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52359.495109] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52359.495792] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52359.497686] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52359.498557] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.499076] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.499427] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.499925] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.500270] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.500820] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.501152] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.501523] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.502084] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.502388] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.502719] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.503017] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.503335] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.503764] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.504058] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.504352] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.527715] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.555260] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52359.563595] elgato_gchd 1-2:1.0: START poll=230 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52359.564028] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52359.952124] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52359.952281] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52359.997364] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52360.044086] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52360.088298] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52360.132932] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52367.337403] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139731 comm=v4l2-ctl
[52367.340608] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139734 comm=v4l2-ctl
[52367.346718] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139745 comm=bash
[52367.365816] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba97 samples6463=1 avg6463=0xb6d7 rgb=1
[52367.365822] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=60/1 interlaced=0 signal_present=1
[52367.365825] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52367.365829] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52368.635681] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52368.650878] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52368.651086] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52368.652516] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52368.653422] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52368.653884] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52368.656845] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52368.657544] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.657849] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.658115] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.658394] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.658688] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.658972] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.659232] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.659501] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.659910] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.660199] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.660473] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.660768] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.661059] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.661317] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.661631] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.661914] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.686283] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.717590] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52368.723101] elgato_gchd 1-2:1.0: START poll=220 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52368.723871] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52369.353206] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52369.353362] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52369.877885] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52370.194547] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52370.510721] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52370.828241] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52377.141986] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139790 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
inactive
[PASS] inactive for 1080p60 (no effect)
--- kernel messages
[52377.782025] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139809 comm=v4l2-ctl
[52377.787172] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139814 comm=v4l2-ctl

=== hdmi: bitrate: CBR measured (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 12s
capture: 39972864 bytes, ~30946 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~30946 kbit/s, decode errors 1
[PASS] CBR 30000 kbit/s measured (30946 kbit/s)
--- kernel messages
[52378.435427] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139833 comm=v4l2-ctl
[52378.441249] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139840 comm=v4l2-ctl
[52378.443755] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139842 comm=v4l2-ctl
[52378.448585] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139852 comm=bash
[52378.462531] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba94 samples6463=1 avg6463=0xb6d7 rgb=1
[52378.462536] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=60/1 interlaced=0 signal_present=1
[52378.462538] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52378.462543] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52379.680085] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52379.697315] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52379.697691] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52379.698658] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52379.699230] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=60/1 interlaced=0
[52379.699817] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52379.704260] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52379.705254] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.705693] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.706076] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.706439] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.706862] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.707228] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.707584] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.707987] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.708378] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.708799] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.709213] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.709663] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.710050] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.710437] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.710849] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.711227] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.742451] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52379.769783] elgato_gchd 1-2:1.0: START poll=161 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52379.770465] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52380.188777] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52380.205987] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52380.222547] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52380.239504] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52380.257026] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 1080p30
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 60 Hz (NTSC) source's output to 1080p30. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (1080p30)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 23879680 bytes, ~30812 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~30812 kbit/s, decode errors 1
[PASS] stream 1920x1080 (30/1|30000/1001) progressive
frames/s and pictures/s (not repeats): 29.8 29.8
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1920 	Active height: 1080 	Total width: 2200 	Total height: 1125 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (30.00 frames per second) 	Horizontal frontporch: 88 	Horizontal sync: 44 	Horizontal backporch: 148 	Vertical frontporch: 4 	Vertical sync: 5 	Vertical backporch: 36 	Standards: CTA-861 	CTA-861 VIC: 34 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 1080 lines, progressive
--- kernel messages
[52466.805939] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139977 comm=v4l2-ctl
[52466.817129] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=139987 comm=bash
[52466.835952] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa2f9 samples6463=1 avg6463=0xb6d7 rgb=1
[52466.835959] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[52466.835962] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52466.835967] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52468.091294] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52468.108187] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52468.108422] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52468.109676] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52468.110603] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52468.111912] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52468.114365] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52468.115844] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.116406] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.116993] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.117494] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.118035] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.118574] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.119042] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.119555] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.120088] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.120614] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.121394] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.121983] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.122398] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.122868] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.123260] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.123718] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.152877] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.188479] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.218567] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52468.247028] elgato_gchd 1-2:1.0: START poll=392 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52468.247482] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52468.679400] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52468.696746] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52468.714204] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52468.730903] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52468.747635] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52477.437172] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140056 comm=v4l2-ctl

=== hdmi: output sizes (1080p30)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 1280x720 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=1280,height=720,pixelformat=MPEG
capturing 8s
capture: 12165120 bytes, ~15696 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~15696 kbit/s, decode errors 1
[PASS] stream 1280x720 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9355264 bytes, ~11942 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~11942 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2355200 bytes, ~2913 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~2913 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[52478.131281] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140076 comm=v4l2-ctl
[52478.137299] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140079 comm=v4l2-ctl
[52478.146061] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140090 comm=bash
[52478.165662] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa2f9 samples6463=1 avg6463=0xb6d7 rgb=1
[52478.165669] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[52478.165672] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52478.165677] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52479.421927] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52479.437755] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52479.438199] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52479.439640] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52479.440193] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52479.440912] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52479.443740] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52479.444468] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.444932] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.445249] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.445681] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.446408] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.447432] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.447864] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.448163] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.448482] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.448992] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.449289] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.449633] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.449964] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.450270] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.450691] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.450998] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.478806] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.509779] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.538091] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.566879] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52479.576497] elgato_gchd 1-2:1.0: START poll=434 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52479.576917] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52479.980344] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52480.012529] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52480.045438] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52480.083257] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52480.116898] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52487.841467] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140137 comm=v4l2-ctl
[52487.847201] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140140 comm=v4l2-ctl
[52487.853888] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140151 comm=bash
[52487.868214] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa2f9 samples6463=1 avg6463=0xb6d7 rgb=1
[52487.868220] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[52487.868222] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52487.868227] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52489.074698] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52489.090875] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52489.091089] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52489.092634] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52489.093428] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52489.094065] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52489.096809] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52489.097485] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.097783] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.098066] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.098349] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.098633] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.098899] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.099184] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.099458] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.099746] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.100028] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.100357] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.100657] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.100943] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.101226] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.101506] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.101781] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.124130] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.154209] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.181312] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.211067] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52489.229636] elgato_gchd 1-2:1.0: START poll=462 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52489.230213] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52489.619923] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52489.620102] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52489.666943] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52489.710616] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52489.757526] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52489.801022] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52497.317865] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140197 comm=v4l2-ctl
[52497.322089] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140200 comm=v4l2-ctl
[52497.329979] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140211 comm=bash
[52497.346604] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa2f9 samples6463=1 avg6463=0xb6d7 rgb=1
[52497.346614] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[52497.346618] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52497.346629] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52498.466939] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52498.483534] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52498.483845] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52498.484909] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52498.485430] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52498.485968] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52498.489515] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52498.490170] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.490421] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.490938] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.491211] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.491469] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.491919] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.492167] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.492431] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.492967] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.493224] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.493473] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.493964] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.494210] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.494465] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.494979] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.495411] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.519087] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.548892] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.574806] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.600216] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52498.622527] elgato_gchd 1-2:1.0: START poll=482 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52498.622942] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52499.067349] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52499.067565] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52499.270143] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52499.517531] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52499.765720] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52499.823090] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52507.306153] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140256 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (1080p30)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
inactive
[PASS] inactive for 1080p30 (no effect)
--- kernel messages
[52507.951869] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140275 comm=v4l2-ctl
[52507.959649] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140280 comm=v4l2-ctl

=== hdmi: bitrate: CBR measured (1080p30)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 12s
capture: 39645184 bytes, ~31094 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 ; decode errors 2
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1  ~31094 kbit/s, decode errors 2
[PASS] CBR 30000 kbit/s measured (31094 kbit/s)
--- kernel messages
[52508.618948] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140299 comm=v4l2-ctl
[52508.624811] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140306 comm=v4l2-ctl
[52508.627211] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140308 comm=v4l2-ctl
[52508.632389] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140318 comm=bash
[52508.648121] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa2f9 samples6463=1 avg6463=0xb6d7 rgb=1
[52508.648127] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[52508.648130] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52508.648134] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52509.871606] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52509.889580] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52509.889929] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52509.891160] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52509.891727] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=30/1 interlaced=0
[52509.892307] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52509.895537] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52509.896347] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.896712] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.897054] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.897348] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.897665] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.897999] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.898309] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.898668] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.899006] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.899304] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.899660] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.899987] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.900396] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.900817] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.901126] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.901436] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.928789] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.958177] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52509.986244] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52510.018223] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52510.028515] elgato_gchd 1-2:1.0: START poll=433 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52510.028963] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52510.461343] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52510.478300] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52510.495246] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52510.512464] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52510.529083] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 576p
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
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
[52567.251209] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140450 comm=v4l2-ctl
[52567.262942] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140460 comm=bash
[52567.283101] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[52567.283109] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[52567.283112] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[52567.283117] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[52568.475793] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52568.491103] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52568.491321] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52568.492646] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52568.493431] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[52568.493900] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52568.496980] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52568.497647] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.497934] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.498185] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.498448] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.498758] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.499067] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.499339] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.499616] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.500007] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.500389] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.500728] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.501024] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.501310] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.501648] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.501932] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.502209] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.526847] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.555546] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52568.576598] elgato_gchd 1-2:1.0: START poll=272 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52568.577011] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52568.908413] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52568.940814] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52568.977321] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52569.011369] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52569.044502] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52577.114565] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140529 comm=v4l2-ctl

=== hdmi: output sizes (576p)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x576
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9551872 bytes, ~11939 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~11939 kbit/s, decode errors 1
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
[52577.774012] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140549 comm=v4l2-ctl
[52577.779889] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140552 comm=v4l2-ctl
[52577.787825] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140563 comm=bash
[52577.804846] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[52577.804853] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[52577.804855] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[52577.804860] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[52578.951836] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52578.967945] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52578.968203] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52578.969138] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52578.969713] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[52578.970728] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52578.973855] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52578.974688] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.974974] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.975232] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.975514] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.975776] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.976033] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.976302] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.976580] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.976866] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.977151] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.977408] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.977672] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.977951] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.978225] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.978502] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52578.978778] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52579.001023] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52579.028070] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52579.053425] elgato_gchd 1-2:1.0: START poll=280 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52579.053946] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52579.410144] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52579.410284] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52579.454345] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52579.502715] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52579.548029] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52579.592156] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52587.395522] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140610 comm=v4l2-ctl
[52587.399443] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140613 comm=v4l2-ctl
[52587.408557] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140624 comm=bash
[52587.426379] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[52587.426385] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[52587.426387] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[52587.426391] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[52588.659786] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52588.674665] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52588.674871] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52588.676181] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52588.676740] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[52588.677141] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52588.680552] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52588.681234] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.681537] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.681806] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.682056] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.682328] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.682959] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.683232] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.683763] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.684017] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.684299] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.684863] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.685135] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.685465] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.685769] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.686051] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.686316] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.715104] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.743108] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52588.760078] elgato_gchd 1-2:1.0: START poll=261 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52588.760482] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52589.129434] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52589.129583] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52589.338219] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52589.552071] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52589.610671] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52589.823849] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52597.297665] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140669 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 576p
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16486400 bytes, ~15776 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15776 kbit/s, decode errors 0
[PASS] stream 720x576 (50/1) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15776 kbit/s)
frames/s 50.0, pictures/s (not repeats) 50.0
[PASS] level 3.1 1: 50 pictures per second (the source's rate) (50.0 frames/s, 50.0 pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16420864 bytes, ~15789 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15789 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
$ c_level
30
[PASS] level 3.1 0: H.264 level 30
[PASS] level 3.1 0: CBR 15000 kbit/s measured (15789 kbit/s)
frames/s 49.8, pictures/s (not repeats) 43.2
[FAIL] level 3.1 0: 50 pictures per second (the source's rate) (49.8 frames/s, 43.2 pictures/s)
--- kernel messages
[52597.963002] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140688 comm=v4l2-ctl
[52597.969064] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140693 comm=v4l2-ctl
[52597.973038] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140699 comm=v4l2-ctl
[52597.977871] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140706 comm=v4l2-ctl
[52597.981584] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140709 comm=v4l2-ctl
[52597.987172] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140720 comm=bash
[52598.003075] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[52598.003081] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[52598.003084] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[52598.003089] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[52599.200300] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52599.219390] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52599.219590] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52599.220830] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52599.221618] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[52599.222101] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52599.225305] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52599.225975] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.226223] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.226488] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.226779] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.227071] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.227319] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.227626] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.227895] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.228146] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.228394] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.228720] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.229015] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.229304] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.229607] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.229894] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.230144] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.255448] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.292745] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52599.304863] elgato_gchd 1-2:1.0: START poll=245 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52599.305254] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52599.634169] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52599.669124] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52599.702814] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52599.736817] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52599.770852] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52609.600127] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140792 comm=v4l2-ctl
[52609.604889] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140798 comm=v4l2-ctl
[52609.609476] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140801 comm=v4l2-ctl
[52609.619447] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140814 comm=bash
[52609.636274] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[52609.636280] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[52609.636282] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[52609.636287] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[52610.878709] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52610.893770] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52610.893974] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52610.895367] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52610.896292] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[52610.897356] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52610.899834] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52610.900642] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.900955] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.901268] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.901656] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.901961] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.902263] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.902571] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.902892] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.903179] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.903539] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.903866] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.904174] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.904525] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.904841] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.905132] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.905452] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.931529] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.959510] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52610.979192] elgato_gchd 1-2:1.0: START poll=273 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52610.979636] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52611.310947] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52611.343594] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52611.379970] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52611.415081] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52611.448187] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: bitrate: CBR measured (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 12s
capture: 20344832 bytes, ~15894 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15894 kbit/s, decode errors 1
[PASS] CBR 15000 kbit/s measured (15894 kbit/s)
--- kernel messages
[52622.607699] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140900 comm=v4l2-ctl
[52622.615839] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140906 comm=v4l2-ctl
[52622.618590] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140908 comm=v4l2-ctl
[52622.625014] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=140919 comm=bash
[52622.640963] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb0c3 rgb=1
[52622.640968] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[52622.640970] elgato_gchd 1-2:1.0: signal detected: input=0 mode=720x576 fps=50/1 interlaced=0
[52622.640975] elgato_gchd 1-2:1.0: capture setup: input=0 mode=720x576 fps=50/1 interlaced=0
[52623.893127] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52623.908307] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52623.908567] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52623.909760] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52623.910317] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=720x576 fps=50/1 interlaced=0
[52623.910809] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52623.914229] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52623.914933] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.915194] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.915500] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.915781] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.916047] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.916300] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.916598] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.916888] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.917143] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.917427] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.917734] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.918015] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.918299] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.918585] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.918873] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.919134] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.941980] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.969496] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52623.993782] elgato_gchd 1-2:1.0: START poll=276 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52623.994305] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52624.325840] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52624.358856] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52624.395138] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52624.429220] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52624.462595] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 720p50
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 50 Hz (PAL) source's output to 720p50. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (720p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 21458944 bytes, ~27336 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27336 kbit/s, decode errors 1
[PASS] stream 1280x720 (50/1) progressive
frames/s and pictures/s (not repeats): 49.8 49.8
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1280 	Active height: 720 	Total width: 1980 	Total height: 750 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (50.00 frames per second) 	Horizontal frontporch: 440 	Horizontal sync: 40 	Horizontal backporch: 220 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 20 	Standards: CTA-861 	CTA-861 VIC: 19 	Flags: CE-video, has CTA-861 VIC 
[PASS] DV timings: 720 lines, progressive
--- kernel messages
[52669.170488] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141049 comm=v4l2-ctl
[52669.177743] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141059 comm=bash
[52669.193909] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[52669.193915] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[52669.193918] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[52669.193923] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[52670.461551] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52670.478745] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52670.478977] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52670.480197] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52670.481197] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[52670.481762] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52670.484746] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52670.485560] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.485869] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.486159] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.486548] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.486876] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.487183] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.487501] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.487838] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.488138] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.488490] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.488868] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.489153] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.489468] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.489784] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.490080] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.490366] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.515248] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.544839] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52670.564112] elgato_gchd 1-2:1.0: START poll=266 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52670.564695] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52670.899611] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52670.918785] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52670.938164] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52670.958142] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52670.977712] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52679.119896] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141129 comm=v4l2-ctl

=== hdmi: output sizes (720p50)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9551872 bytes, ~11939 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~11939 kbit/s, decode errors 0
[PASS] stream 640x480 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2289664 bytes, ~2898 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~2898 kbit/s, decode errors 1
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[52679.787625] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141149 comm=v4l2-ctl
[52679.798246] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141152 comm=v4l2-ctl
[52679.814813] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141165 comm=bash
[52679.827824] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[52679.827831] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[52679.827833] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[52679.827837] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[52680.975840] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52680.990749] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52680.990955] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52680.992637] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52680.993565] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[52680.994000] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52680.996651] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52680.997274] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.997551] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.997816] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.998068] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.998324] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.998590] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.998837] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.999071] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.999324] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.999598] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52680.999846] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.000097] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.000360] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.000639] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.000897] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.001143] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.022784] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.047901] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.072791] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52681.076231] elgato_gchd 1-2:1.0: START poll=314 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52681.076647] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52681.431291] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52681.431683] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52681.479141] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52681.524131] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52681.568783] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52681.613784] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52689.331865] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141209 comm=v4l2-ctl
[52689.336052] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141212 comm=v4l2-ctl
[52689.345852] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141223 comm=bash
[52689.362661] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[52689.362675] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[52689.362681] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[52689.362691] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[52690.614989] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52690.631397] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52690.631746] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52690.632949] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52690.633488] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[52690.633947] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52690.637346] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52690.638060] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.638351] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.638649] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.638939] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.639222] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.639527] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.639814] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.640091] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.640405] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.640750] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.641032] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.641329] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.641624] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.641904] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.642189] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.642547] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.667560] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.695902] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52690.716848] elgato_gchd 1-2:1.0: START poll=273 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52690.717250] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52691.145836] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52691.145993] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52691.311345] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52691.541289] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52691.773017] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52692.002638] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52699.199616] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141268 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (720p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 720p50
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16486400 bytes, ~15701 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~15701 kbit/s, decode errors 0
[FAIL] stream: expected 1280x720 (50/1) progressive, got: codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15701 kbit/s)
frames/s 24.8, pictures/s (not repeats) 24.8
[FAIL] level 3.1 1: 50 pictures per second (the source's rate) (24.8 frames/s, 24.8 pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 10s
capture: 28196864 bytes, ~27375 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27375 kbit/s, decode errors 1
[PASS] stream 1280x720 (50/1) progressive
$ c_level
40
[PASS] level 3.1 0: H.264 level 40
[PASS] level 3.1 0: CBR 26250 kbit/s measured (27375 kbit/s)
frames/s 49.8, pictures/s (not repeats) 49.8
[PASS] level 3.1 0: 50 pictures per second (the source's rate) (49.8 frames/s, 49.8 pictures/s)
--- kernel messages
[52699.850866] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141287 comm=v4l2-ctl
[52699.857926] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141291 comm=v4l2-ctl
[52699.862618] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141298 comm=v4l2-ctl
[52699.866859] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141305 comm=v4l2-ctl
[52699.871359] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141308 comm=v4l2-ctl
[52699.877620] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141319 comm=bash
[52699.892649] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[52699.892659] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[52699.892662] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[52699.892669] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[52701.077633] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52701.093331] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52701.093563] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52701.094757] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52701.095329] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[52701.095834] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52701.099786] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52701.100570] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.101190] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.101672] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.101981] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.102296] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.102620] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.102927] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.103253] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.103696] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.104012] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.104326] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.104634] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.104938] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.105224] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.105534] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.105841] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.130589] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.160608] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52701.178813] elgato_gchd 1-2:1.0: START poll=264 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52701.179276] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52701.547225] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52701.579808] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52701.612920] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52701.651286] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52701.684367] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52711.946718] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141391 comm=v4l2-ctl
[52711.951928] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141397 comm=v4l2-ctl
[52711.956442] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141400 comm=v4l2-ctl
[52711.966493] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141413 comm=bash
[52711.982610] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[52711.982615] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[52711.982617] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[52711.982622] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[52713.267166] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52713.282075] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52713.282285] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52713.283702] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52713.284413] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[52713.284808] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52713.288026] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52713.288737] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.289026] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.289309] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.289583] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.289868] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.290144] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.290434] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.290708] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.291024] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.291308] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.291581] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.291863] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.292146] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.292414] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.292688] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.292959] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.319923] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.352857] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52713.367533] elgato_gchd 1-2:1.0: START poll=245 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52713.368073] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52713.703794] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52713.722873] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52713.741984] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52713.762482] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52713.781247] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: bitrate: CBR measured (720p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 12s
capture: 35524608 bytes, ~27326 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~27326 kbit/s, decode errors 1
[PASS] CBR 26250 kbit/s measured (27326 kbit/s)
--- kernel messages
[52724.893953] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141499 comm=v4l2-ctl
[52724.900508] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141505 comm=v4l2-ctl
[52724.902844] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141507 comm=v4l2-ctl
[52724.908637] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141517 comm=bash
[52724.923316] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb05c rgb=1
[52724.923323] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1280x720 fps=50/1 interlaced=0 signal_present=1
[52724.923326] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1280x720 fps=50/1 interlaced=0
[52724.923331] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1280x720 fps=50/1 interlaced=0
[52726.084882] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52726.099730] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52726.099921] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52726.101320] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52726.102059] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1280x720 fps=50/1 interlaced=0
[52726.102434] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52726.105648] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52726.106266] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.106518] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.106768] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.107040] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.107297] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.107593] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.107861] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.108110] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.108361] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.108617] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.108867] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.109111] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.109362] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.109615] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.109861] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.110109] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.131812] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.157196] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52726.165028] elgato_gchd 1-2:1.0: START poll=231 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52726.165422] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52726.501578] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52726.520575] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52726.542516] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52726.560318] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52726.579140] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 1080p50
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 50 Hz (PAL) source's output to 1080p50. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (1080p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 23941120 bytes, ~31092 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31092 kbit/s, decode errors 1
[PASS] stream 1920x1080 (25/1) progressive
frames/s and pictures/s (not repeats): 24.8 24.5
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1920 	Active height: 1080 	Total width: 2640 	Total height: 1125 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 148500000 Hz (50.00 frames per second) 	Horizontal frontporch: 528 	Horizontal sync: 44 	Horizontal backporch: 148 	Vertical frontporch: 4 	Vertical sync: 5 	Vertical backporch: 36 	Standards: CTA-861 	CTA-861 VIC: 31 	Flags: CE-video, has CTA-861 VIC 
[PASS] DV timings: 1080 lines, progressive
--- kernel messages
[52778.331909] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141647 comm=v4l2-ctl
[52778.343490] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141657 comm=bash
[52778.366136] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
[52778.366155] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
[52778.366158] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52778.366162] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52779.633031] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52779.648092] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52779.648313] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52779.649236] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52779.649741] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52779.650194] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52779.653990] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52779.654699] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.654964] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.655254] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.655568] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.655841] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.656118] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.656449] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.656737] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.657008] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.657274] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.659542] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.659814] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.660077] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.660362] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.660686] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.660976] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.687675] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.717693] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52779.733680] elgato_gchd 1-2:1.0: START poll=253 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52779.734126] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52780.192723] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52780.209806] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52780.226896] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52780.243911] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52780.260427] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52789.029952] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141726 comm=v4l2-ctl

=== hdmi: output sizes (1080p50)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 1280x720 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=1280,height=720,pixelformat=MPEG
capturing 8s
capture: 12296192 bytes, ~15764 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~15764 kbit/s, decode errors 0
[PASS] stream 1280x720 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9355264 bytes, ~11842 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~11842 kbit/s, decode errors 1
[PASS] stream 640x480 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2355200 bytes, ~3098 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~3098 kbit/s, decode errors 1
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[52789.680076] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141746 comm=v4l2-ctl
[52789.686237] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141749 comm=v4l2-ctl
[52789.694033] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141760 comm=bash
[52789.712273] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
[52789.712279] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
[52789.712287] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52789.712313] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52790.943988] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52790.959214] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52790.959466] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52790.960712] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52790.961273] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52790.961860] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52790.965166] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52790.965862] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.966134] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.966419] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.966693] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.966954] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.967230] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.967499] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.967792] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.968069] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.968334] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.968608] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.968898] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.969155] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.969422] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.969702] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.969961] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52790.993682] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52791.021339] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52791.044715] elgato_gchd 1-2:1.0: START poll=286 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52791.045139] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52791.474794] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52791.507562] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52791.540012] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52791.578170] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52791.611525] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52799.420578] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141806 comm=v4l2-ctl
[52799.424761] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141809 comm=v4l2-ctl
[52799.431872] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141820 comm=bash
[52799.453174] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
[52799.453189] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
[52799.453197] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52799.453207] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52800.694261] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52800.709241] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52800.709767] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52800.710758] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52800.711222] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52800.712038] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52800.715737] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52800.716744] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.717185] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.717523] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.717827] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.718122] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.718451] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.718798] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.719089] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.719423] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.719743] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.720043] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.720347] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.720673] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.720989] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.721322] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.721649] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.749552] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.782153] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52800.794674] elgato_gchd 1-2:1.0: START poll=244 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52800.795068] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52801.211399] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52801.211553] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52801.258861] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52801.303732] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52801.349427] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52801.393920] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52808.997593] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141867 comm=v4l2-ctl
[52809.001469] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141870 comm=v4l2-ctl
[52809.008307] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141881 comm=bash
[52809.024931] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
[52809.024936] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
[52809.024939] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52809.024944] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52810.303785] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52810.320068] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52810.320686] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52810.321917] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52810.322523] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52810.323343] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52810.326290] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52810.327502] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.327857] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.328173] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.328493] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.328811] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.329139] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.329451] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.329760] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.330057] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.330366] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.330655] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.330952] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.331282] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.331591] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.331880] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.332195] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.357832] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.387342] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52810.405626] elgato_gchd 1-2:1.0: START poll=261 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52810.406053] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52810.860615] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52810.860778] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52811.055117] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52811.279292] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52811.504903] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52811.615389] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52819.135292] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141925 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (1080p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
inactive
[PASS] inactive for 1080p50 (no effect)
--- kernel messages
[52819.777901] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141944 comm=v4l2-ctl
[52819.783621] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141949 comm=v4l2-ctl

=== hdmi: bitrate: CBR measured (1080p50)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 12s
capture: 39849984 bytes, ~31132 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31132 kbit/s, decode errors 1
[PASS] CBR 30000 kbit/s measured (31132 kbit/s)
--- kernel messages
[52820.437000] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141968 comm=v4l2-ctl
[52820.441282] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141975 comm=v4l2-ctl
[52820.444043] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141977 comm=v4l2-ctl
[52820.449683] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=141987 comm=bash
[52820.471336] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
[52820.471359] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
[52820.471362] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52820.471366] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52821.656080] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52821.671369] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52821.671583] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52821.672695] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52821.673617] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
[52821.674095] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52821.677331] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52821.678251] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.678558] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.678856] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.679138] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.679459] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.679736] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.680013] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.680301] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.680605] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.680877] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.681172] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.681486] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.681809] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.682107] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.682401] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.682701] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.708408] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.738269] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52821.756957] elgato_gchd 1-2:1.0: START poll=264 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52821.757387] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52822.216741] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52822.233504] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52822.250364] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52822.267480] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52822.284324] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 1080p25
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 50 Hz (PAL) source's output to 1080p25. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== hdmi: capture at the source size, DV timings (1080p25)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 24203264 bytes, ~31029 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31029 kbit/s, decode errors 0
[PASS] stream 1920x1080 (25/1) progressive
frames/s and pictures/s (not repeats): 25.0 25.0
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1920 	Active height: 1080 	Total width: 2640 	Total height: 1125 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (25.00 frames per second) 	Horizontal frontporch: 528 	Horizontal sync: 44 	Horizontal backporch: 148 	Vertical frontporch: 4 	Vertical sync: 5 	Vertical backporch: 36 	Standards: CTA-861 	CTA-861 VIC: 33 	Flags: CE-video, has CTA-861 VIC 
[PASS] DV timings: 1080 lines, progressive
--- kernel messages
[52866.352755] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142115 comm=v4l2-ctl
[52866.359999] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142125 comm=bash
[52866.376956] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52866.376962] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52866.376965] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52866.376969] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52867.501763] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52867.516798] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52867.516983] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52867.518369] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52867.519531] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52867.520224] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52867.522677] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52867.523591] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.523832] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.524089] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.524574] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.524875] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.525153] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.525675] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.525924] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.526181] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.526657] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.526929] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.527177] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.527672] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.527952] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.528236] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.528521] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.551303] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.578516] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.606844] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.633193] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.659144] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52867.682323] elgato_gchd 1-2:1.0: START poll=590 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52867.682709] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52868.140966] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52868.157668] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52868.174596] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52868.191710] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52868.208553] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52877.020613] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142194 comm=v4l2-ctl

=== hdmi: output sizes (1080p25)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 1280x720 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=1280,height=720,pixelformat=MPEG
capturing 8s
capture: 12165120 bytes, ~15798 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~15798 kbit/s, decode errors 1
[PASS] stream 1280x720 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 8437760 bytes, ~11884 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~11884 kbit/s, decode errors 1
[PASS] stream 640x480 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2355200 bytes, ~3098 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~3098 kbit/s, decode errors 1
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[52877.806631] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142214 comm=v4l2-ctl
[52877.814832] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142217 comm=v4l2-ctl
[52877.824342] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142228 comm=bash
[52877.844287] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52877.844293] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52877.844295] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52877.844300] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52879.060037] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52879.074947] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52879.075282] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52879.076486] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52879.077129] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52879.077685] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52879.080999] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52879.081719] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.081997] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.082281] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.082563] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.082837] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.083125] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.083406] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.083676] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.083935] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.084213] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.084506] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.084776] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.085059] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.085436] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.085712] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.086001] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.109133] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.138595] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.166140] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.193102] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.223143] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52879.240414] elgato_gchd 1-2:1.0: START poll=560 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52879.240835] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52879.670657] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52879.703223] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52879.735935] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52879.773849] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52879.807512] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52887.689295] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142274 comm=v4l2-ctl
[52887.692594] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142277 comm=v4l2-ctl
[52887.701635] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142288 comm=bash
[52887.719602] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52887.719607] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52887.719610] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52887.719615] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52888.317232] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52888.317239] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52888.317243] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52888.317248] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52889.452018] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52889.473879] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52889.474188] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52889.476080] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52889.476733] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52889.477558] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52889.479890] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52889.480898] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.481337] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.482175] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.483385] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.484072] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.484641] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.485301] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.485804] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.486178] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.486951] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.487509] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.487906] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.488565] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.489170] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.489792] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.490166] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.517141] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.544615] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.574980] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.606168] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.635735] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52889.639223] elgato_gchd 1-2:1.0: START poll=512 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52889.639676] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52890.056166] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52890.056334] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52890.103205] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52890.148215] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52890.193746] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52890.237424] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52897.417332] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142334 comm=v4l2-ctl
[52897.421318] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142337 comm=v4l2-ctl
[52897.431987] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142348 comm=bash
[52897.449661] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52897.449669] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52897.449673] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52897.449679] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52898.698640] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52898.714804] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52898.715025] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52898.715914] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52898.716434] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52898.717018] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52898.720748] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52898.721601] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.721879] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.722170] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.722819] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.723298] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.723651] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.723974] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.724305] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.725021] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.725864] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.726474] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.726987] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.727347] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.727682] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.727989] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.728359] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.756413] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.786407] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.815344] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.843513] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.870923] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52898.880153] elgato_gchd 1-2:1.0: START poll=533 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52898.880604] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52899.335181] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[52899.336600] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52899.529969] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52899.753840] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52899.979649] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52900.089990] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52907.461945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142393 comm=v4l2-ctl

=== hdmi: H.264 Level 3.1 (1080p25)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
inactive
[PASS] inactive for 1080p25 (no effect)
--- kernel messages
[52908.127605] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142412 comm=v4l2-ctl
[52908.136038] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142417 comm=v4l2-ctl

=== hdmi: bitrate: CBR measured (1080p25)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 12s
capture: 39448576 bytes, ~31061 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31061 kbit/s, decode errors 1
[PASS] CBR 30000 kbit/s measured (31061 kbit/s)
--- kernel messages
[52908.788173] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142436 comm=v4l2-ctl
[52908.795826] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142443 comm=v4l2-ctl
[52908.799520] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142445 comm=v4l2-ctl
[52908.807424] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142455 comm=bash
[52908.820376] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52908.820380] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52908.820382] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52908.820386] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52910.041677] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52910.056734] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52910.056945] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52910.058155] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52910.058891] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52910.059338] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52910.062657] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52910.063316] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.063611] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.063866] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.064143] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.064501] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.064783] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.065035] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.065290] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.065578] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.065838] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.066112] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.066395] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.066648] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.066904] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.067242] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.067514] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.090871] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.118276] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.146452] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.173623] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.201279] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52910.222052] elgato_gchd 1-2:1.0: START poll=574 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52910.222531] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52910.682245] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52910.698684] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52910.714850] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52910.731553] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52910.748778] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: color range (RGB source) measured
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=0
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 20213760 bytes, ~31098 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31098 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 97.4 8.7 134.8 29.0 189.0
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 97.4, saturation 8.7, hue 134.8, Y 10-90% 29.0-189.0
$ v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=1
$ v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=1
capturing 7s
capture: 19820544 bytes, ~30969 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30969 kbit/s, decode errors 1
picture hdmi_color_range=1: 94.9 10.1 134.4 16.0 201.0
  picture hdmi_color_range=1: Y 94.9, saturation 10.1, hue 134.4, Y 10-90% 16.0-201.0
[PASS] Expanded: wider luma spread than Standard (spread 160 -> 185)
capturing 8s
during capture: v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=0
capture: 23879680 bytes, ~32489 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~32489 kbit/s, decode errors 1
$ kcount encoder restart
0
[PASS] no encoder restart for a range change
$ v4l2-ctl -d /dev/elgato-gchd -c hdmi_color_range=0
--- kernel messages
[52925.043859] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142505 comm=v4l2-ctl
[52925.049552] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142508 comm=v4l2-ctl
[52925.052589] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142511 comm=v4l2-ctl
[52925.058381] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142522 comm=bash
[52925.073742] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52925.073747] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52925.073749] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52925.073752] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52926.224066] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52926.239372] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52926.239554] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52926.240897] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52926.241944] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52926.242306] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52926.245242] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52926.245937] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.246196] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.246485] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.246751] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.247178] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.247486] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.247755] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.248028] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.248298] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.248581] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.248858] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.249119] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.249391] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.249670] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.249940] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.250192] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.273474] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.299989] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.328092] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.357406] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.387548] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52926.404700] elgato_gchd 1-2:1.0: START poll=559 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52926.405143] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52926.863702] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52926.880518] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52926.897498] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52926.914247] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52926.931271] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52936.034789] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142595 comm=v4l2-ctl
[52936.038713] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142598 comm=v4l2-ctl
[52936.043991] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142607 comm=bash
[52936.060194] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52936.060201] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52936.060203] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52936.060208] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52937.303961] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52937.319303] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52937.319866] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52937.321550] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52937.322651] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52937.323410] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52937.325230] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52937.326124] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.326775] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.327243] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.327664] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.328042] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.328480] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.328799] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.329153] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.329507] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.329832] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.330255] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.330654] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.331041] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.331389] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.331678] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.331980] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.356381] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.384172] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.411857] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.440541] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.470271] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52937.484878] elgato_gchd 1-2:1.0: START poll=552 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52937.485328] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52937.944573] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52937.961446] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52937.978311] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52937.995133] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52938.011747] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52947.322319] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142694 comm=bash
[52947.348275] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52947.348281] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52947.348284] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52947.348288] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52948.544532] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52948.560674] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52948.560881] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52948.562198] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52948.562678] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52948.563118] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52948.566632] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52948.567361] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.567677] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.567962] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.568241] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.568524] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.568807] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.569088] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.569399] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.569676] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.569950] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.570228] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.570508] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.570796] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.571074] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.571360] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.571638] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.595096] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.626082] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.653479] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.680679] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.708365] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52948.726250] elgato_gchd 1-2:1.0: START poll=560 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52948.726722] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52949.186440] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52949.202404] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52949.219459] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52949.236572] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52949.253053] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52951.332532] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142697 comm=v4l2-ctl
[52958.281456] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142743 comm=v4l2-ctl

=== hdmi: picture settings measured
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 19886080 bytes, ~31072 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31072 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 97.4 8.7 134.8 29.0 189.0
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 97.4, saturation 8.7, hue 134.8, Y 10-90% 29.0-189.0
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=100
capturing 7s
capture: 19689472 bytes, ~30764 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30764 kbit/s, decode errors 1
picture brightness=100: 229.8 8.7 134.8 187.0 254.0
  picture brightness=100: Y 229.8, saturation 8.7, hue 134.8, Y 10-90% 187.0-254.0
[PASS] brightness +100: brighter (Y 97.4 -> 229.8)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=-100
capturing 7s
capture: 20148224 bytes, ~30997 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30997 kbit/s, decode errors 0
picture brightness=-100: 6.1 8.7 134.8 1.0 29.0
  picture brightness=-100: Y 6.1, saturation 8.7, hue 134.8, Y 10-90% 1.0-29.0
[PASS] brightness -100: darker (Y 97.4 -> 6.1)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,saturation=-100
capturing 7s
capture: 18120704 bytes, ~31242 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31242 kbit/s, decode errors 1
picture brightness=0,saturation=-100: 97.4 0.0 0.0 29.0 189.0
  picture brightness=0,saturation=-100: Y 97.4, saturation 0.0, hue 0.0, Y 10-90% 29.0-189.0
[PASS] saturation -100: no color (saturation 8.7 -> 0.0)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=100
capturing 7s
capture: 19951616 bytes, ~31174 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31174 kbit/s, decode errors 1
picture saturation=100: 97.4 17.5 133.4 29.0 189.0
  picture saturation=100: Y 97.4, saturation 17.5, hue 133.4, Y 10-90% 29.0-189.0
[PASS] saturation +100: more color (saturation 8.7 -> 17.5)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0,contrast=100
capturing 7s
capture: 19951616 bytes, ~31174 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31174 kbit/s, decode errors 1
picture saturation=0,contrast=100: 156.2 8.7 134.8 43.0 254.0
  picture saturation=0,contrast=100: Y 156.2, saturation 8.7, hue 134.8, Y 10-90% 43.0-254.0
[PASS] contrast +100: levels further from black (bright picture, the top clipped) (10% 29.0 -> 43.0, 90% 189.0 -> 254.0)
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=-100
capturing 7s
capture: 20279296 bytes, ~30726 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30726 kbit/s, decode errors 0
picture contrast=-100: 16.0 8.7 134.8 16.0 16.0
  picture contrast=-100: Y 16.0, saturation 8.7, hue 134.8, Y 10-90% 16.0-16.0
[PASS] contrast -100: narrower luma spread (spread 160 -> 0)
$ sh -c v4l2-ctl -d /dev/elgato-gchd -l | grep -E '^ *hue ' | grep -v inactive
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=slider
[PASS] hue control active
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=0,hue=90
capturing 7s
capture: 19623936 bytes, ~30662 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30662 kbit/s, decode errors 1
picture contrast=0,hue=90: 97.4 8.8 165.2 29.0 189.0
  picture contrast=0,hue=90: Y 97.4, saturation 8.8, hue 165.2, Y 10-90% 29.0-189.0
[PASS] hue +90: colors shifted (hue 134.8 -> 165.2)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=-90
capturing 7s
capture: 19795968 bytes, ~30931 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30931 kbit/s, decode errors 1
picture hue=-90: 97.4 8.5 103.6 29.0 189.0
  picture hue=-90: Y 97.4, saturation 8.5, hue 103.6, Y 10-90% 29.0-189.0
[PASS] hue -90: colors shifted (hue 134.8 -> 103.6)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=0
capturing 10s
during capture: v4l2-ctl -d /dev/elgato-gchd -c saturation=-100
capture: 31531008 bytes, ~30912 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30912 kbit/s, decode errors 1
$ kcount encoder restart
0
[PASS] no encoder restart for a picture change
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0
--- kernel messages
[52958.941518] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142760 comm=v4l2-ctl
[52958.950998] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142763 comm=v4l2-ctl
[52958.958076] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142773 comm=bash
[52958.974058] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52958.974065] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52958.974069] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52958.974074] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52960.205871] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52960.222623] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52960.222833] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52960.224252] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52960.224922] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52960.225383] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52960.228518] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52960.229223] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.229532] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.229850] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.230145] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.230465] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.230752] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.231030] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.231339] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.231635] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.231896] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.232169] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.232485] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.232771] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.233057] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.233387] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.233689] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.256809] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.286260] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.318895] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.350669] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.386232] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52960.387958] elgato_gchd 1-2:1.0: START poll=505 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52960.388492] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52960.847572] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52960.864263] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52960.881219] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52960.898053] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52960.914844] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52970.069158] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142856 comm=v4l2-ctl
[52970.075458] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142865 comm=bash
[52970.095247] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52970.095254] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52970.095257] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52970.095263] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52971.369355] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52971.391494] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52971.391846] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52971.393969] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52971.395773] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52971.396490] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52971.397748] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52971.398916] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.399347] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.399763] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.400191] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.400622] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.401028] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.401475] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.401883] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.402301] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.402710] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.403117] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.403590] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.403987] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.404408] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.404818] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.405244] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.435849] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.463804] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.496142] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.527422] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.554716] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52971.556903] elgato_gchd 1-2:1.0: START poll=506 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52971.557402] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52972.010929] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52972.027474] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52972.044573] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52972.061467] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52972.078975] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52980.675701] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142939 comm=v4l2-ctl
[52980.681797] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=142948 comm=bash
[52980.701895] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52980.701902] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52980.701904] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52980.701910] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52981.883226] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52981.898630] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52981.898825] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52981.899989] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52981.900708] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52981.901120] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52981.904586] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52981.905317] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.905611] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.905909] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.906179] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.906797] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.907062] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.907462] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.907750] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.908025] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.908311] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.908587] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.908879] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.909166] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.909484] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.909783] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.910075] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.933678] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.961595] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52981.996160] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52982.026780] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52982.055796] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52982.064189] elgato_gchd 1-2:1.0: START poll=528 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52982.064628] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52982.510827] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52982.527773] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52982.544585] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52982.561629] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52982.579501] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[52990.755276] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143022 comm=v4l2-ctl
[52990.760522] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143031 comm=bash
[52990.777223] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52990.777229] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52990.777231] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52990.777235] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52991.343767] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[52991.343779] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[52991.343784] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52991.343793] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52992.481657] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[52992.499103] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[52992.499393] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[52992.500351] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[52992.500880] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[52992.501359] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[52992.505109] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52992.505856] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.506152] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.506483] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.506766] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.507055] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.507380] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.507748] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.508126] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.508491] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.508802] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.509124] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.509488] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.509775] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.510083] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.510385] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.510680] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.536790] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.565245] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.594940] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.628661] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[52992.664420] elgato_gchd 1-2:1.0: START poll=495 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[52992.664832] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[52993.118004] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[52993.135051] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[52993.152410] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[52993.168610] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[52993.185601] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53001.240658] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143110 comm=v4l2-ctl
[53001.255280] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143121 comm=bash
[53001.270176] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53001.270182] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53001.270202] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53001.270207] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53002.482484] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53002.498547] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53002.498775] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53002.500408] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53002.500938] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53002.501461] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53002.504560] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53002.505335] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.505655] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.505962] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.506271] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.506572] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.506877] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.507184] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.507509] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.507808] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.508128] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.508449] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.508763] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.509080] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.509451] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.509779] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.510080] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.535686] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.567943] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.598344] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.633088] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.661095] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53002.663879] elgato_gchd 1-2:1.0: START poll=510 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53002.664324] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53003.124037] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53003.140608] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53003.157502] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53003.174393] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53003.191645] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53012.225435] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143194 comm=v4l2-ctl
[53012.231517] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143203 comm=bash
[53012.250040] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53012.250047] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53012.250049] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53012.250053] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53013.462213] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53013.484126] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53013.484527] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53013.485750] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53013.486338] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53013.487045] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53013.490365] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53013.491295] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.491712] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.492091] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.492495] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.492884] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.493354] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.493711] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.494091] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.494505] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.494848] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.495222] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.495636] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.495986] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.496444] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.496799] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.497096] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.521749] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.550307] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.582477] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.610395] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.640520] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53013.649616] elgato_gchd 1-2:1.0: START poll=528 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53013.650057] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53014.106864] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53014.123640] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53014.140604] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53014.157763] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53014.175161] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53023.178995] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143286 comm=v4l2-ctl
[53023.185469] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143295 comm=bash
[53023.201244] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53023.201250] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53023.201253] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53023.201258] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53024.344275] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53024.358921] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53024.359111] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53024.360346] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53024.360875] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53024.361448] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53024.364788] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53024.365538] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.365785] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.366040] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.366300] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.366570] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.366826] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.367077] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.367336] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.367602] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.367882] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.368128] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.368418] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.368662] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.368916] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.369168] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.369427] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.391618] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.417799] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.443549] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.468878] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.494675] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.520056] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53024.524386] elgato_gchd 1-2:1.0: START poll=617 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53024.524765] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53024.971398] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53024.987662] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53025.005569] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53025.021696] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53025.039303] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53032.609416] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143371 comm=v4l2-ctl
[53032.612813] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143376 comm=v4l2-ctl
[53032.618224] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143385 comm=bash
[53032.636019] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53032.636027] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53032.636030] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53032.636036] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53033.937865] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53033.953610] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53033.953884] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53033.955109] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53033.955771] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53033.956348] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53033.959770] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53033.960617] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.960980] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.961369] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.961730] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.962086] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.962465] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.962834] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.963241] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.963619] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.964014] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.964375] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.964709] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.965083] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.965458] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.965831] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.966210] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53033.990191] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53034.017464] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53034.045921] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53034.073581] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53034.102005] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53034.118953] elgato_gchd 1-2:1.0: START poll=564 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53034.119389] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53034.578982] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53034.595456] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53034.612299] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53034.629181] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53034.646123] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53043.360756] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143458 comm=v4l2-ctl
[53043.366795] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143467 comm=bash
[53043.383211] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53043.383216] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53043.383219] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53043.383223] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53044.640558] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53044.655954] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53044.656238] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53044.657609] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53044.658277] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53044.658841] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53044.661870] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53044.662718] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.663003] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.663334] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.663650] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.663919] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.664384] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.664677] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.664925] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.665213] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.665497] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.665798] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.666074] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.666549] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.666801] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.667079] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.667638] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.691282] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.718989] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.746385] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.773376] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.799891] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53044.821265] elgato_gchd 1-2:1.0: START poll=579 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53044.821705] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53045.281155] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53045.298308] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53045.315057] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53045.331873] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53045.348437] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53054.287362] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143539 comm=v4l2-ctl
[53054.614254] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143555 comm=bash
[53054.630969] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53054.630977] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53054.630980] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53054.630987] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53055.864926] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53055.880592] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53055.880790] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53055.881737] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53055.882406] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53055.882834] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53055.886484] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53055.887225] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.887530] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.887806] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.888088] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.888549] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.888979] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.889286] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.889586] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.889865] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.890147] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.890430] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.890706] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.890985] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.891341] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.891638] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.891935] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.916362] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.944966] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53055.974028] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53056.004849] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53056.035055] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53056.045975] elgato_gchd 1-2:1.0: START poll=536 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53056.046418] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53056.505490] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53056.522418] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53056.539113] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53056.555684] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53056.572948] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53058.622131] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143558 comm=v4l2-ctl
[53068.088333] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143604 comm=v4l2-ctl

=== hdmi: bitrate: VBR, limits, per output size, change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 10s
capture: 31793152 bytes, ~30867 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30867 kbit/s, decode errors 1
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=10000000
capturing 10s
capture: 12296192 bytes, ~12676 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~12676 kbit/s, decode errors 1
[PASS] VBR at the lowest: lower than CBR at the highest (VBR 12676, CBR 30867 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
$ v video_bitrate
30000000
[PASS] above the highest: refused or limited
$ v video_bitrate
10000000
[PASS] below the lowest: refused or limited
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=8000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=29000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
$ v video_bitrate
8000000
[PASS] 480x360 kept its bitrate
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v video_bitrate
29000000
[PASS] source size kept its bitrate
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=30000000
capturing 14s
during capture: v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=28000000
capture: 40628224 bytes, ~46168 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 6
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~46168 kbit/s, decode errors 6
$ v video_bitrate
28000000
[PASS] bitrate changed while capturing
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143798 comm=bash
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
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
elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=619 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143801 comm=v4l2-ctl
elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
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
elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=528 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: HDMI output now 0
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=244 bytes=15990784 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143839 comm=v4l2-ctl
[PASS] encoder restarted for it
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=30000000
--- kernel messages
[53068.735883] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143623 comm=v4l2-ctl
[53068.744756] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143628 comm=v4l2-ctl
[53068.749222] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143633 comm=v4l2-ctl
[53068.754963] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143643 comm=bash
[53068.769635] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53068.769641] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53068.769644] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53068.769649] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53069.944952] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53069.961128] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53069.961346] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53069.962787] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53069.963354] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53069.963809] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53069.967066] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53069.967757] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.968016] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.968289] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.968549] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.968795] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.969053] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.969326] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.969598] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.969856] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.970129] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.970408] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.970677] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.970951] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.971226] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.971509] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.971762] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53069.993908] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53070.024089] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53070.048966] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53070.074286] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53070.102675] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53070.126475] elgato_gchd 1-2:1.0: START poll=586 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53070.126867] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53070.586553] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53070.603113] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53070.619589] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53070.636910] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53070.654011] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53081.752824] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143678 comm=v4l2-ctl
[53081.761572] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143687 comm=bash
[53081.777218] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53081.777224] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53081.777226] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53081.777231] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53082.315883] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53082.315894] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53082.315898] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53082.315906] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53083.341131] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53083.357085] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53083.357318] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53083.358489] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53083.359082] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53083.359616] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53083.362985] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53083.363653] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.363902] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.364149] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.364408] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.364646] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.364903] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.365164] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.365412] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.365648] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.365897] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.366148] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.366416] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.366656] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.366931] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.367210] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.367453] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.390423] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.417308] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.445279] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.472502] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.500529] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53083.522416] elgato_gchd 1-2:1.0: START poll=583 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53083.522808] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53083.978319] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53084.003105] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53084.028210] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53084.053015] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53084.078096] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53094.756187] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143726 comm=v4l2-ctl
[53094.760133] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143730 comm=v4l2-ctl
[53094.762118] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143732 comm=v4l2-ctl
[53094.765114] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143734 comm=v4l2-ctl
[53094.772752] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143741 comm=v4l2-ctl
[53094.776673] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143744 comm=v4l2-ctl
[53094.783764] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143749 comm=v4l2-ctl
[53094.789069] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143753 comm=v4l2-ctl
[53094.792738] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143757 comm=v4l2-ctl
[53094.796911] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143761 comm=v4l2-ctl
[53094.800521] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143765 comm=v4l2-ctl
[53094.805517] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143770 comm=v4l2-ctl
[53094.810066] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143774 comm=v4l2-ctl
[53094.814087] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143779 comm=v4l2-ctl
[53094.817475] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143783 comm=v4l2-ctl
[53095.151108] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143798 comm=bash
[53095.165690] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53095.165695] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53095.165697] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53095.165701] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53096.309306] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53096.324653] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53096.324888] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53096.326376] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53096.327069] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53096.327646] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53096.330508] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53096.331143] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.331522] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.331760] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.332006] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.332502] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.332772] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.333016] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.333497] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.333771] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.334022] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.334501] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.334736] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.334969] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.335396] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.335656] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.335906] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.357194] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.383365] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.408455] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.433351] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.457676] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.483977] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53096.490283] elgato_gchd 1-2:1.0: START poll=619 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53096.490745] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53096.949792] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53096.966508] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53096.983943] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53097.000157] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53097.017112] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53100.156310] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143801 comm=v4l2-ctl
[53100.156540] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[53101.452248] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53101.452579] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53101.453959] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53101.454553] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53101.455514] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53101.456657] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.456955] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.457275] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.457587] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.457901] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.458203] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53101.458994] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.459330] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.459646] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.459950] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.460272] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.460578] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.460871] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.461235] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.461515] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.461799] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.462080] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.463253] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.464020] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.464853] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.465352] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.465727] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.492906] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.521640] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.552312] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.580902] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.609102] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53101.617690] elgato_gchd 1-2:1.0: START poll=528 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53101.618147] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53101.618150] elgato_gchd 1-2:1.0: HDMI output now 0
[53102.078526] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53102.096347] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53102.114432] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53102.132666] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53102.150669] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53112.953695] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143839 comm=v4l2-ctl
[53113.267255] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143851 comm=v4l2-ctl

=== hdmi: source mode change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source in 1080p25. Change the source's output to 1080p50 while it shows, and wait until the picture is back in 1080p50 (close the window if it freezes; it reopens).
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143918 comm=read_thread
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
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
elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=538 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=261 bytes=17104896 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=558 bytes=36569088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=855 bytes=56033280 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6d7 rate6665=0xbb75
elgato_gchd 1-2:1.0: HDMI source mode changed while capturing; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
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
elgato_gchd 1-2:1.0: START poll=251 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[PASS] change to 1080p50 followed
capturing 8s
capture: 24006656 bytes, ~31177 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31177 kbit/s, decode errors 1
[PASS] stream 1920x1080 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato HDMI' shows the source. Set the 50 Hz (PAL) source's output to 1080p25. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.
--- kernel messages
[53113.940061] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143895 comm=v4l2-ctl
[53114.363713] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143918 comm=read_thread
[53114.378499] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53114.378503] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53114.378506] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53114.378510] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53115.606325] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53115.621477] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53115.621686] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53115.622918] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53115.624262] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53115.625265] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53115.627610] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53115.628386] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.628772] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.629114] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.629479] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.629761] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.630053] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.630383] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.630673] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.630979] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.631280] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.631572] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.631861] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.632166] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.632478] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.632781] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.633077] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.658280] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.684479] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.715946] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.748803] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.776665] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53115.786837] elgato_gchd 1-2:1.0: START poll=538 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53115.787294] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53116.245663] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53116.262385] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53116.279231] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53116.296199] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53116.313155] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53132.103894] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6d7 rate6665=0xbb75
[53132.923741] elgato_gchd 1-2:1.0: HDMI source mode changed while capturing; detecting again
[53132.934089] elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
[53134.176676] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
[53134.176689] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
[53134.176698] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53134.176707] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53135.262416] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53135.279635] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53135.280119] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53135.281416] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53135.281943] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53135.282759] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53135.283863] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.284232] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.284518] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.284803] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.285097] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.285392] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.285675] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53135.286423] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.286699] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.287002] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.287324] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.287604] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.287895] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.288209] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.288498] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.288792] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.289053] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.289335] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.289629] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.289920] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.290211] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.290512] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.290795] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.314795] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.348330] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53135.365211] elgato_gchd 1-2:1.0: START poll=251 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53135.365813] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53135.824604] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53135.842735] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53135.857750] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53135.874784] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53135.891697] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53143.461323] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=143971 comm=bash
[53143.479473] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
[53143.479481] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
[53143.479485] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53143.479490] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53144.729080] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53144.744438] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53144.744663] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53144.745979] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53144.746723] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53144.747316] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53144.750521] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53144.751307] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.751647] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.751954] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.752276] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.752596] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.752898] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.753208] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.753548] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.753837] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.754169] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.754516] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.754841] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.755171] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.755548] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.755838] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.756157] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.782223] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.811263] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53144.830005] elgato_gchd 1-2:1.0: START poll=258 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53144.830455] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53145.289291] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53145.306447] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53145.322883] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53145.339936] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53145.356960] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53153.999488] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144016 comm=v4l2-ctl
[53154.107858] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144037 comm=read_thread
[53154.125311] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xbb75 samples6463=1 avg6463=0xb6d7 rgb=1
[53154.125316] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=50/1 interlaced=0 signal_present=1
[53154.125319] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53154.125323] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53155.393492] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53155.408421] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53155.408674] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53155.409955] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53155.410849] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=50/1 interlaced=0
[53155.411288] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53155.414332] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53155.415029] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.415329] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.415591] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.415870] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.416171] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.416469] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.416759] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.417054] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.417369] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.417628] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.417915] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.418214] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.418494] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.418754] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.419028] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.419369] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.444862] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.474315] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53155.493989] elgato_gchd 1-2:1.0: START poll=266 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53155.494435] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53155.953391] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53155.970428] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53155.987223] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53156.004460] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53156.021119] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53174.721222] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6d7 rate6665=0xa13c
[53175.493155] elgato_gchd 1-2:1.0: HDMI source mode changed while capturing; detecting again
[53175.502068] elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
[53176.544136] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53176.544142] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53176.544144] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53176.544150] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53177.623836] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53177.639281] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53177.639594] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53177.640504] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53177.641137] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53177.641842] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53177.642598] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.643386] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.643724] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.644034] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.644337] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.644633] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.644937] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.645241] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53177.646052] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.646371] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.646658] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.646964] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.647264] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.647601] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.647929] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.648235] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.648534] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.648849] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.649174] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.649475] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.649845] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.650176] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.650489] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.650773] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.675903] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.711488] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.747522] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.785248] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53177.804872] elgato_gchd 1-2:1.0: START poll=452 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53177.805402] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53178.263755] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53178.283179] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53178.297503] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53178.314478] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53178.330929] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=H264
capturing 6s
capture: 15339520 bytes, ~20452 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=50/1  ~20452 kbit/s, decode errors 1
$ ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 /home/ff5/gchd-test-logs/suite-hdmi-deep-20261130-025037/hdmi-H_264_format_-10251.ts
h264
[PASS] H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[53184.254901] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144086 comm=v4l2-ctl
[53184.263927] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144095 comm=bash
[53184.283562] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53184.283567] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53184.283570] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53184.283574] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53185.427744] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53185.442656] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53185.442852] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53185.444152] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53185.444949] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53185.445418] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53185.448615] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53185.449624] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.450035] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.450458] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.450831] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.451217] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.451589] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.451960] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.452438] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.453208] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.453750] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.454380] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.454782] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.455262] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.455654] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.456057] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.456496] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.486975] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.519509] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.551234] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.578026] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.606392] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53185.608219] elgato_gchd 1-2:1.0: START poll=505 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53185.608620] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53186.067647] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53186.084241] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53186.101580] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53186.118213] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53186.135302] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53192.475414] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144129 comm=v4l2-ctl

=== hdmi: close and reopen
capturing 4s
capture: 7979008 bytes, ~35462 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~35462 kbit/s, decode errors 1
[PASS] first capture
capturing 4s
capture: 8241152 bytes, ~30522 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~30522 kbit/s, decode errors 1
[PASS] second capture right after
capturing 4s
capture: 8110080 bytes, ~31192 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31192 kbit/s, decode errors 1
[PASS] third capture
--- kernel messages
[53193.149537] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144154 comm=bash
[53193.174103] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53193.174112] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53193.174116] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53193.174123] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53194.448599] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53194.470362] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53194.470612] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53194.471992] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53194.472581] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53194.473182] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53194.476814] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53194.477865] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.478412] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.478834] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.479335] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.479748] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.480155] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.480582] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.481014] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.481460] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.481842] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.482336] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.482794] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.483243] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.483699] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.484126] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.484582] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.512145] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.540312] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.568267] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.595444] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.622917] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53194.635698] elgato_gchd 1-2:1.0: START poll=547 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53194.636134] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53195.095176] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53195.111979] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53195.129011] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53195.145710] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53195.162405] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53198.962967] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144195 comm=bash
[53198.977325] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53198.977330] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53198.977333] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53198.977337] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53200.214119] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53200.229844] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53200.230369] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53200.231739] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53200.232874] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53200.233698] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53200.236115] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53200.237173] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.237615] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.238031] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.238714] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.239130] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.239544] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.239957] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.240443] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.240851] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.241241] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.241629] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.242008] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.242516] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.242883] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.243371] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.243723] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.268891] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.296141] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.325434] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.358616] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.391448] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53200.395433] elgato_gchd 1-2:1.0: START poll=513 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53200.395861] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53200.854930] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53200.871939] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53200.888524] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53200.905468] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53200.922659] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53205.645560] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144236 comm=bash
[53205.665580] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53205.665587] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53205.665591] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53205.665598] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53206.935260] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53206.953833] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53206.954222] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53206.955571] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53206.956362] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53206.957137] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53206.959926] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53206.960727] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.961025] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.961493] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.961943] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.962390] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.962705] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.963069] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.963397] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.963691] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.963997] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.964318] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.964610] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.964894] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.965214] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.965553] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.965854] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53206.991374] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53207.020766] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53207.052084] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53207.081891] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53207.113903] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53207.119256] elgato_gchd 1-2:1.0: START poll=515 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53207.119703] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53207.579209] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53207.597310] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53207.612617] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53207.629618] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53207.646409] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: signal lost and back while capturing
PROMPT: A window 'Elgato HDMI' shows the source. Pull the HDMI cable from the Elgato's HDMI input now and leave it out.
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144304 comm=read_thread
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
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
elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=547 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=261 bytes=17104896 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=558 bytes=36569088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=855 bytes=56033280 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6f9 rate6665=0xa1a8
elgato_gchd 1-2:1.0: input 0: signal lost; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=1
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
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
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144304 comm=read_thread elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1 elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=547 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=261 bytes=17104896 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=558 bytes=36569088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=855 bytes=56033280 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6f9 rate6665=0xa1a8 elgato_gchd 1-2:1.0: input 0: signal lost; detecting again elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=1 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144342 comm=v4l2-ctl elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: no signal on input=0; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0 elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1 elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=534 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6d7 rate6665=0xa13c elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=261 bytes=17104896 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=558 bytes=36569088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=856 bytes=56098816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1153 bytes=75563008 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1451 bytes=95092736 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1748 bytes=114556928 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
[PASS] The picture came back by itself after the cable was put back?
--- kernel messages
[53212.501722] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144304 comm=read_thread
[53212.515308] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53212.515312] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53212.515319] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53212.515324] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53213.728658] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53213.751270] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53213.751598] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53213.753575] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53213.754765] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53213.755640] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53213.757839] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53213.758929] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.759430] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.759747] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.760051] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.760708] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.761054] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.761659] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.762012] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.762636] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.763001] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.763642] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.764015] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.764637] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.765014] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.765635] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.766005] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.792601] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.819733] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.847676] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.875798] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.903612] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53213.916609] elgato_gchd 1-2:1.0: START poll=547 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53213.917035] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53214.376327] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53214.393233] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53214.409881] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53214.426742] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53214.443879] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53230.462678] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6f9 rate6665=0xa1a8
[53231.234399] elgato_gchd 1-2:1.0: input 0: signal lost; detecting again
[53231.248202] elgato_gchd 1-2:1.0: signal present: input=0; first video TS packet on PID 0x1011
[53232.327146] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=1
[53232.327160] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53232.607081] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53232.607087] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53232.881463] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53232.881470] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53233.164286] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53233.164295] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53233.434788] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53233.434795] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53233.732852] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53233.732863] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53234.033250] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53234.033258] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53234.327558] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53234.327569] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53234.610699] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53234.610708] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53234.901965] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53234.901976] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53235.214280] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53235.515035] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53235.815523] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53236.095815] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53236.388701] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53236.675973] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53236.989119] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53237.274367] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53237.562887] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53237.562905] gchd_detection_worker: 8 callbacks suppressed
[53237.562909] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53237.858791] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53237.858800] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53238.160452] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53238.160469] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53238.444928] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53238.444944] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53238.722792] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53238.722801] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53238.990516] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53238.990522] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53239.285691] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53239.285699] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53239.289478] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144342 comm=v4l2-ctl
[53239.568954] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53239.568972] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53239.853917] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53239.853929] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53240.131813] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53240.131824] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53240.431815] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53240.719795] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53241.018744] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53241.302823] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53241.602610] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53241.890102] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53242.191808] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53242.463365] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53242.745305] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53242.745313] gchd_detection_worker: 8 callbacks suppressed
[53242.745314] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53243.040276] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53243.040288] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53243.338385] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53243.338396] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53243.631841] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53243.631849] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53243.919075] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53243.919084] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53244.235595] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53244.235620] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53244.539131] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53244.539143] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53244.821598] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53244.821610] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53245.116927] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53245.116941] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53245.410672] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53245.410679] elgato_gchd 1-2:1.0: no signal on input=0; retrying detection
[53245.711280] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53245.987758] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53246.280549] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53246.561565] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53246.849006] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53247.134825] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa1a8 samples6463=1 avg6463=0xb6f9 rgb=0
[53247.414607] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53247.414616] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53247.414619] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53247.414626] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53248.515462] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53248.531374] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53248.531582] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53248.533057] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53248.533918] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53248.534423] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53248.535158] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.535452] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.535718] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.536008] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.536287] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.536560] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.537074] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.537459] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53248.538338] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.538686] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.539071] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.539440] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.539807] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.540164] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.540570] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.540926] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.541316] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.541690] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.542064] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.542439] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.542802] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.543195] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.543559] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.543905] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.570185] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.599920] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.628174] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.657796] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.685738] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53248.696958] elgato_gchd 1-2:1.0: START poll=534 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53248.697424] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53248.980054] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6d7 rate6665=0xa13c
[53249.155956] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53249.172532] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53249.189364] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53249.206395] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53249.223151] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== hdmi: USB unplugged while capturing
PROMPT: A window 'Elgato HDMI' shows the source. Unplug the Elgato's USB cable from the computer, wait 5 s, plug it in again.
[PASS] device back after the replug
$ cur_input
0
[PASS] input kept after the replug
capturing 6s
capture: 14454784 bytes, ~31423 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1  ~31423 kbit/s, decode errors 1
[PASS] capture after the replug
--- kernel messages
[53288.527527] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144401 comm=read_thread
[53288.540692] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53288.540699] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53288.540701] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53288.540712] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53289.688629] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53289.704731] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53289.704942] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53289.706598] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53289.707210] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53289.707651] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x000a
[53289.710575] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53289.711314] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.711569] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.711814] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.712295] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.712582] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.712857] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.713306] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.713562] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.713811] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.714272] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.714516] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.714770] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.715022] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.715581] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.715852] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.716194] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.738178] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.763258] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.788767] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.816350] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.842601] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.868316] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[53289.870254] elgato_gchd 1-2:1.0: START poll=607 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[53289.870629] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53290.329600] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53290.346610] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53290.363339] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53290.380504] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53290.397244] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53301.560260] usb 1-2: USB disconnect, device number 47
[53310.131174] usb 1-2: new high-speed USB device number 48 using xhci_hcd
[53310.517388] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[53310.517409] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[53310.517415] usb 1-2: Product: GameCapture HD
[53310.517420] usb 1-2: Manufacturer: Elgato
[53310.517424] usb 1-2: SerialNumber: 04107F1267
[53310.525206] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[53310.527936] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video1
[53310.544198] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144427 comm=v4l_id
[53310.545583] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[53310.545925] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[53310.546459] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53310.546470] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53310.547315] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53310.547346] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53310.547363] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53310.547372] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53310.548119] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53310.548159] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53407.427377] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144452 comm=read_thread
[53407.427480] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[53407.806809] elgato_gchd 1-2:1.0: transcoder defaults loaded
[53407.869586] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[53407.883632] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53407.883638] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53407.883642] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53407.883648] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53408.669349] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[53409.262463] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53409.262488] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53409.262498] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53409.262515] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53410.360682] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53410.376468] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53410.376686] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53410.377952] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53410.378689] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53410.379117] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53410.382385] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0000 ack=1
[53410.383122] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.383408] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.383719] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.384009] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.384297] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.384583] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.384860] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.385146] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.385425] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.385721] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.386013] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.386299] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.386585] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.386857] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.387146] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.387422] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.411884] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.443424] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.472530] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.504275] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[53410.541752] elgato_gchd 1-2:1.0: START poll=496 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0010 ack=0
[53410.542120] elgato_gchd 1-2:1.0: START poll=497 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0010 ack=1
[53410.542679] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53410.828734] elgato_gchd 1-2:1.0: HDMI poll: lines6463=0xb6d7 rate6665=0xa13c
[53411.001319] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53411.017718] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53411.034670] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53411.051896] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53411.068675] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[53430.069591] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144485 comm=v4l2-ctl
[53430.085414] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53430.085419] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53430.085421] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53430.085425] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53430.380359] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144496 comm=bash
[53430.397579] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=0
[53430.397584] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53430.397586] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53430.397591] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53430.975801] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xa13c samples6463=1 avg6463=0xb6d7 rgb=1
[53430.975817] elgato_gchd 1-2:1.0: gchd-diag detected input=0 mode=1920x1080 fps=25/1 interlaced=0 signal_present=1
[53430.975824] elgato_gchd 1-2:1.0: signal detected: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53430.975834] elgato_gchd 1-2:1.0: capture setup: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53432.037706] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[53432.052546] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[53432.052859] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[53432.054181] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[53432.054691] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=0 mode=1920x1080 fps=25/1 interlaced=0
[53432.055273] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x000a (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x000a
[53432.058502] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[53432.059179] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.059452] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.059738] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.060007] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.060318] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.060584] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.060855] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.061146] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.061420] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.061684] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.061982] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.062273] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.062549] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.062835] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.063121] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.063414] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.091076] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.121440] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.154978] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.185249] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.217443] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[53432.218022] elgato_gchd 1-2:1.0: START poll=502 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[53432.218461] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[53432.677746] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[53432.694274] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[53432.711223] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[53432.729590] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[53432.744796] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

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
[53439.273559] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144547 comm=v4l2-ctl
[53443.571697] usb 1-2: USB disconnect, device number 48
[53448.337677] usb 1-2: new high-speed USB device number 49 using xhci_hcd
[53448.769684] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[53448.770143] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[53448.770160] usb 1-2: Product: GameCapture HD
[53448.770169] usb 1-2: Manufacturer: Elgato
[53448.770174] usb 1-2: SerialNumber: 04107F1267
[53448.781383] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[53448.784199] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[53448.795921] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144558 comm=v4l_id
[53448.798488] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[53448.798903] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[53448.799573] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53448.799585] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53448.800549] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53448.800579] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53448.800599] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53448.800608] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53448.800925] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53448.801050] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[53453.700885] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144565 comm=v4l2-ctl
[53453.704463] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144568 comm=v4l2-ctl
[53453.706859] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144571 comm=v4l2-ctl
[53453.709488] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144574 comm=v4l2-ctl
[53453.713472] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144577 comm=v4l2-ctl
[53456.988839] usbcore: deregistering interface driver elgato_gchd
[53457.055728] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[53457.055748] usbcore: registered new interface driver elgato_gchd
[53459.116652] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144622 comm=v4l2-ctl
[53459.120659] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144630 comm=v4l2-ctl
[53459.123005] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144632 comm=v4l2-ctl

=== hdmi: v4l2-compliance
$ grep -E ^Total /home/ff5/gchd-test-logs/suite-hdmi-deep-20261130-025037/compliance-hdmi.txt
Total for elgato-gchd device /dev/elgato-gchd: 115, Succeeded: 115, Failed: 0, Warnings: 4
[PASS] v4l2-compliance: 0 failures
--- kernel messages
[53459.763089] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763207] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763223] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763228] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763230] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763233] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763237] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763240] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763242] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763245] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763247] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763250] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763252] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763255] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763257] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763260] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763262] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763265] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763267] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763270] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763273] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763276] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763278] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763281] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763284] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763287] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763290] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763293] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763295] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763298] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763303] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763305] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763308] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763311] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763313] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763316] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763318] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763321] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763323] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763326] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763328] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763331] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763334] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763337] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763339] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763341] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763344] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763347] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763350] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763353] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763355] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763358] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763360] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763363] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763366] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763368] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763371] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763373] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763376] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763378] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763381] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763383] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763386] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763388] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763391] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763394] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763396] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763399] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763401] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763404] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763406] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763409] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763411] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763414] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763416] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763420] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763422] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763425] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763427] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763430] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763432] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763435] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763437] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763440] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763442] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763445] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763447] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763449] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763452] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763455] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763458] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763461] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763463] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763466] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763469] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763471] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763474] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763477] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763480] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763483] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763486] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763488] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.763601] elgato_gchd 1-2:1.0: input switch requested: old=0 new=0 hw_initialized=0 streaming=0
[53459.763605] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[53459.763642] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[53459.763817] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[53459.763850] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[53459.763855] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[53459.763867] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[53459.763870] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[53459.763891] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[53459.763930] elgato_gchd 1-2:1.0: input switch requested: old=0 new=0 hw_initialized=0 streaming=0
[53459.763934] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[53459.763949] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[53459.763953] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[53459.763965] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[53459.763968] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[53459.763979] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[53459.763994] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[53459.764006] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[53459.764012] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[53459.764025] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[53459.764031] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[53459.764043] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[53459.764052] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[53459.764066] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[53459.764074] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[53459.764088] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[53459.764128] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[53459.764142] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[53459.764177] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[53459.764193] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[53459.764198] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[53459.764213] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[53459.764219] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[53459.764235] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[53459.764239] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[53459.764255] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[53459.764259] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[53459.764273] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[53459.764277] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[53459.764291] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[53459.764296] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[53459.764309] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[53459.764339] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[53459.764356] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[53459.764363] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[53459.764376] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[53459.764380] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[53459.764392] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[53459.764397] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[53459.764409] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[53459.768218] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.768321] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.768332] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.768416] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.768425] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[53459.768443] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[53459.771436] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.771504] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.771513] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.771561] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.771568] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[53459.771593] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[53459.774966] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.775047] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.775064] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.775131] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.775138] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[53459.775159] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[53459.776865] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.777116] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.777126] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.777166] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.777171] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.777174] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[53459.777187] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[53459.777222] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.777226] elgato_gchd 1-2:1.0: input switch requested: old=0 new=0 hw_initialized=0 streaming=0
[53459.777228] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance
[53459.777231] elgato_gchd 1-2:1.0: input switch requested: old=0 new=0 hw_initialized=0 streaming=0
[53459.777241] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=144650 comm=v4l2-compliance

=== gchd-test summary
test: hdmi (deep)
device: USB 0fd9:005d; driver: 0.6.1
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.5.1 (2026-11-30)
built: 75c995e Merge fix/bitrate-cur: the bitrate control's value after a set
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
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 1: CBR 15000 kbit/s measured (15805 kbit/s)
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 1: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | hdmi | H.264 Level 3.1 (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 0: H.264 level 30
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 0: CBR 15000 kbit/s measured (15810 kbit/s)
PASS | hdmi | H.264 Level 3.1 (480p) | level 3.1 0: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
PASS | hdmi | bitrate: CBR measured (480p) | CBR 15000 kbit/s measured (15834 kbit/s)
PASS | hdmi | capture at the source size, DV timings (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | hdmi | capture at the source size, DV timings (720p60) | DV timings: 720 lines, progressive
PASS | hdmi | output sizes (720p60) | 640x480 offered
PASS | hdmi | output sizes (720p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | hdmi | output sizes (720p60) | 480x360 offered
PASS | hdmi | output sizes (720p60) | stream 480x360 (30/1|30000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (720p60) | active for 720p60
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
FAIL | hdmi | H.264 Level 3.1 (720p60) | stream: expected 1280x720 (60/1|60000/1001) progressive, got: codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30/1 
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 1: H.264 level 31
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 1: CBR 15000 kbit/s measured (15700 kbit/s)
FAIL | hdmi | H.264 Level 3.1 (720p60) | level 3.1 1: 60 pictures per second (the source's rate) (29.8 frames/s, 29.8 pictures/s)
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 0: H.264 level 40
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 0: CBR 26250 kbit/s measured (27304 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p60) | level 3.1 0: 60 pictures per second (the source's rate) (60.0 frames/s, 60.0 pictures/s)
PASS | hdmi | bitrate: CBR measured (720p60) | CBR 26250 kbit/s measured (27266 kbit/s)
PASS | hdmi | capture at the source size, DV timings (1080p60) | stream 1920x1080 (30/1|30000/1001) progressive
PASS | hdmi | capture at the source size, DV timings (1080p60) | DV timings: 1080 lines, progressive
PASS | hdmi | output sizes (1080p60) | 1280x720 offered
PASS | hdmi | output sizes (1080p60) | stream 1280x720 (30/1|30000/1001) progressive
PASS | hdmi | output sizes (1080p60) | 640x480 offered
PASS | hdmi | output sizes (1080p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | hdmi | output sizes (1080p60) | 480x360 offered
PASS | hdmi | output sizes (1080p60) | stream 480x360 (30/1|30000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (1080p60) | inactive for 1080p60 (no effect)
PASS | hdmi | bitrate: CBR measured (1080p60) | CBR 30000 kbit/s measured (30946 kbit/s)
PASS | hdmi | capture at the source size, DV timings (1080p30) | stream 1920x1080 (30/1|30000/1001) progressive
PASS | hdmi | capture at the source size, DV timings (1080p30) | DV timings: 1080 lines, progressive
PASS | hdmi | output sizes (1080p30) | 1280x720 offered
PASS | hdmi | output sizes (1080p30) | stream 1280x720 (30/1|30000/1001) progressive
PASS | hdmi | output sizes (1080p30) | 640x480 offered
PASS | hdmi | output sizes (1080p30) | stream 640x480 (30/1|30000/1001) progressive
PASS | hdmi | output sizes (1080p30) | 480x360 offered
PASS | hdmi | output sizes (1080p30) | stream 480x360 (30/1|30000/1001) progressive
PASS | hdmi | H.264 Level 3.1 (1080p30) | inactive for 1080p30 (no effect)
PASS | hdmi | bitrate: CBR measured (1080p30) | CBR 30000 kbit/s measured (31094 kbit/s)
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
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 1: CBR 15000 kbit/s measured (15776 kbit/s)
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 1: 50 pictures per second (the source's rate) (50.0 frames/s, 50.0 pictures/s)
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | hdmi | H.264 Level 3.1 (576p) | stream 720x576 (50/1) progressive
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 0: H.264 level 30
PASS | hdmi | H.264 Level 3.1 (576p) | level 3.1 0: CBR 15000 kbit/s measured (15789 kbit/s)
FAIL | hdmi | H.264 Level 3.1 (576p) | level 3.1 0: 50 pictures per second (the source's rate) (49.8 frames/s, 43.2 pictures/s)
PASS | hdmi | bitrate: CBR measured (576p) | CBR 15000 kbit/s measured (15894 kbit/s)
PASS | hdmi | capture at the source size, DV timings (720p50) | stream 1280x720 (50/1) progressive
PASS | hdmi | capture at the source size, DV timings (720p50) | DV timings: 720 lines, progressive
PASS | hdmi | output sizes (720p50) | 640x480 offered
PASS | hdmi | output sizes (720p50) | stream 640x480 (25/1) progressive
PASS | hdmi | output sizes (720p50) | 480x360 offered
PASS | hdmi | output sizes (720p50) | stream 480x360 (25/1) progressive
PASS | hdmi | H.264 Level 3.1 (720p50) | active for 720p50
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
FAIL | hdmi | H.264 Level 3.1 (720p50) | stream: expected 1280x720 (50/1) progressive, got: codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=25/1 
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 1: H.264 level 31
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 1: CBR 15000 kbit/s measured (15701 kbit/s)
FAIL | hdmi | H.264 Level 3.1 (720p50) | level 3.1 1: 50 pictures per second (the source's rate) (24.8 frames/s, 24.8 pictures/s)
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p50) | stream 1280x720 (50/1) progressive
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 0: H.264 level 40
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 0: CBR 26250 kbit/s measured (27375 kbit/s)
PASS | hdmi | H.264 Level 3.1 (720p50) | level 3.1 0: 50 pictures per second (the source's rate) (49.8 frames/s, 49.8 pictures/s)
PASS | hdmi | bitrate: CBR measured (720p50) | CBR 26250 kbit/s measured (27326 kbit/s)
PASS | hdmi | capture at the source size, DV timings (1080p50) | stream 1920x1080 (25/1) progressive
PASS | hdmi | capture at the source size, DV timings (1080p50) | DV timings: 1080 lines, progressive
PASS | hdmi | output sizes (1080p50) | 1280x720 offered
PASS | hdmi | output sizes (1080p50) | stream 1280x720 (25/1) progressive
PASS | hdmi | output sizes (1080p50) | 640x480 offered
PASS | hdmi | output sizes (1080p50) | stream 640x480 (25/1) progressive
PASS | hdmi | output sizes (1080p50) | 480x360 offered
PASS | hdmi | output sizes (1080p50) | stream 480x360 (25/1) progressive
PASS | hdmi | H.264 Level 3.1 (1080p50) | inactive for 1080p50 (no effect)
PASS | hdmi | bitrate: CBR measured (1080p50) | CBR 30000 kbit/s measured (31132 kbit/s)
PASS | hdmi | capture at the source size, DV timings (1080p25) | stream 1920x1080 (25/1) progressive
PASS | hdmi | capture at the source size, DV timings (1080p25) | DV timings: 1080 lines, progressive
PASS | hdmi | output sizes (1080p25) | 1280x720 offered
PASS | hdmi | output sizes (1080p25) | stream 1280x720 (25/1) progressive
PASS | hdmi | output sizes (1080p25) | 640x480 offered
PASS | hdmi | output sizes (1080p25) | stream 640x480 (25/1) progressive
PASS | hdmi | output sizes (1080p25) | 480x360 offered
PASS | hdmi | output sizes (1080p25) | stream 480x360 (25/1) progressive
PASS | hdmi | H.264 Level 3.1 (1080p25) | inactive for 1080p25 (no effect)
PASS | hdmi | bitrate: CBR measured (1080p25) | CBR 30000 kbit/s measured (31061 kbit/s)
PASS | hdmi | color range (RGB source) measured | Expanded: wider luma spread than Standard (spread 160 -> 185)
PASS | hdmi | color range (RGB source) measured | no encoder restart for a range change
PASS | hdmi | picture settings measured | brightness +100: brighter (Y 97.4 -> 229.8)
PASS | hdmi | picture settings measured | brightness -100: darker (Y 97.4 -> 6.1)
PASS | hdmi | picture settings measured | saturation -100: no color (saturation 8.7 -> 0.0)
PASS | hdmi | picture settings measured | saturation +100: more color (saturation 8.7 -> 17.5)
PASS | hdmi | picture settings measured | contrast +100: levels further from black (bright picture, the top clipped) (10% 29.0 -> 43.0, 90% 189.0 -> 254.0)
PASS | hdmi | picture settings measured | contrast -100: narrower luma spread (spread 160 -> 0)
PASS | hdmi | picture settings measured | hue control active
PASS | hdmi | picture settings measured | hue +90: colors shifted (hue 134.8 -> 165.2)
PASS | hdmi | picture settings measured | hue -90: colors shifted (hue 134.8 -> 103.6)
PASS | hdmi | picture settings measured | no encoder restart for a picture change
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | VBR at the lowest: lower than CBR at the highest (VBR 12676, CBR 30867 kbit/s)
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | above the highest: refused or limited
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | below the lowest: refused or limited
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | 480x360 kept its bitrate
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | source size kept its bitrate
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | bitrate changed while capturing
PASS | hdmi | bitrate: VBR, limits, per output size, change while capturing | encoder restarted for it
PASS | hdmi | source mode change while capturing | change to 1080p50 followed
PASS | hdmi | source mode change while capturing | stream 1920x1080 (25/1) progressive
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
PASS: 142  FAIL: 5  WARN: 0  SKIP: 0
