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

## Hardware test (maintainer)

Component deep (driver 0.6.0 on `dev`, suite 0.5.1: the 60 Hz source
first, then the 50 Hz one), then HDMI deep (the laptop; RGB):

```sh
cd ~ && git -C elgato-gchd fetch origin
rm -rf gchd-tests && mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch dev component deep
bash gchd-tests/gchd-test hdmi deep
```

Paste the summaries (and anything awkward); the logs and `kernel.log`
are in `~/gchd-test-logs/`.

## Maintainer comments

Why does the compliance test keep on failing?

== development (--repo): installing the driver of /home/ff5/elgato-gchd (dev) before the test
commit: f03c7db TODO: fix/compliance-allow and feat/level31 to delete
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.6.0[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.6.0/build/elgato_gchd.ko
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

   installed (0.6.0); its output is in the log
PROMPT: Plug in the Elgato Game Capture HD (the driver must be installed).
gchd-test component deep 20261130-015406; suite 0.5.1 (2026-11-30); device /dev/elgato-gchd USB 0fd9:005d; driver 0.6.0; kernel 6.8.0-146-generic

##### Component (deep test)
$ v4l2-ctl -d /dev/elgato-gchd -i 1
Video input set to 1 (Component: Camera, no signal)
ASKED: Do you have a 60 Hz (NTSC) source for Component (a console or player of that TV system)? -> yes
ASKED: Can the 60 Hz (NTSC) source output 480i? -> yes
ASKED: Can the 60 Hz (NTSC) source output 480p? -> yes
ASKED: Can the 60 Hz (NTSC) source output 720p60? -> yes
ASKED: Can the 60 Hz (NTSC) source output 1080i? -> yes
ASKED: Can the 60 Hz (NTSC) source output 1080p60? -> yes
ASKED: Do you have a 50 Hz (PAL) source for Component (a console or player of that TV system)? -> yes
ASKED: Can the 50 Hz (PAL) source output 576i? -> yes
ASKED: Can the 50 Hz (PAL) source output 576p? -> yes
ASKED: Can the 50 Hz (PAL) source output 720p50? -> no
ASKED: Can the 50 Hz (PAL) source output 1080i50? -> no
ASKED: Can the 50 Hz (PAL) source output 1080p50? -> no
ASKED: Can you play a steady sound (a constant tone, e.g. from a phone with a 3.5 mm to RCA cable) into the red/white audio input for the audio level test? -> yes
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
----- 480i
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Connect the 60 Hz (NTSC) source to the Elgato's Component input, switch it on and set its output to 480i. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 9551872 bytes, ~11959 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~11959 kbit/s, decode errors 1
[PASS] stream 720x480 (60000/1001|30000/1001) tt
frames/s and pictures/s (not repeats): 59.5 59.5
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 480 	Total width: 858 	Total height: 525 	Frame format: interlaced 	Polarities: -vsync -hsync 	Pixelclock: 13500000 Hz (59.94 fields per second) 	Horizontal frontporch: 19 	Horizontal sync: 62 	Horizontal backporch: 57 	Field 1: 	Vertical frontporch: 4 	Vertical sync: 3 	Vertical backporch: 15 	Field 2: 	Vertical frontporch: 4 	Vertical sync: 3 	Vertical backporch: 16 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 6 	Flags: half-line, CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 480 lines, interlaced
--- kernel messages
[48757.370366] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123234 comm=v4l2-ctl
[48757.378911] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123244 comm=bash
[48757.397535] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0x9576
[48757.397543] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[48757.397547] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=1
[48757.397552] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=1
[48758.488937] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48758.508023] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48758.508257] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48758.509798] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48758.510567] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=1
[48758.511057] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48758.514229] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[48758.514984] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.515270] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.515569] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.515889] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.516175] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.516481] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.516800] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.517104] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.517377] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.517688] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.517983] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.518257] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.518590] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.518909] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.519179] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.519449] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.545298] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.575233] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.609747] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48758.630453] elgato_gchd 1-2:1.0: START poll=349 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[48758.631225] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48759.004102] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48759.049838] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48759.094665] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48759.139449] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48759.184426] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[48766.799300] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123714 comm=v4l2-ctl

=== component: output sizes (480i)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9613312 bytes, ~11880 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~11880 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2613248 bytes, ~3229 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~3229 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[48767.425488] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123734 comm=v4l2-ctl
[48767.430006] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123737 comm=v4l2-ctl
[48767.437012] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123748 comm=bash
[48767.456653] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0x9576
[48767.456659] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[48767.456661] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=1
[48767.456665] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=1
[48768.533143] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48768.548267] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48768.548454] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48768.549905] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48768.550777] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=1
[48768.551363] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48768.554112] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[48768.554728] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.555141] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.555394] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.555647] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.555921] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.556185] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.556518] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.556849] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.557104] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.557347] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.557595] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.558171] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.558471] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.558924] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.559193] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.559432] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.581867] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.607440] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.633873] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.660821] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[48768.670246] elgato_gchd 1-2:1.0: START poll=435 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0152 ack=0
[48768.670503] elgato_gchd 1-2:1.0: START poll=436 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0152 ack=1
[48768.671094] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48769.042653] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[48769.042941] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48769.090994] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48769.135955] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48769.180325] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48769.225077] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[48777.021703] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123795 comm=v4l2-ctl
[48777.024911] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123798 comm=v4l2-ctl
[48777.035119] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123809 comm=bash
[48777.052409] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0x9576
[48777.052416] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[48777.052418] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=1
[48777.052423] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=1
[48778.133551] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48778.148992] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48778.149297] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48778.150543] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48778.151428] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=1
[48778.151855] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48778.155035] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48778.155669] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.156378] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.156783] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.157293] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.157640] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.157983] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.158260] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.158513] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.158798] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.159244] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.159621] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.160132] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.160545] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.161026] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.161410] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.161795] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.187751] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.214955] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.241100] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48778.254516] elgato_gchd 1-2:1.0: START poll=352 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48778.255216] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48778.785748] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[48778.785861] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48778.917939] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48779.147268] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48779.387702] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48779.513879] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[48787.118921] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123856 comm=v4l2-ctl

=== component: H.264 Level 3.1 (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
inactive
[PASS] inactive for 480i (no effect)
--- kernel messages
[48787.764406] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123875 comm=v4l2-ctl
[48787.771315] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123880 comm=v4l2-ctl

=== component: bitrate: CBR measured (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
capturing 12s
capture: 15437824 bytes, ~11959 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~11959 kbit/s, decode errors 1
[PASS] CBR 11250 kbit/s measured (11959 kbit/s)
--- kernel messages
[48788.428875] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123899 comm=v4l2-ctl
[48788.435575] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123906 comm=v4l2-ctl
[48788.438447] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123908 comm=v4l2-ctl
[48788.443350] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=123918 comm=bash
[48788.458299] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0x9576
[48788.458305] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[48788.458307] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=1
[48788.458311] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=1
[48789.618900] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48789.640040] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48789.640393] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48789.641823] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48789.642481] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=1
[48789.643107] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48789.646238] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48789.647330] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.647890] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.648435] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.648792] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.649250] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.649749] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.650256] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.650802] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.651320] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.651665] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.652068] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.652415] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.652794] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.653147] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.653522] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.653936] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.684368] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.718603] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.756990] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48789.762420] elgato_gchd 1-2:1.0: START poll=314 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48789.763020] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48790.137188] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48790.182946] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48790.227459] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48790.273017] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48790.317820] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 480p
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 60 Hz (NTSC) source's output to 480p. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 12951552 bytes, ~15843 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15843 kbit/s, decode errors 1
[PASS] stream 720x480 (60/1|60000/1001) progressive
frames/s and pictures/s (not repeats): 59.7 59.7
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 480 	Total width: 858 	Total height: 525 	Frame format: progressive 	Polarities: -vsync -hsync 	Pixelclock: 27000000 Hz (59.94 frames per second) 	Horizontal frontporch: 16 	Horizontal sync: 62 	Horizontal backporch: 60 	Vertical frontporch: 9 	Vertical sync: 6 	Vertical backporch: 30 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 2 	Flags: CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 480 lines, progressive
--- kernel messages
[48895.348499] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124432 comm=v4l2-ctl
[48895.358674] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124442 comm=bash
[48895.374015] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa150
[48895.374019] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[48895.374022] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[48895.374026] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[48896.424220] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48896.439812] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48896.440077] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48896.441432] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48896.442315] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[48896.442852] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48896.445715] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48896.446422] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.446688] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.446967] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.447243] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.447515] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.447785] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.448060] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.448338] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.448594] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.448873] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.449573] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.450108] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.450397] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.450688] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.450969] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.451243] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.475012] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.506158] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48896.512190] elgato_gchd 1-2:1.0: START poll=216 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48896.512613] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48896.825181] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48896.860064] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48896.894288] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48896.927952] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48896.961055] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[48905.003175] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124511 comm=v4l2-ctl

=== component: output sizes (480p)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9744384 bytes, ~11919 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~11919 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2613248 bytes, ~3229 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~3229 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[48905.648445] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124531 comm=v4l2-ctl
[48905.661223] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124534 comm=v4l2-ctl
[48905.669265] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124545 comm=bash
[48905.685859] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa153
[48905.685866] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[48905.685868] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[48905.685877] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[48906.776466] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48906.797195] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48906.797417] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48906.798684] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48906.799519] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[48906.800091] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48906.803181] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48906.804375] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.804785] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.805106] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.805399] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.805720] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.806043] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.806340] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.806679] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.807058] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.807345] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.807651] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.807964] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.808258] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.808556] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.808848] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.809184] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.834819] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48906.852633] elgato_gchd 1-2:1.0: START poll=157 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48906.853082] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48907.190722] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[48907.190831] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48907.239175] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48907.282329] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48907.329183] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48907.373185] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[48915.308873] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124592 comm=v4l2-ctl
[48915.311974] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124595 comm=v4l2-ctl
[48915.320263] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124606 comm=bash
[48915.339218] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa150
[48915.339223] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[48915.339226] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[48915.339230] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[48916.453033] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48916.468922] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48916.469157] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48916.470219] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48916.470747] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[48916.471327] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48916.474870] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48916.475565] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.475853] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.476134] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.476403] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.476694] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.477010] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.477286] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.477576] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.477908] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.478223] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.478510] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.478835] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.479176] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.479477] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.479805] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.480141] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.505322] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.533630] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48916.540999] elgato_gchd 1-2:1.0: START poll=221 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48916.541541] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48917.033535] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[48917.033796] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48917.144035] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48917.379691] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48917.505861] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48917.678637] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[48925.101376] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124651 comm=v4l2-ctl

=== component: H.264 Level 3.1 (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 480p
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16752640 bytes, ~15875 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15875 kbit/s, decode errors 0
[PASS] stream 720x480 (60/1|60000/1001) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15875 kbit/s)
frames/s 59.8, pictures/s (not repeats) 59.8
[PASS] level 3.1 1: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16809984 bytes, ~15867 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15867 kbit/s, decode errors 1
[PASS] stream 720x480 (60/1|60000/1001) progressive
$ c_level
30
[PASS] level 3.1 0: H.264 level 30
[PASS] level 3.1 0: CBR 15000 kbit/s measured (15867 kbit/s)
frames/s 59.8, pictures/s (not repeats) 59.8
[PASS] level 3.1 0: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
--- kernel messages
[48925.766136] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124670 comm=v4l2-ctl
[48925.775294] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124675 comm=v4l2-ctl
[48925.781712] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124681 comm=v4l2-ctl
[48925.786020] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124688 comm=v4l2-ctl
[48925.789021] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124691 comm=v4l2-ctl
[48925.795268] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124702 comm=bash
[48925.809487] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa150
[48925.809493] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[48925.809496] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[48925.809502] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[48926.933909] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48926.949902] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48926.950130] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48926.951359] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48926.951980] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[48926.952413] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48926.955883] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48926.956653] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.956972] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.957297] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.957650] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.957975] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.958269] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.958565] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.958866] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.959162] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.959447] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.959799] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.960108] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.960412] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.960710] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.961006] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.961292] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48926.985248] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48927.013015] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48927.022129] elgato_gchd 1-2:1.0: START poll=233 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48927.022561] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48927.334276] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48927.370114] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48927.403677] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48927.437461] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48927.471705] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[48937.468891] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124774 comm=v4l2-ctl
[48937.473437] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124780 comm=v4l2-ctl
[48937.476946] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124783 comm=v4l2-ctl
[48937.482519] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124795 comm=bash
[48937.496031] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa150
[48937.496036] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[48937.496039] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[48937.496043] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[48938.593612] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48938.609032] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48938.609237] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48938.610403] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48938.611027] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[48938.611492] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48938.614986] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48938.615735] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.616014] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.616287] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.616580] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.616858] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.617124] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.617387] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.617674] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.617955] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.618239] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.618512] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.618793] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.619079] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.619359] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.619656] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.619960] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.643418] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.670999] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48938.681144] elgato_gchd 1-2:1.0: START poll=237 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48938.681549] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48938.993644] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48939.029525] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48939.063719] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48939.097146] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48939.130205] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: bitrate: CBR measured (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 12s
capture: 20541440 bytes, ~15887 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15887 kbit/s, decode errors 1
[PASS] CBR 15000 kbit/s measured (15887 kbit/s)
--- kernel messages
[48950.130635] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124882 comm=v4l2-ctl
[48950.138257] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124888 comm=v4l2-ctl
[48950.141461] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124890 comm=v4l2-ctl
[48950.149629] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=124901 comm=bash
[48950.165040] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa153
[48950.165049] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[48950.165051] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[48950.165056] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[48951.393037] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[48951.409326] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[48951.409558] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[48951.410792] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[48951.411442] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[48951.411997] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[48951.415347] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48951.416496] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.416962] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.417254] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.417558] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.417909] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.418222] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.418535] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.418893] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.419211] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.419627] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.419983] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.420304] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.420644] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.420991] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.421306] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.421645] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.448047] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[48951.464681] elgato_gchd 1-2:1.0: START poll=158 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[48951.465104] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[48951.778847] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[48951.814301] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[48951.847815] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[48951.881830] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[48951.915476] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 720p60
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 60 Hz (NTSC) source's output to 720p60. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 22241280 bytes, ~27207 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27207 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
frames/s and pictures/s (not repeats): 59.7 59.7
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1280 	Active height: 720 	Total width: 1650 	Total height: 750 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (60.00 frames per second) 	Horizontal frontporch: 110 	Horizontal sync: 40 	Horizontal backporch: 220 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 20 	Standards: CTA-861 	CTA-861 VIC: 4 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 720 lines, progressive
--- kernel messages
[49012.562125] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125031 comm=v4l2-ctl
[49012.573230] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125041 comm=bash
[49012.596237] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[49012.596243] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[49012.596247] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[49012.596251] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[49013.660272] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49013.676465] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49013.676688] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49013.677947] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49013.678645] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[49013.679113] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49013.682399] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49013.683156] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.683460] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.683807] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.684113] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.684400] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.684707] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.685010] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.685326] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.685713] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.686034] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.686336] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.686626] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.686929] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.687232] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.687528] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.687832] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.720587] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49013.748625] elgato_gchd 1-2:1.0: START poll=182 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49013.749090] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49014.070135] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49014.089580] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49014.108748] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49014.129000] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49014.148327] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49022.809542] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125110 comm=v4l2-ctl

=== component: output sizes (720p60)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9678848 bytes, ~11961 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~11961 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2416640 bytes, ~2956 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 0
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~2956 kbit/s, decode errors 0
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[49023.455954] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125130 comm=v4l2-ctl
[49023.467278] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125133 comm=v4l2-ctl
[49023.476157] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125144 comm=bash
[49023.495395] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[49023.495402] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[49023.495405] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[49023.495409] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[49024.602507] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49024.621882] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49024.622245] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49024.623470] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49024.624518] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[49024.625086] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49024.627899] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49024.628751] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.629073] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.629382] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.629940] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.630281] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.630561] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.630904] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.631203] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.631523] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.631841] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.632160] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.632461] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.632761] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.633063] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.633346] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.633646] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.657988] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.687230] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49024.694492] elgato_gchd 1-2:1.0: START poll=224 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49024.695218] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49025.032354] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49025.032470] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49025.081096] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49025.124783] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49025.171194] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49025.215602] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49032.925743] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125191 comm=v4l2-ctl
[49032.929325] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125194 comm=v4l2-ctl
[49032.935455] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125205 comm=bash
[49032.958599] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[49032.958604] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[49032.958607] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[49032.958612] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[49033.979262] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49033.994272] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49033.994594] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49033.995884] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49033.996747] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[49033.997293] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49034.000175] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49034.000891] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.001176] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.001430] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.001898] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.002392] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.003102] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.003386] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.003679] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.003951] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.004243] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.004507] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.004778] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.005061] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.005343] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.005605] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.005906] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.030141] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.056214] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49034.066526] elgato_gchd 1-2:1.0: START poll=239 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49034.066970] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49034.562050] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49034.562100] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49034.676854] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49034.922522] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49035.172683] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49035.361827] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49042.702950] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125250 comm=v4l2-ctl

=== component: H.264 Level 3.1 (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 720p60
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16617472 bytes, ~15873 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~15873 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15873 kbit/s)
frames/s 59.9, pictures/s (not repeats) 59.9
[PASS] level 3.1 1: 60 pictures per second (the source's rate) (59.9 frames/s, 59.9 pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 10s
capture: 28782592 bytes, ~27276 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27276 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
$ c_level
40
[PASS] level 3.1 0: H.264 level 40
[PASS] level 3.1 0: CBR 26250 kbit/s measured (27276 kbit/s)
frames/s 59.8, pictures/s (not repeats) 59.8
[PASS] level 3.1 0: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
--- kernel messages
[49043.345402] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125269 comm=v4l2-ctl
[49043.352944] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125274 comm=v4l2-ctl
[49043.357143] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125280 comm=v4l2-ctl
[49043.360515] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125287 comm=v4l2-ctl
[49043.364051] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125290 comm=v4l2-ctl
[49043.370063] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125301 comm=bash
[49043.387028] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[49043.387034] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[49043.387036] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[49043.387041] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[49044.543439] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49044.561372] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49044.561603] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49044.562738] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49044.563319] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[49044.563901] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49044.567317] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49044.567994] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.568276] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.568550] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.568884] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.569181] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.569448] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.569745] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.570026] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.570301] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.570589] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.570868] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.571157] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.571453] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.571745] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.572023] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.572338] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.596929] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.625362] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49044.633630] elgato_gchd 1-2:1.0: START poll=230 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49044.634075] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49044.966508] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49044.999017] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49045.031544] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49045.069677] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49045.102915] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49055.809255] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125373 comm=v4l2-ctl
[49055.813455] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125379 comm=v4l2-ctl
[49055.817138] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125382 comm=v4l2-ctl
[49055.824252] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125393 comm=bash
[49055.841700] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[49055.841704] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[49055.841707] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[49055.841711] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[49056.992321] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49057.007562] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49057.007777] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49057.008908] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49057.009662] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[49057.010081] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49057.013521] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49057.014230] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.014533] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.014827] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.015133] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.015430] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.015728] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.016022] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.016305] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.016591] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.016863] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.017145] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.017431] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.017727] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.018017] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.018305] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.018577] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.044511] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.075538] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49057.079688] elgato_gchd 1-2:1.0: START poll=214 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49057.080111] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49057.401212] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49057.420368] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49057.440120] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49057.460288] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49057.479639] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: bitrate: CBR measured (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 12s
capture: 36110336 bytes, ~27398 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27398 kbit/s, decode errors 1
[PASS] CBR 26250 kbit/s measured (27398 kbit/s)
--- kernel messages
[49069.046220] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125482 comm=v4l2-ctl
[49069.050094] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125488 comm=v4l2-ctl
[49069.053026] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125490 comm=v4l2-ctl
[49069.058336] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125499 comm=bash
[49069.075863] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[49069.075868] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[49069.075872] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[49069.075876] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[49070.075378] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49070.091120] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49070.091325] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49070.092696] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49070.093309] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[49070.093967] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49070.097350] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49070.098172] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.098490] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.098808] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.099110] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.099414] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.099712] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.100011] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.100296] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.100584] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.100884] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.101164] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.101442] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.102305] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.103212] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.103724] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.104137] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.127855] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.156576] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49070.163390] elgato_gchd 1-2:1.0: START poll=223 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49070.163818] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49070.484826] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49070.504528] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49070.523658] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49070.543940] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49070.563122] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 1080i
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 60 Hz (NTSC) source's output to 1080i. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (1080i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 9486336 bytes, ~12394 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=tt r_frame_rate=60000/1001  ~12394 kbit/s, decode errors 1
[PASS] stream 1920x1080 (60000/1001|30000/1001) tt
frames/s and pictures/s (not repeats): 59.5 55.3
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1920 	Active height: 1080 	Total width: 2200 	Total height: 1125 	Frame format: interlaced 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (60.00 fields per second) 	Horizontal frontporch: 88 	Horizontal sync: 44 	Horizontal backporch: 148 	Field 1: 	Vertical frontporch: 2 	Vertical sync: 5 	Vertical backporch: 15 	Field 2: 	Vertical frontporch: 2 	Vertical sync: 5 	Vertical backporch: 16 	Standards: CTA-861 	CTA-861 VIC: 5 	Flags: framerate can be reduced by 1/1.001, half-line, CE-video, has CTA-861 VIC 
[PASS] DV timings: 1080 lines, interlaced
--- kernel messages
[49137.084552] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125635 comm=v4l2-ctl
[49137.092047] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125645 comm=bash
[49137.113365] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[49137.113371] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[49137.113374] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49137.113380] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49138.225882] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49138.241073] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49138.241286] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49138.242741] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49138.243812] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49138.244364] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49138.247480] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49138.248209] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.248502] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.248789] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.249083] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.249367] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.249659] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.250032] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.250643] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.250949] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.251292] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.251621] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.251914] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.252219] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.252514] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.252810] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.253106] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.278337] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.308715] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.338993] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49138.363367] elgato_gchd 1-2:1.0: START poll=385 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49138.364042] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49138.796086] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49138.838697] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49138.889519] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49138.934597] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49138.979465] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49146.813637] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125714 comm=v4l2-ctl

=== component: output sizes (1080i)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 1280x720 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=1280,height=720,pixelformat=MPEG
capturing 8s
capture: 12296192 bytes, ~15850 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~15850 kbit/s, decode errors 1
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
capture: 9420800 bytes, ~11888 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~11888 kbit/s, decode errors 1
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
capture: 2289664 bytes, ~2951 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~2951 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[49147.469579] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125734 comm=v4l2-ctl
[49147.480888] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125737 comm=v4l2-ctl
[49147.488685] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125748 comm=bash
[49147.508378] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[49147.508389] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[49147.508394] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49147.508402] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49148.733469] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49148.752429] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49148.752699] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49148.753603] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49148.754106] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49148.754573] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49148.758368] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49148.759125] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.759429] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.759753] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.760063] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.760375] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.760729] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.761030] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.761322] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.761629] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.761913] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.762205] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.762520] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.762809] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.763096] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.763384] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.763691] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.793569] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.822028] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.851482] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49148.874560] elgato_gchd 1-2:1.0: START poll=384 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49148.874963] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49149.260067] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49149.292777] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49149.325009] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49149.363324] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49149.397068] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49157.332113] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125794 comm=v4l2-ctl
[49157.336624] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125797 comm=v4l2-ctl
[49157.344354] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125808 comm=bash
[49157.368799] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[49157.368807] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[49157.368812] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49157.368819] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49158.546550] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49158.563024] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49158.563332] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49158.564661] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49158.565194] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49158.565826] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49158.569021] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49158.569798] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.570146] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.570782] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.571341] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.571848] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.572210] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.572931] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.573413] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.573928] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.574403] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.574826] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.575200] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.575572] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.575951] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.576326] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.576700] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.604078] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.638946] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.671444] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49158.685554] elgato_gchd 1-2:1.0: START poll=349 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49158.686027] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49159.057382] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49159.057508] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49159.104898] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49159.148423] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49159.195616] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49159.239101] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49166.938104] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125854 comm=v4l2-ctl
[49166.941345] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125857 comm=v4l2-ctl
[49166.949859] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125868 comm=bash
[49166.969388] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[49166.969394] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[49166.969396] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49166.969401] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49168.263090] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49168.278561] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49168.278761] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49168.280079] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49168.280776] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49168.281172] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49168.284528] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49168.285327] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.286094] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.286777] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.287050] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.287332] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.287832] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.288107] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.288395] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.288688] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.289000] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.289313] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.289608] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.289902] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.290174] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.290461] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.290770] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.314180] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.346969] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.374367] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49168.400797] elgato_gchd 1-2:1.0: START poll=395 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49168.401189] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49168.930920] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49168.931184] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49169.050001] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49169.291787] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49169.540502] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49169.728445] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49176.851314] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125913 comm=v4l2-ctl

=== component: H.264 Level 3.1 (1080i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
inactive
[PASS] inactive for 1080i (no effect)
--- kernel messages
[49177.510015] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125932 comm=v4l2-ctl
[49177.516691] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125937 comm=v4l2-ctl

=== component: bitrate: CBR measured (1080i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 12s
capture: 40038400 bytes, ~31218 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=tt r_frame_rate=60000/1001  ~31218 kbit/s, decode errors 1
[PASS] CBR 30000 kbit/s measured (31218 kbit/s)
--- kernel messages
[49178.161918] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125956 comm=v4l2-ctl
[49178.166872] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125963 comm=v4l2-ctl
[49178.170235] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125965 comm=v4l2-ctl
[49178.176157] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=125975 comm=bash
[49178.200706] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[49178.200712] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[49178.200715] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49178.200720] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49179.361586] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49179.377227] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49179.377601] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49179.378782] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49179.379555] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[49179.380076] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49179.383191] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49179.383941] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.384228] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.384515] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.384835] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.385141] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.385512] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.385839] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.386136] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.386528] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.386857] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.387132] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.387436] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.387761] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.388052] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.388344] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.388647] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.413795] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.448344] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.486628] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49179.499368] elgato_gchd 1-2:1.0: START poll=342 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49179.499823] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49179.907658] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49179.925169] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49179.941896] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49179.959303] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49179.975854] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 1080p60
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 60 Hz (NTSC) source's output to 1080p60. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 25120768 bytes, ~31046 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~31046 kbit/s, decode errors 1
[PASS] stream 1920x1080 (30/1|30000/1001) progressive
frames/s and pictures/s (not repeats): 29.7 29.7
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1920 	Active height: 1080 	Total width: 2200 	Total height: 1125 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (30.00 frames per second) 	Horizontal frontporch: 88 	Horizontal sync: 44 	Horizontal backporch: 148 	Vertical frontporch: 4 	Vertical sync: 5 	Vertical backporch: 36 	Standards: CTA-861 	CTA-861 VIC: 34 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 1080 lines, progressive
--- kernel messages
[49257.604775] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126102 comm=v4l2-ctl
[49257.614025] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126112 comm=bash
[49257.629814] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf4
[49257.629819] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[49257.629821] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49257.629826] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49258.644022] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49258.659016] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49258.659253] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49258.660907] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49258.661650] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49258.662211] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49258.664924] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49258.665638] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.665873] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.666118] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.666346] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.666832] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.667069] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.667300] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.667889] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.668133] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.668417] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.668873] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.669125] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.669378] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.669824] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.670072] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.670323] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.691051] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.716929] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49258.731253] elgato_gchd 1-2:1.0: START poll=255 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49258.731768] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49259.160847] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49259.177239] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49259.194305] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49259.211301] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49259.227939] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49268.226864] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126180 comm=v4l2-ctl

=== component: output sizes (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1920x1080
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 1280x720 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=1280,height=720,pixelformat=MPEG
capturing 8s
capture: 12623872 bytes, ~15764 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~15764 kbit/s, decode errors 1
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
capture: 9613312 bytes, ~11880 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~11880 kbit/s, decode errors 1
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
capture: 2289664 bytes, ~2829 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~2829 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[49268.889267] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126200 comm=v4l2-ctl
[49268.897199] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126203 comm=v4l2-ctl
[49268.904052] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126214 comm=bash
[49268.923734] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf5
[49268.923742] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[49268.923747] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49268.923753] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49270.032720] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49270.052427] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49270.052791] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49270.054050] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49270.054710] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49270.055568] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49270.058535] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49270.059270] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.059773] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.060080] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.060378] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.060904] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.061206] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.061527] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.061833] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.062145] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.062579] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.062895] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.063854] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.064149] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.064573] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.064867] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.065152] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.092953] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.123147] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49270.124577] elgato_gchd 1-2:1.0: START poll=204 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49270.125133] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49270.527727] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49270.560499] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49270.593053] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49270.630283] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49270.664138] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49278.747575] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126260 comm=v4l2-ctl
[49278.750765] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126263 comm=v4l2-ctl
[49278.758023] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126274 comm=bash
[49278.776140] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf4
[49278.776171] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[49278.776174] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49278.776184] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49279.881273] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49279.896674] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49279.896904] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49279.898299] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49279.898973] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49279.899441] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49279.902648] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49279.903342] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.903814] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.904109] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.904388] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.904861] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.905162] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.905606] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.905888] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.906159] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.906680] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.906976] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.907232] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.907710] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.907973] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.908262] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.908800] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.932318] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.960105] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49279.968860] elgato_gchd 1-2:1.0: START poll=232 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49279.969287] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49280.358547] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49280.358701] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49280.407105] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49280.450194] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49280.495838] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49280.540682] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49288.290056] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126320 comm=v4l2-ctl
[49288.293269] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126323 comm=v4l2-ctl
[49288.299327] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126334 comm=bash
[49288.317863] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf5
[49288.317869] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[49288.317877] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49288.317882] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49289.473686] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49289.492200] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49289.492702] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49289.493976] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49289.495014] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49289.495779] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49289.498161] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49289.499279] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.499665] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.499990] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.500309] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.500885] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.501311] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.501753] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.502069] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.502385] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.502731] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.503066] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.503437] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.503861] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.504259] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.504883] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.505365] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.534150] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.563658] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49289.564434] elgato_gchd 1-2:1.0: START poll=203 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49289.564836] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49290.113368] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49290.113505] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49290.243682] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49290.478610] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49290.729839] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49290.976870] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49298.429812] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126379 comm=v4l2-ctl

=== component: H.264 Level 3.1 (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
inactive
[PASS] inactive for 1080p60 (no effect)
--- kernel messages
[49299.065148] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126398 comm=v4l2-ctl
[49299.069807] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126403 comm=v4l2-ctl

=== component: bitrate: CBR measured (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 12s
capture: 40275968 bytes, ~31150 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~31150 kbit/s, decode errors 1
[PASS] CBR 30000 kbit/s measured (31150 kbit/s)
--- kernel messages
[49299.716212] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126422 comm=v4l2-ctl
[49299.722694] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126429 comm=v4l2-ctl
[49299.725488] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126431 comm=v4l2-ctl
[49299.731758] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126441 comm=bash
[49299.750752] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf5
[49299.750758] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[49299.750761] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49299.750766] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49300.873982] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49300.889556] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49300.889792] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49300.891078] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49300.892047] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[49300.892554] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49300.895517] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49300.896171] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.896460] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.896739] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.897258] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.897864] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.898129] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.898427] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.898733] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.899011] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.899301] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.899628] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.899918] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.900178] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.900467] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.900777] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.901093] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.926667] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.955425] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49300.962058] elgato_gchd 1-2:1.0: START poll=221 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49300.962642] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49301.392333] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49301.409291] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49301.426463] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49301.443410] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49301.460044] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 576i
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. The 60 Hz (NTSC) modes are done. Connect the 50 Hz (PAL) source to the Elgato's Component input (or switch the same source to 50 Hz) and set its output to 576i. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 9289728 bytes, ~11948 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11948 kbit/s, decode errors 0
[PASS] stream 720x576 (50/1|25/1) tt
frames/s and pictures/s (not repeats): 49.8 49.8
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 576 	Total width: 864 	Total height: 625 	Frame format: interlaced 	Polarities: -vsync -hsync 	Pixelclock: 13500000 Hz (50.00 fields per second) 	Horizontal frontporch: 12 	Horizontal sync: 63 	Horizontal backporch: 69 	Field 1: 	Vertical frontporch: 2 	Vertical sync: 3 	Vertical backporch: 19 	Field 2: 	Vertical frontporch: 2 	Vertical sync: 3 	Vertical backporch: 20 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 21 	Flags: half-line, CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 576 lines, interlaced
--- kernel messages
[49520.635547] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126579 comm=v4l2-ctl
[49520.644782] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126589 comm=bash
[49520.659379] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[49520.659384] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[49520.659386] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[49520.659391] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[49521.893803] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49521.909680] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49521.910040] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49521.911271] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49521.912069] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[49521.913291] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49521.915789] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49521.916608] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.916896] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.917175] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.917481] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.917788] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.918074] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.918373] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.918656] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.918938] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.919222] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.919535] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.919818] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.920109] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.920410] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.920720] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.920996] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.944874] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.971463] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49521.998386] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49522.026788] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49522.054046] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49522.055128] elgato_gchd 1-2:1.0: START poll=504 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49522.055532] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49522.452622] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49522.498576] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49522.544340] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49522.589033] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49522.635301] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49529.977821] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126660 comm=v4l2-ctl

=== component: output sizes (576i)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x576
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9420800 bytes, ~11925 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~11925 kbit/s, decode errors 1
[PASS] stream 640x480 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x576
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 1503232 bytes, ~1977 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~1977 kbit/s, decode errors 1
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[49530.626830] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126680 comm=v4l2-ctl
[49530.634765] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126683 comm=v4l2-ctl
[49530.643553] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126694 comm=bash
[49530.665308] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0x9ab9
[49530.665313] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[49530.665316] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[49530.665320] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[49531.810784] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49531.826831] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49531.827050] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49531.828177] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49531.828800] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[49531.829317] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49531.832977] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49531.833702] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.833981] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.834255] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.834588] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.834889] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.835166] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.835447] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.835764] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.836042] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.836327] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.836627] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.836928] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.837267] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.837590] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.837884] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.838167] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.862446] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.891320] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.920429] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.950970] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49531.952397] elgato_gchd 1-2:1.0: START poll=405 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49531.952815] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49532.345960] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49532.346105] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49532.393607] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49532.438584] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49532.483482] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49532.528229] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49540.041723] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126740 comm=v4l2-ctl
[49540.046127] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126743 comm=v4l2-ctl
[49540.056215] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126755 comm=bash
[49540.073224] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[49540.073230] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[49540.073233] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[49540.073242] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[49541.284268] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49541.299437] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49541.299662] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49541.300847] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49541.301390] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[49541.301784] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49541.305381] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49541.306093] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.306414] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.306687] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.306959] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.307215] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.307503] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.307787] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.308072] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.308381] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.308662] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.308935] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.309214] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.309499] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.309791] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.310060] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.310345] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.342266] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.376111] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.405758] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49541.425053] elgato_gchd 1-2:1.0: START poll=364 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49541.425492] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49542.033267] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49542.033471] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49542.279659] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49542.572204] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49542.817289] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49543.080699] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49549.888794] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126808 comm=v4l2-ctl

=== component: H.264 Level 3.1 (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
inactive
[PASS] inactive for 576i (no effect)
--- kernel messages
[49550.540171] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126827 comm=v4l2-ctl
[49550.547691] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126832 comm=v4l2-ctl

=== component: bitrate: CBR measured (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
capturing 12s
capture: 15372288 bytes, ~11939 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11939 kbit/s, decode errors 1
[PASS] CBR 11250 kbit/s measured (11939 kbit/s)
--- kernel messages
[49551.204754] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126851 comm=v4l2-ctl
[49551.212421] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126858 comm=v4l2-ctl
[49551.215963] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126860 comm=v4l2-ctl
[49551.222432] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126870 comm=bash
[49551.237492] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9abe
[49551.237498] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[49551.237501] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[49551.237506] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[49552.426651] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49552.441968] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49552.442187] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49552.443465] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49552.443989] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[49552.444475] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49552.447916] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49552.448627] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.448907] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.449193] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.449485] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.449784] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.450073] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.450345] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.450625] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.450910] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.451196] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.451477] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.451747] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.452033] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.452319] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.452588] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.452904] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.476351] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.504537] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.531629] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.559099] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.586451] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49552.587313] elgato_gchd 1-2:1.0: START poll=503 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49552.587728] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49552.986498] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49553.031702] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49553.077116] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49553.121872] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49553.167297] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 576p
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 50 Hz (PAL) source's output to 576p. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 12886016 bytes, ~15811 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15811 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
frames/s and pictures/s (not repeats): 49.8 49.8
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 576 	Total width: 864 	Total height: 625 	Frame format: progressive 	Polarities: -vsync -hsync 	Pixelclock: 27000000 Hz (50.00 frames per second) 	Horizontal frontporch: 12 	Horizontal sync: 64 	Horizontal backporch: 68 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 39 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 17 	Flags: CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 576 lines, progressive
--- kernel messages
[49627.361388] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=126996 comm=v4l2-ctl
[49627.372720] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127006 comm=bash
[49627.389527] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[49627.389532] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49627.389534] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49627.389539] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49628.455091] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49628.476028] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49628.476469] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49628.477857] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49628.478460] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49628.479022] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49628.482170] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49628.483553] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.484036] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.484484] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.484875] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.485372] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.485759] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.486126] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.486815] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.487169] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.487651] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.488028] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.488720] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.489078] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.489509] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.489872] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.490358] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.524453] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.554974] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49628.561739] elgato_gchd 1-2:1.0: START poll=222 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49628.562677] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49628.889968] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49628.924313] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49628.958339] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49628.991405] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49629.025269] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49636.894550] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127075 comm=v4l2-ctl

=== component: output sizes (576p)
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
capture: 1503232 bytes, ~1879 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~1879 kbit/s, decode errors 0
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[49637.561369] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127095 comm=v4l2-ctl
[49637.566420] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127098 comm=v4l2-ctl
[49637.573382] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127109 comm=bash
[49637.592288] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49637.592293] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49637.592296] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49637.592301] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49638.693033] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49638.713351] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49638.714164] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49638.715351] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49638.716109] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49638.717021] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49638.719456] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49638.720330] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.720672] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.721004] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.721525] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.721830] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.722140] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.722958] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.723280] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.723601] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.723955] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.724478] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.724794] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.725076] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.725689] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.725996] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.726326] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.755376] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.788571] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49638.798967] elgato_gchd 1-2:1.0: START poll=236 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49638.799441] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49639.152357] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49639.152507] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49639.200389] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49639.244939] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49639.290651] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49639.334688] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49646.993283] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127155 comm=v4l2-ctl
[49646.997097] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127158 comm=v4l2-ctl
[49647.005429] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127169 comm=bash
[49647.024980] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49647.024984] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49647.024987] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49647.024991] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49648.178219] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49648.196842] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49648.197224] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49648.198727] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49648.199167] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49648.199742] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49648.202880] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49648.203851] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.204170] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.204546] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.204874] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.205204] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.205594] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.205933] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.206408] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.207160] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.207716] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.208043] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.208396] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.208724] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.209050] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.209384] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.209712] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.238189] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.274025] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49648.282311] elgato_gchd 1-2:1.0: START poll=224 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49648.282826] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49648.851824] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[49648.851995] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49649.230432] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49649.554490] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49649.793438] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49650.034712] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49656.795669] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127214 comm=v4l2-ctl

=== component: H.264 Level 3.1 (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ c_l31_inactive
active
[PASS] active for 576p
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1
[PASS] level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16748544 bytes, ~15875 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15875 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
$ c_level
31
[PASS] level 3.1 1: H.264 level 31
[PASS] level 3.1 1: CBR 15000 kbit/s measured (15875 kbit/s)
frames/s 49.8, pictures/s (not repeats) 49.8
[PASS] level 3.1 1: 50 pictures per second (the source's rate) (49.8 frames/s, 49.8 pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=0
[PASS] level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16355328 bytes, ~15802 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15802 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
$ c_level
30
[PASS] level 3.1 0: H.264 level 30
[PASS] level 3.1 0: CBR 15000 kbit/s measured (15802 kbit/s)
frames/s 49.8, pictures/s (not repeats) 49.8
[PASS] level 3.1 0: 50 pictures per second (the source's rate) (49.8 frames/s, 49.8 pictures/s)
--- kernel messages
[49657.505640] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127233 comm=v4l2-ctl
[49657.510522] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127237 comm=v4l2-ctl
[49657.514882] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127244 comm=v4l2-ctl
[49657.519336] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127251 comm=v4l2-ctl
[49657.523476] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127254 comm=v4l2-ctl
[49657.529758] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127265 comm=bash
[49657.547547] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[49657.547553] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49657.547556] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49657.547564] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49658.654716] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49658.670677] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49658.670895] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49658.672034] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49658.672711] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49658.673195] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49658.676670] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49658.677444] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.678226] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.678546] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.678861] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.679138] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.679458] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.679792] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.680082] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.680405] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.680705] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.681008] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.681324] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.681638] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.681920] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.682230] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.682561] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.707723] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.735874] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49658.756163] elgato_gchd 1-2:1.0: START poll=274 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49658.756596] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49659.082814] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49659.117738] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49659.151355] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49659.185831] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49659.219877] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49669.180677] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127337 comm=v4l2-ctl
[49669.192224] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127344 comm=v4l2-ctl
[49669.196121] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127348 comm=v4l2-ctl
[49669.203615] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127359 comm=bash
[49669.219528] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49669.219534] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49669.219536] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49669.219540] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49670.497727] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49670.515180] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49670.515504] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49670.516430] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49670.516886] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49670.517374] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49670.521270] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49670.522178] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.522537] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.522916] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.523324] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.523708] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.524077] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.524454] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.524821] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.525209] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.525612] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.526021] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.526418] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.526793] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.527147] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.527504] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.527830] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.554391] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.585824] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49670.600644] elgato_gchd 1-2:1.0: START poll=244 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49670.601069] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49670.928223] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49670.964268] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49670.997991] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49671.031786] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49671.064519] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: bitrate: CBR measured (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 12s
capture: 20541440 bytes, ~15801 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15801 kbit/s, decode errors 1
[PASS] CBR 15000 kbit/s measured (15801 kbit/s)
--- kernel messages
[49681.634486] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127445 comm=v4l2-ctl
[49681.641332] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127451 comm=v4l2-ctl
[49681.644447] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127453 comm=v4l2-ctl
[49681.652049] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127464 comm=bash
[49681.670041] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49681.670046] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49681.670049] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49681.670053] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49682.857716] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49682.873229] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49682.873453] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49682.874877] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49682.875807] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49682.876287] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49682.879193] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49682.879939] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.880226] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.880523] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.880807] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.881083] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.881412] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.881733] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.882030] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.882323] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.882620] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.882896] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.883177] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.883453] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.883747] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.884015] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.884292] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.907792] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.935759] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49682.958541] elgato_gchd 1-2:1.0: START poll=284 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49682.958977] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49683.286030] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49683.321512] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49683.355500] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49683.389395] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49683.422410] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: picture settings measured
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 10465280 bytes, ~15856 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15856 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 101.4 27.2 298.9 57.8 167.4
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 101.4, saturation 27.2, hue 298.9, Y 10-90% 57.8-167.4
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=100
capturing 7s
capture: 10727424 bytes, ~15775 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15775 kbit/s, decode errors 1
picture brightness=100: 240.2 26.2 297.8 227.5 254.0
  picture brightness=100: Y 240.2, saturation 26.2, hue 297.8, Y 10-90% 227.5-254.0
[PASS] brightness +100: brighter (Y 101.4 -> 240.2)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=-100
capturing 7s
capture: 10924032 bytes, ~15718 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15718 kbit/s, decode errors 1
picture brightness=-100: 3.0 27.2 298.8 1.0 10.5
  picture brightness=-100: Y 3.0, saturation 27.2, hue 298.8, Y 10-90% 1.0-10.5
[PASS] brightness -100: darker (Y 101.4 -> 3.0)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,saturation=-100
capturing 7s
capture: 10989568 bytes, ~15812 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15812 kbit/s, decode errors 1
picture brightness=0,saturation=-100: 107.2 0.0 0.0 69.5 168.9
  picture brightness=0,saturation=-100: Y 107.2, saturation 0.0, hue 0.0, Y 10-90% 69.5-168.9
[PASS] saturation -100: no color (saturation 27.2 -> 0.0)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=100
capturing 7s
capture: 10727424 bytes, ~15892 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15892 kbit/s, decode errors 1
picture saturation=100: 101.4 53.0 298.6 57.8 167.3
  picture saturation=100: Y 101.4, saturation 53.0, hue 298.6, Y 10-90% 57.8-167.3
[PASS] saturation +100: more color (saturation 27.2 -> 53.0)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0,contrast=100
capturing 7s
capture: 10792960 bytes, ~15871 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15871 kbit/s, decode errors 1
picture saturation=0,contrast=100: 183.1 26.2 297.8 122.2 254.0
  picture saturation=0,contrast=100: Y 183.1, saturation 26.2, hue 297.8, Y 10-90% 122.2-254.0
[PASS] contrast +100: levels further from black (bright picture, the top clipped) (10% 57.8 -> 122.2, 90% 167.4 -> 254.0)
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=-100
capturing 7s
capture: 10727424 bytes, ~15775 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15775 kbit/s, decode errors 0
picture contrast=-100: 16.0 27.0 298.9 16.0 16.0
  picture contrast=-100: Y 16.0, saturation 27.0, hue 298.9, Y 10-90% 16.0-16.0
[PASS] contrast -100: narrower luma spread (spread 109.6 -> 0)
$ sh -c v4l2-ctl -d /dev/elgato-gchd -l | grep -E '^ *hue ' | grep -v inactive
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=slider
[PASS] hue control active
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=0,hue=90
capturing 7s
capture: 10858496 bytes, ~15851 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15851 kbit/s, decode errors 1
picture contrast=0,hue=90: 106.6 25.9 328.7 69.1 168.2
  picture contrast=0,hue=90: Y 106.6, saturation 25.9, hue 328.7, Y 10-90% 69.1-168.2
[PASS] hue +90: colors shifted (hue 298.9 -> 328.7)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=-90
capturing 7s
capture: 10727424 bytes, ~15892 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15892 kbit/s, decode errors 1
picture hue=-90: 102.4 27.6 268.2 58.2 168.5
  picture hue=-90: Y 102.4, saturation 27.6, hue 268.2, Y 10-90% 58.2-168.5
[PASS] hue -90: colors shifted (hue 298.9 -> 268.2)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=0
capturing 10s
during capture: v4l2-ctl -d /dev/elgato-gchd -c saturation=-100
capture: 16748544 bytes, ~15800 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15800 kbit/s, decode errors 1
$ kcount encoder restart
0
[PASS] no encoder restart for a picture change
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0
--- kernel messages
[49696.338044] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127517 comm=v4l2-ctl
[49696.345947] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127520 comm=v4l2-ctl
[49696.352477] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127530 comm=bash
[49696.367475] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49696.367481] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49696.367485] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49696.367490] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49697.645357] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49697.660343] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49697.660587] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49697.662086] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49697.662898] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49697.663287] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49697.666254] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49697.666905] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.667168] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.667436] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.667696] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.667982] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.668355] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.668898] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.669187] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.669501] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.669850] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.670159] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.670460] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.670760] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.671040] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.671335] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.671640] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.696838] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.726837] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49697.745643] elgato_gchd 1-2:1.0: START poll=264 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49697.746065] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49698.073805] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49698.109418] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49698.142507] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49698.176149] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49698.209985] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49705.603713] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127614 comm=v4l2-ctl
[49705.608937] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127623 comm=bash
[49705.628289] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49705.628294] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49705.628297] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49705.628301] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49706.750347] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49706.768421] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49706.768786] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49706.770244] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49706.771046] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49706.772155] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49706.774635] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49706.775526] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.775881] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.776400] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.776748] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.777128] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.777478] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.778027] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.778684] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.779010] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.779495] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.779823] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.780146] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.780499] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.780869] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.781281] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.781617] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.806045] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.833952] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49706.854039] elgato_gchd 1-2:1.0: START poll=266 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49706.854652] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49707.181242] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49707.215941] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49707.250188] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49707.283369] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49707.318350] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49714.605581] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127697 comm=v4l2-ctl
[49714.610767] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127706 comm=bash
[49714.626446] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49714.626452] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49714.626455] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49714.626461] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49715.649788] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49715.664506] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49715.664688] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49715.666059] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49715.666700] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49715.667146] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49715.670390] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49715.671011] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.671371] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.671764] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.672182] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.672435] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.672674] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.672936] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.673230] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.673528] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.673791] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.674058] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.674315] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.674566] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.674821] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.675093] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.675363] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.697336] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.723431] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49715.749937] elgato_gchd 1-2:1.0: START poll=289 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49715.750332] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49716.077537] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49716.111727] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49716.145581] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49716.179573] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49716.213264] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49723.444592] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127780 comm=v4l2-ctl
[49723.450073] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127789 comm=bash
[49723.465592] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49723.465596] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49723.465599] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49723.465603] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49724.493234] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49724.507840] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49724.508035] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49724.509831] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49724.510406] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49724.510967] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49724.513747] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49724.514462] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.514726] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.514979] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.515294] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.515794] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.516084] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.516366] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.516635] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.516893] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.517381] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.517713] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.517983] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.518289] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.518551] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.518834] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.519087] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.541682] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.568171] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49724.593343] elgato_gchd 1-2:1.0: START poll=289 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49724.593773] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49724.921090] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49724.955331] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49724.988106] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49725.022823] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49725.056046] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49732.402302] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127867 comm=v4l2-ctl
[49732.409169] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127876 comm=bash
[49732.431631] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49732.431637] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49732.431640] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49732.431649] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49733.570290] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49733.585923] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49733.586162] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49733.587437] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49733.588236] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49733.588839] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49733.591865] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49733.592587] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.592871] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.593161] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.594066] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.594822] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.595254] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.595594] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.595939] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.596230] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.596527] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.596851] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.597161] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.597539] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.597998] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.598457] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.599002] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.625116] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.655706] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49733.671261] elgato_gchd 1-2:1.0: START poll=257 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49733.671666] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49733.999831] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49734.035374] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49734.069566] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49734.103235] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49734.136423] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49741.761159] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127951 comm=v4l2-ctl
[49741.768397] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=127960 comm=bash
[49741.783968] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[49741.783974] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49741.783977] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49741.783987] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49742.902543] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49742.917530] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49742.917727] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49742.919148] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49742.919832] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49742.920300] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49742.923471] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49742.924163] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.924422] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.924684] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.924958] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.925234] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.925491] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.925765] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.926040] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.926311] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.926588] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.926856] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.927127] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.927411] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.927711] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.927995] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.928263] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.951366] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49742.982265] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49743.003011] elgato_gchd 1-2:1.0: START poll=269 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49743.003479] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49743.331922] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49743.366960] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49743.400903] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49743.434937] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49743.467884] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49751.071419] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128042 comm=v4l2-ctl
[49751.078262] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128051 comm=bash
[49751.091801] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[49751.091806] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49751.091809] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49751.091813] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49752.226724] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49752.242112] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49752.242419] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49752.243630] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49752.244688] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49752.245121] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49752.248234] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49752.248959] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.249438] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.249705] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.249988] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.250475] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.250769] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.251032] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.251325] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.251628] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.251925] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.252398] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.252702] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.252989] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.253474] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.253772] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.254034] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.277750] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.307528] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49752.327686] elgato_gchd 1-2:1.0: START poll=267 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49752.328091] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49752.655301] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49752.689490] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49752.722817] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49752.756167] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49752.790467] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49759.879178] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128128 comm=v4l2-ctl
[49759.883356] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128133 comm=v4l2-ctl
[49759.889036] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128142 comm=bash
[49759.911460] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49759.911466] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49759.911469] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49759.911474] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49760.988687] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49761.003736] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49761.003939] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49761.005337] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49761.006281] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49761.006906] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49761.009672] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49761.010359] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.010638] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.010928] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.011235] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.011505] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.011840] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.012106] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.012382] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.012636] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.012916] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.013212] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.013482] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.013793] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.014059] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.014336] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.014631] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.037857] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.064732] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49761.089050] elgato_gchd 1-2:1.0: START poll=290 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49761.089487] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49761.416723] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49761.452446] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49761.485764] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49761.519422] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49761.553023] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49769.032161] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128215 comm=v4l2-ctl
[49769.047224] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128226 comm=bash
[49769.060747] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49769.060752] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49769.060754] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49769.060759] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49770.206437] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49770.221918] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49770.222138] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49770.223689] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49770.224386] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49770.224808] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49770.227920] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49770.228614] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.228902] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.229194] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.229464] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.229816] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.230082] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.230368] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.230641] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.230903] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.231176] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.231480] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.231766] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.232099] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.232409] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.232707] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.232988] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.259190] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.286310] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49770.307315] elgato_gchd 1-2:1.0: START poll=277 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49770.307720] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49770.634357] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49770.669351] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49770.702432] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49770.736538] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49770.768893] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49778.258417] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128297 comm=v4l2-ctl
[49778.579190] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128313 comm=bash
[49778.595375] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49778.595381] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49778.595384] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49778.595388] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49779.680166] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49779.695710] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49779.695922] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49779.697080] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49779.697847] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49779.698323] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49779.701613] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49779.702334] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.702629] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.702900] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.703164] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.703430] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.703696] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.703952] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.704245] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.704525] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.704780] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.705056] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.705339] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.705605] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.705874] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.706174] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.706464] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.729774] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.759648] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49779.781072] elgato_gchd 1-2:1.0: START poll=249 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49779.781507] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49780.108505] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49780.142629] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49780.176244] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49780.210304] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49780.243731] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49782.586772] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128316 comm=v4l2-ctl
[49790.588264] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128362 comm=v4l2-ctl

=== component: bitrate: VBR, limits, per output size, change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16875520 bytes, ~15771 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15771 kbit/s, decode errors 1
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=8000000
capturing 10s
capture: 5230592 bytes, ~5005 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~5005 kbit/s, decode errors 1
[PASS] VBR at the lowest: lower than CBR at the highest (VBR 5005, CBR 15771 kbit/s)
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
$ v video_bitrate
15000000
[PASS] above the highest: refused or limited
$ v video_bitrate
15000000
[PASS] below the lowest: refused or limited
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=8000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=14000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
$ v video_bitrate
8000000
[PASS] 480x360 kept its bitrate
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v video_bitrate
14000000
[PASS] source size kept its bitrate
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=15000000
capturing 14s
during capture: v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=13000000
capture: 21000192 bytes, ~21212 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 7
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~21212 kbit/s, decode errors 7
$ v video_bitrate
13000000
[PASS] bitrate changed while capturing
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128557 comm=bash
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=265 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128560 comm=v4l2-ctl
elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=236 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: component output now 0
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=122 bytes=7995392 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128598 comm=v4l2-ctl
[PASS] encoder restarted for it
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=15000000
--- kernel messages
[49791.247300] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128381 comm=v4l2-ctl
[49791.251422] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128386 comm=v4l2-ctl
[49791.255142] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128391 comm=v4l2-ctl
[49791.261372] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128401 comm=bash
[49791.276571] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49791.276579] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49791.276582] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49791.276588] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49792.319361] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49792.334214] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49792.334420] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49792.336235] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49792.336970] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49792.337596] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49792.340350] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49792.341038] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.341480] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.341810] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.342072] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.342353] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.342622] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.342905] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.343190] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.343481] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.343763] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.344041] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.344327] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.344626] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.344974] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.345254] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.345532] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.370510] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.396579] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49792.399606] elgato_gchd 1-2:1.0: START poll=212 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49792.399997] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49792.726548] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49792.762282] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49792.795425] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49792.829657] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49792.862228] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49802.839803] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128436 comm=v4l2-ctl
[49802.848397] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128445 comm=bash
[49802.867348] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49802.867355] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49802.867358] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49802.867363] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49803.982047] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49804.004625] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49804.004979] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49804.006578] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49804.007667] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49804.008861] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49804.011300] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49804.012305] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.012773] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.013370] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.013946] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.014587] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.015012] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.015628] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.016286] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.016703] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.017380] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.018159] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.019059] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.019691] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.020266] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.020641] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.021025] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.051718] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.085442] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49804.090125] elgato_gchd 1-2:1.0: START poll=216 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49804.090548] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49804.514902] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49804.638502] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49804.760082] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49804.879729] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49804.999316] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49814.874069] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128485 comm=v4l2-ctl
[49814.879227] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128489 comm=v4l2-ctl
[49814.881415] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128491 comm=v4l2-ctl
[49814.883578] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128493 comm=v4l2-ctl
[49814.887300] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128498 comm=v4l2-ctl
[49814.889610] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128501 comm=v4l2-ctl
[49814.894062] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128506 comm=v4l2-ctl
[49814.898314] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128510 comm=v4l2-ctl
[49814.901381] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128514 comm=v4l2-ctl
[49814.904834] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128519 comm=v4l2-ctl
[49814.909292] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128523 comm=v4l2-ctl
[49814.913300] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128529 comm=v4l2-ctl
[49814.916587] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128533 comm=v4l2-ctl
[49814.920832] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128538 comm=v4l2-ctl
[49814.924619] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128542 comm=v4l2-ctl
[49815.258275] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128557 comm=bash
[49815.278252] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49815.278262] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49815.278267] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49815.278274] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49816.468094] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49816.483231] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49816.483445] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49816.484909] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49816.486055] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49816.486647] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49816.489386] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49816.490282] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.490642] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.490974] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.491351] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.491730] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.492095] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.492452] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.492745] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.493035] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.493474] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.493850] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.494253] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.494518] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.494811] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.495093] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.495747] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.519836] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.550348] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49816.568756] elgato_gchd 1-2:1.0: START poll=265 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49816.569215] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49816.896374] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49816.931795] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49816.965392] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49816.999787] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49817.032507] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49820.265697] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128560 comm=v4l2-ctl
[49820.266204] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[49820.946302] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49820.946650] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49820.948225] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49820.949195] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49820.949625] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49820.950454] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.950755] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.951039] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.951348] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.951646] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.951937] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.952451] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49820.953516] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.953889] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.954265] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.954636] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.955007] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.955425] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.955761] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.956291] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.957197] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.957719] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.958278] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.958832] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.959240] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.959593] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.959930] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.960429] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49820.987514] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49821.020573] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49821.031888] elgato_gchd 1-2:1.0: START poll=236 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49821.032314] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49821.032317] elgato_gchd 1-2:1.0: component output now 0
[49821.364283] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49821.406015] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49821.444143] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49821.483903] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49821.520824] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49831.105878] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128598 comm=v4l2-ctl
[49831.431651] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128610 comm=v4l2-ctl

=== component: source mode change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source in 576p. Change the source's output to 576i while it shows, and wait until the picture is back in 576i (close the window if it freezes; it reopens).
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128675 comm=read_thread
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=245 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=744 bytes=48758784 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb575 raw6867=0xa6b7
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=895 bytes=58654720 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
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
elgato_gchd 1-2:1.0: START poll=305 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=218 bytes=14286848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=333 bytes=21823488 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=448 bytes=29360128 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=563 bytes=36896768 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[PASS] change to 576i followed
capturing 8s
capture: 9486336 bytes, ~11895 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11895 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1|25/1) tt
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 50 Hz (PAL) source's output to 576p. Keep a bright, colorful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.
--- kernel messages
[49832.111766] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128652 comm=v4l2-ctl
[49832.545230] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128675 comm=read_thread
[49832.558439] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[49832.558442] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49832.558445] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49832.558450] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49833.782499] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49833.797739] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49833.798060] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49833.799054] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49833.799649] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49833.800722] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49833.803698] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49833.804522] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.804822] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.805305] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.805594] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.805894] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.806557] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.806844] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.807299] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.807611] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.807943] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.808529] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.808829] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.809282] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.809562] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.809841] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.810519] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.835073] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.867346] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49833.884946] elgato_gchd 1-2:1.0: START poll=245 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49833.885519] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49834.211269] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49834.246907] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49834.279628] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49834.314566] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49834.346924] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49863.109653] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb575 raw6867=0xa6b7
[49863.944192] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[49863.944201] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[49863.956667] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[49864.832230] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[49864.832236] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[49864.832238] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[49864.832244] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[49866.060571] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49866.079903] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49866.080128] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49866.081498] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49866.082011] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[49866.082506] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49866.083323] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.083616] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.083930] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.084220] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.084549] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.084876] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.085317] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.087108] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49866.089223] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.089956] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.090352] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.090645] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.090975] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.091323] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.091653] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.091950] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.092296] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.092580] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.092900] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.093204] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.093660] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.094389] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.094679] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.094969] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.128947] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.175785] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.223454] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49866.225355] elgato_gchd 1-2:1.0: START poll=305 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49866.225844] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49866.623999] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49866.669666] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49866.713841] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49866.759061] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49866.804879] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49896.116460] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128726 comm=bash
[49896.132724] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9abe
[49896.132729] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[49896.132736] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[49896.132741] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[49897.244691] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49897.261130] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49897.261486] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49897.262660] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49897.263256] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[49897.263798] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49897.267200] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49897.267940] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.268273] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.268584] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.268880] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.269174] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.269453] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.269939] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.270274] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.270557] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.270842] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.271111] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.271395] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.271715] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.272023] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.272344] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.272641] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.297189] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.329524] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.361399] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49897.387172] elgato_gchd 1-2:1.0: START poll=384 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49897.387604] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49897.786160] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49897.830692] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49897.875581] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49897.920249] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49897.966546] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49905.711749] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128772 comm=v4l2-ctl
[49905.819788] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128793 comm=read_thread
[49905.832341] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[49905.832345] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[49905.832347] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[49905.832352] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[49907.028300] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49907.043490] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49907.043701] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49907.045115] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49907.045745] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[49907.046246] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49907.049409] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49907.050074] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.050510] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.050798] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.051091] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.051414] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.051697] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.051976] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.052280] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.052581] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.052868] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.053182] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.053456] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.053734] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.054038] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.054359] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.054636] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.079067] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.109975] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.141466] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.169860] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49907.189412] elgato_gchd 1-2:1.0: START poll=465 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49907.190223] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49907.587516] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49907.633322] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49907.677467] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49907.722719] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49907.768860] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49930.374102] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49931.204744] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[49931.222936] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[49932.354525] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49932.354532] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49932.354535] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49932.354543] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49933.435619] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49933.453372] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49933.453676] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49933.454597] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49933.455209] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49933.455648] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49933.456459] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.456736] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.457029] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.457935] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.458304] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.461409] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.462115] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49933.462909] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.463292] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.463620] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.463931] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.464279] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.464587] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.464903] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.465253] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.465564] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.465828] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.466150] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.466456] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.466776] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.467101] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.467408] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.467721] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.494530] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.527985] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49933.541235] elgato_gchd 1-2:1.0: START poll=236 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49933.541678] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49933.866337] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49933.901627] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49933.934533] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49933.969228] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49934.001465] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: audio gain measured
PROMPT: Start the steady sound now (medium volume) into the red/white audio input and leave it on until asked.
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=0
capturing 8s
capture: 12689408 bytes, ~15861 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15861 kbit/s, decode errors 1
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=-6
capturing 8s
capture: 13017088 bytes, ~15778 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15778 kbit/s, decode errors 1
[PASS] gain -6 dB measured (-18.3 -> -24.4 dB)
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=-12
capturing 8s
capture: 12558336 bytes, ~15896 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15896 kbit/s, decode errors 1
[PASS] gain -12 dB measured (-18.3 -> -30.4 dB)
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=6
capturing 8s
capture: 12754944 bytes, ~15844 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15844 kbit/s, decode errors 1
[PASS] gain 6 dB measured (-18.3 -> -12.4 dB)
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=12
capturing 8s
capture: 12820480 bytes, ~15827 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15827 kbit/s, decode errors 1
[PASS] gain +12 dB measured (10-14; less if the sound clips) (-18.3 -> -6.3 dB)
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=0
PROMPT: Stop the steady sound.
--- kernel messages
[49980.781638] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128843 comm=v4l2-ctl
[49980.787197] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128852 comm=bash
[49980.808575] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49980.808587] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49980.808592] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49980.808600] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49981.955405] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49981.972118] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49981.972344] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49981.973398] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49981.974307] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49981.974749] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49981.978046] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49981.978714] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.979011] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.979306] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.979591] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.979867] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.980148] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.980430] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.980708] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.980995] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.981269] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.981543] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.981864] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.982354] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.982805] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.983146] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49981.983447] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49982.012201] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49982.039276] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49982.057434] elgato_gchd 1-2:1.0: START poll=268 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49982.057859] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49982.385500] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49982.418881] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49982.452211] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49982.487107] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49982.520148] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49990.345186] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128899 comm=v4l2-ctl
[49990.353615] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128908 comm=bash
[49990.370818] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49990.370823] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49990.370831] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49990.370836] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[49991.378346] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[49991.393771] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[49991.393972] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[49991.395509] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[49991.396058] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[49991.396464] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[49991.399695] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49991.400417] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.400702] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.400949] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.401288] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.401587] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.401896] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.402242] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.402531] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.402882] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.403278] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.403540] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.403782] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.404056] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.404317] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.404565] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.404822] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.429575] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.454842] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[49991.479322] elgato_gchd 1-2:1.0: START poll=293 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[49991.480008] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[49991.805683] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[49991.841189] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[49991.874604] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[49991.909116] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[49991.941511] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[49999.946658] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128957 comm=v4l2-ctl
[49999.953000] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=128966 comm=bash
[49999.970112] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[49999.970119] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[49999.970122] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[49999.970128] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50001.198615] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50001.216569] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50001.216773] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50001.218681] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50001.219672] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50001.220153] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50001.222483] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50001.223211] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.223505] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.223794] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.224118] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.224404] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.224674] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.224973] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.225280] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.225550] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.225833] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.226370] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.226930] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.227256] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.227561] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.227852] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.228168] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.254155] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.283705] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50001.302184] elgato_gchd 1-2:1.0: START poll=263 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50001.302607] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50001.629769] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50001.665727] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50001.699232] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50001.733597] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50001.766121] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50009.621292] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129014 comm=v4l2-ctl
[50009.626763] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129023 comm=bash
[50009.643685] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[50009.643691] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50009.643693] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50009.643698] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50010.776184] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50010.791164] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50010.791371] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50010.792736] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50010.793245] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50010.794212] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50010.797596] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50010.799116] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.799610] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.799915] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.800332] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.800743] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.801119] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.801471] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.801829] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.802192] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.802586] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.802936] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.803320] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.803680] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.804074] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.804445] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.805161] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.830317] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.862537] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50010.876713] elgato_gchd 1-2:1.0: START poll=247 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50010.877371] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50011.203210] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50011.238363] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50011.271927] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50011.306833] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50011.339736] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50019.183861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129070 comm=v4l2-ctl
[50019.189509] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129079 comm=bash
[50019.206456] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[50019.206461] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50019.206464] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50019.206469] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50020.276816] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50020.292148] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50020.292433] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50020.293310] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50020.293863] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50020.294369] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50020.298266] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50020.299058] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.299364] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.299663] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.299943] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.300297] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.300614] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.300926] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.301353] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.301706] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.302016] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.302298] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.302590] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.302898] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.303195] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.303468] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.303754] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.329733] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.358251] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50020.377625] elgato_gchd 1-2:1.0: START poll=266 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50020.378083] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50020.704599] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50020.740166] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50020.773043] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50020.807736] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50020.840354] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50028.807750] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129127 comm=v4l2-ctl

=== component: H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=H264
capturing 6s
capture: 8511488 bytes, ~11348 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=100/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=100/1  ~11348 kbit/s, decode errors 1
$ ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 /home/ff5/gchd-test-logs/suite-component-deep-20261130-015406/component-H_264_format_-2304.ts
h264
[PASS] H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[50051.040105] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129148 comm=v4l2-ctl
[50051.049078] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129157 comm=bash
[50051.065846] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[50051.065855] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50051.065859] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50051.065865] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50052.114859] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50052.130072] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50052.130376] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50052.131619] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50052.132335] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50052.132726] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50052.136045] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50052.136725] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.136991] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.137269] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.137531] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.137827] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.138139] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.138432] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.138687] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.138992] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.139593] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.139867] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.140171] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.140449] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.140725] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.141019] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.141326] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.166791] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.196408] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50052.215554] elgato_gchd 1-2:1.0: START poll=258 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50052.215999] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50052.542590] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50052.576898] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50052.610751] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50052.645284] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50052.677718] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50058.399615] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129194 comm=v4l2-ctl

=== component: close and reopen
capturing 4s
capture: 4837376 bytes, ~15860 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15860 kbit/s, decode errors 1
[PASS] first capture
capturing 4s
capture: 4775936 bytes, ~15658 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15658 kbit/s, decode errors 1
[PASS] second capture right after
capturing 4s
capture: 4579328 bytes, ~15790 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15790 kbit/s, decode errors 1
[PASS] third capture
--- kernel messages
[50059.074202] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129219 comm=bash
[50059.100968] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[50059.100976] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50059.100980] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50059.100987] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50060.232347] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50060.246950] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50060.247250] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50060.248331] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50060.248948] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50060.249355] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50060.253043] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50060.253941] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.254288] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.254581] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.254863] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.255155] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.255449] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.255728] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.256012] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.256365] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.256814] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.257232] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.257701] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.258054] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.258473] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.258857] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.259242] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.285259] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.312656] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50060.332268] elgato_gchd 1-2:1.0: START poll=264 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50060.332722] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50060.660532] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50060.695296] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50060.728826] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50060.763550] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50060.796284] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50064.204318] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129261 comm=bash
[50064.223336] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[50064.223345] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50064.223348] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50064.223355] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50065.372741] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50065.397891] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50065.398286] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50065.400427] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50065.401334] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50065.402517] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50065.404187] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50065.405005] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.405790] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.406480] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.406865] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.407400] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.407794] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.408145] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.408485] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.408861] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.409280] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.409617] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.410012] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.410410] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.410765] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.411151] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.411517] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.440035] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.474440] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50065.483427] elgato_gchd 1-2:1.0: START poll=226 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50065.484080] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50065.811029] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50065.844685] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50065.878199] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50065.911995] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50065.945706] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50070.458114] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129303 comm=bash
[50070.478681] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[50070.478689] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50070.478693] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50070.478699] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50071.702731] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50071.724852] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50071.725224] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50071.726622] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50071.727209] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50071.727887] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50071.731018] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50071.731797] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.732110] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.732427] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.732797] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.733105] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.733391] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.733675] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.733979] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.734303] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.734589] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.734886] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.735190] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.735469] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.735740] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.736040] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.736313] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.759789] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.797716] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50071.810397] elgato_gchd 1-2:1.0: START poll=241 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50071.810987] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50072.137709] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50072.173802] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50072.206284] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50072.241146] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50072.273787] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: signal lost and back while capturing
PROMPT: A window 'Elgato Component' shows the source. Pull the green (Y) component cable now and leave it out.
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129371 comm=read_thread
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=306 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=286 bytes=18743296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=29
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[PASS] signal lost logged
$ v4l2-ctl -d /dev/elgato-gchd --list-inputs
ioctl: VIDIOC_ENUMINPUT
	Input       : 0
	Name        : HDMI
	Type        : 0x00000002 (Camera)
	Audioset    : 0x00000000
	Tuner       : 0x00000000
	Standard    : 0x0000000000000000 ()
	Status      : 0x00000000 (ok)
	Capabilities: 0x00000002 (DV timings)

	Input       : 1
	Name        : Component
	Type        : 0x00000002 (Camera)
	Audioset    : 0x00000000
	Tuner       : 0x00000000
	Standard    : 0x0000000000000000 ()
	Status      : 0x00000002 (no signal)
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
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129371 comm=read_thread elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=306 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36 elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: input 1: signal lost; detecting again elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=286 bytes=18743296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=29 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129407 comm=v4l2-ctl elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=288 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4 elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
[PASS] The picture came back by itself after the cable was put back?
--- kernel messages
[50076.687481] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129371 comm=read_thread
[50076.701800] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4
[50076.701805] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50076.701807] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50076.701812] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50077.710898] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50077.727563] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50077.727800] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50077.729041] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50077.729702] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50077.730392] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50077.733522] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50077.734231] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.734526] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.734802] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.735073] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.735339] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.735617] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.735880] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.736175] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.736466] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.736717] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.736981] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.737250] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.737543] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.737804] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.738091] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.738356] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.759674] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.785291] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.811049] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50077.813147] elgato_gchd 1-2:1.0: START poll=306 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50077.813821] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50078.139844] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50078.174442] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50078.208423] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50078.242526] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50078.275515] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50086.342720] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50087.175729] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[50087.186630] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[50088.002895] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50088.002902] gchd_detection_worker: 7 callbacks suppressed
[50088.002904] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50088.279515] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50088.279525] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50088.551100] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50088.551107] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50088.828653] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50088.828663] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50089.097591] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50089.097598] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50089.376930] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50089.376939] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50089.680007] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50089.680017] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50089.966474] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50089.966485] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50090.247047] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50090.247062] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50090.535187] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50090.535203] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50090.823235] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50091.123292] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50091.410552] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50091.693805] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50091.985682] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50092.275557] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50092.561244] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50092.855808] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50093.133954] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50093.133968] gchd_detection_worker: 8 callbacks suppressed
[50093.134029] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50093.428203] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50093.428227] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50093.482122] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129407 comm=v4l2-ctl
[50093.710413] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50093.710418] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50093.988546] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50093.988559] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50094.268161] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50094.268170] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50094.564052] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50094.564065] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50094.846699] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50094.846709] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50095.140183] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50095.140196] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50095.414349] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50095.414355] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50095.703248] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50095.703256] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50095.989512] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50096.268744] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50096.562830] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50096.855287] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50097.138693] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50097.427901] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50097.712461] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50097.997714] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50098.278522] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50098.278534] gchd_detection_worker: 8 callbacks suppressed
[50098.278537] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50098.553750] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50098.553762] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50098.841281] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xba56 raw6867=0xa6b4
[50098.841294] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[50099.127010] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4
[50099.127020] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50099.127026] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50099.127034] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50100.127781] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50100.143499] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50100.143747] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50100.144799] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50100.145648] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50100.146074] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50100.146777] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.147131] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.147405] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.147654] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.147904] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.148180] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.148448] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.148696] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.148981] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.149236] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50100.149886] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.150567] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.151174] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.151439] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.151708] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.151973] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.152256] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.152538] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.152786] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.153063] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.153340] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.153593] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.153870] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.154202] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.154524] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.154820] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.178129] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.204500] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50100.229007] elgato_gchd 1-2:1.0: START poll=288 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50100.229443] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50100.515891] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[50100.555738] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50100.591037] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50100.626012] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50100.658233] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50100.690439] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: USB unplugged while capturing
PROMPT: A window 'Elgato Component' shows the source. Unplug the Elgato's USB cable from the computer, wait 5 s, plug it in again.
[PASS] device back after the replug
$ cur_input
1
[PASS] input kept after the replug
capturing 6s
capture: 8765440 bytes, ~15793 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15793 kbit/s, decode errors 1
[PASS] capture after the replug
--- kernel messages
[50120.424775] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129466 comm=read_thread
[50120.443907] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[50120.443911] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50120.443914] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50120.443919] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50121.548168] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50121.563256] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50121.563449] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50121.564698] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50121.565521] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50121.566064] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50121.569138] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50121.569814] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.570129] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.570414] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.570694] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.571003] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.571331] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.571613] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.571902] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.572198] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.572484] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.572769] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.573055] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.573328] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.573608] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.573910] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.574240] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.597988] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.625546] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[50121.648731] elgato_gchd 1-2:1.0: START poll=285 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[50121.649176] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50121.976992] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50122.012505] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50122.044926] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50122.079686] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50122.112838] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50131.337436] usb 1-2: USB disconnect, device number 44
[50136.935781] usb 1-2: new high-speed USB device number 45 using xhci_hcd
[50137.339312] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[50137.339328] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[50137.339332] usb 1-2: Product: GameCapture HD
[50137.339336] usb 1-2: Manufacturer: Elgato
[50137.339339] usb 1-2: SerialNumber: 04107F1267
[50137.342713] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[50137.345560] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[50137.359443] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129574 comm=v4l_id
[50137.360653] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[50137.361128] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[50137.361517] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50137.361529] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50137.362687] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50137.362725] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50137.362736] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50137.362745] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50137.362873] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50137.362943] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50138.400685] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129589 comm=read_thread
[50138.400751] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[50138.673207] elgato_gchd 1-2:1.0: transcoder defaults loaded
[50138.734234] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[50138.748474] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[50138.748479] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50138.748481] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50138.748488] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50139.489387] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[50140.502484] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50140.517115] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50140.517343] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50140.518212] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50140.518872] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50140.519231] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50140.523038] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0000 ack=1
[50140.523637] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.523902] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.524216] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.524460] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.524735] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.525027] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.525293] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.525546] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.525800] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.526114] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.526387] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.526644] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.526950] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.527247] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.527547] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.528323] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.550921] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.578014] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[50140.602575] elgato_gchd 1-2:1.0: START poll=287 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0010 ack=1
[50140.603001] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50140.908652] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[50140.930048] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50140.965308] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50140.998160] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50141.032711] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50141.065513] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[50149.835038] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129621 comm=v4l2-ctl
[50149.842131] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129631 comm=bash
[50149.857661] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[50149.857667] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50149.857669] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50149.857674] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50150.992805] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50151.010782] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50151.011041] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50151.011980] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50151.012579] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50151.013030] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50151.016782] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[50151.017600] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.017903] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.018221] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.018520] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.018830] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.019172] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.019498] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.019785] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.020136] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.020471] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.020771] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.021090] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.021400] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.021720] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.022027] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.022346] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.047782] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.085921] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[50151.096097] elgato_gchd 1-2:1.0: START poll=234 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[50151.096550] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50151.424066] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[50151.459276] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[50151.493318] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[50151.526871] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[50151.560340] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: settings kept after a replug and a driver reload
$ v4l2-ctl -d /dev/elgato-gchd -c h_264_level_3_1=1,brightness=20,saturation=-30,analog_audio_gain_db=-3
PROMPT: Unplug the Elgato's USB cable, wait 3 s, plug it in again.
$ c_state
input=1 level31=1 20 -30 -3
[PASS] kept after a replug
$ c_state
input=1 level31=1 20 -30 -3
[PASS] kept after the driver was loaded again
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,h_264_level_3_1=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
--- kernel messages
[50157.757819] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129680 comm=v4l2-ctl
[50160.666785] usb 1-2: USB disconnect, device number 45
[50165.100669] usb 1-2: new high-speed USB device number 46 using xhci_hcd
[50165.482273] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[50165.482284] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[50165.482287] usb 1-2: Product: GameCapture HD
[50165.482290] usb 1-2: Manufacturer: Elgato
[50165.482292] usb 1-2: SerialNumber: 04107F1267
[50165.485159] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[50165.486633] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[50165.500861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129694 comm=v4l_id
[50165.502278] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[50165.502440] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[50165.502851] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50165.502866] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50165.503899] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50165.503945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50165.503964] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50165.504023] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50165.504042] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50165.504076] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[50165.976319] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129698 comm=v4l2-ctl
[50165.981876] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129701 comm=v4l2-ctl
[50165.985206] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129704 comm=v4l2-ctl
[50165.987926] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129707 comm=v4l2-ctl
[50165.990333] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129710 comm=v4l2-ctl
[50169.740193] usbcore: deregistering interface driver elgato_gchd
[50170.171580] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[50170.171599] usbcore: registered new interface driver elgato_gchd
[50172.234053] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129756 comm=v4l2-ctl
[50172.238768] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129763 comm=v4l2-ctl
[50172.241380] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129765 comm=v4l2-ctl

=== component: v4l2-compliance
		fail: v4l2-test-controls.cpp(413): returned control value out of range
		fail: v4l2-test-controls.cpp(498): s_ctrl returned invalid control contents (009909cf)
	test VIDIOC_G/S_CTRL: FAIL
		fail: v4l2-test-controls.cpp(413): returned control value out of range
		fail: v4l2-test-controls.cpp(498): s_ctrl returned invalid control contents (009909cf)
	test VIDIOC_G/S_CTRL: FAIL
$ grep -E ^Total /home/ff5/gchd-test-logs/suite-component-deep-20261130-015406/compliance-component.txt
Total for elgato-gchd device /dev/elgato-gchd: 115, Succeeded: 113, Failed: 2, Warnings: 4
[FAIL] v4l2-compliance: 0 failures (expected /Failed: 0/, got: Total for elgato-gchd device /dev/elgato-gchd: 115, Succeeded: 113, Failed: 2, Warnings: 4)
--- kernel messages
[50172.882058] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882237] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882266] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882272] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882277] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882286] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882291] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882296] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882302] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882307] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882313] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882317] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882321] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882325] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882329] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882334] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882338] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882342] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882346] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882350] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882355] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882359] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882364] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882369] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882373] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882377] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882382] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882388] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882392] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882396] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882400] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882404] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882408] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882412] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882417] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882421] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882425] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882429] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882433] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882438] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882442] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882447] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882453] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882457] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882461] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882465] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882469] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882474] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882478] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882483] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882488] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882492] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882495] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882499] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882504] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882508] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882512] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882516] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882520] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882524] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882529] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882533] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882538] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882543] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882547] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882551] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882555] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882559] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882564] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882568] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882572] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882575] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882579] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882583] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882587] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882591] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882595] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882599] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882603] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882606] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882611] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882615] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882619] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882623] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882627] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882631] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882635] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882639] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882643] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882648] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882651] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882655] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882659] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882663] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882668] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882672] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882677] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882681] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882685] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882689] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882693] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882697] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.882862] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50172.882924] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50172.882933] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50172.882951] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.882956] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50172.882972] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50172.882980] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50172.883051] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50172.883056] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50172.883071] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.883075] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50172.883090] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50172.883095] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50172.883109] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.883113] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50172.883128] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50172.883132] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50172.883147] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50172.883166] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50172.883181] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50172.883188] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50172.883203] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.883208] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50172.883222] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50172.883234] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50172.883248] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50172.883258] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50172.883272] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50172.883316] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50172.883331] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.883375] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50172.883388] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50172.883394] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50172.883409] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50172.883414] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50172.883428] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50172.883433] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50172.883447] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.883450] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50172.883464] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50172.883468] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50172.883481] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50172.883486] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50172.883499] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50172.883513] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50172.883526] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.883531] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50172.883544] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50172.883549] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50172.883563] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50172.883568] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50172.883582] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50172.886647] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.886710] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.886718] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.886781] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.886787] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50172.886799] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.888537] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.888581] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.888586] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.888623] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.888628] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50172.888637] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50172.890978] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.891021] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.891027] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.891063] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.891068] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50172.891078] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50172.892818] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.892894] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.892900] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.892940] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.892947] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.892951] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50172.892960] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50172.892996] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.892999] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50172.893002] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance
[50172.893005] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50172.893015] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=129783 comm=v4l2-compliance

=== gchd-test summary
test: component (deep)
device: USB 0fd9:005d; driver: 0.6.0
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.5.1 (2026-11-30)
built: f03c7db TODO: fix/compliance-allow and feat/level31 to delete
PASS | component | capture at the source size, DV timings (480i) | stream 720x480 (60000/1001|30000/1001) tt
PASS | component | capture at the source size, DV timings (480i) | DV timings: 480 lines, interlaced
PASS | component | output sizes (480i) | 640x480 offered
PASS | component | output sizes (480i) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (480i) | 480x360 offered
PASS | component | output sizes (480i) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | H.264 Level 3.1 (480i) | inactive for 480i (no effect)
PASS | component | bitrate: CBR measured (480i) | CBR 11250 kbit/s measured (11959 kbit/s)
PASS | component | capture at the source size, DV timings (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | component | capture at the source size, DV timings (480p) | DV timings: 480 lines, progressive
PASS | component | output sizes (480p) | 640x480 offered
PASS | component | output sizes (480p) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (480p) | 480x360 offered
PASS | component | output sizes (480p) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | H.264 Level 3.1 (480p) | active for 480p
PASS | component | H.264 Level 3.1 (480p) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | component | H.264 Level 3.1 (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | component | H.264 Level 3.1 (480p) | level 3.1 1: H.264 level 31
PASS | component | H.264 Level 3.1 (480p) | level 3.1 1: CBR 15000 kbit/s measured (15875 kbit/s)
PASS | component | H.264 Level 3.1 (480p) | level 3.1 1: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
PASS | component | H.264 Level 3.1 (480p) | level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | component | H.264 Level 3.1 (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | component | H.264 Level 3.1 (480p) | level 3.1 0: H.264 level 30
PASS | component | H.264 Level 3.1 (480p) | level 3.1 0: CBR 15000 kbit/s measured (15867 kbit/s)
PASS | component | H.264 Level 3.1 (480p) | level 3.1 0: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
PASS | component | bitrate: CBR measured (480p) | CBR 15000 kbit/s measured (15887 kbit/s)
PASS | component | capture at the source size, DV timings (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | component | capture at the source size, DV timings (720p60) | DV timings: 720 lines, progressive
PASS | component | output sizes (720p60) | 640x480 offered
PASS | component | output sizes (720p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (720p60) | 480x360 offered
PASS | component | output sizes (720p60) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | H.264 Level 3.1 (720p60) | active for 720p60
PASS | component | H.264 Level 3.1 (720p60) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | component | H.264 Level 3.1 (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | component | H.264 Level 3.1 (720p60) | level 3.1 1: H.264 level 31
PASS | component | H.264 Level 3.1 (720p60) | level 3.1 1: CBR 15000 kbit/s measured (15873 kbit/s)
PASS | component | H.264 Level 3.1 (720p60) | level 3.1 1: 60 pictures per second (the source's rate) (59.9 frames/s, 59.9 pictures/s)
PASS | component | H.264 Level 3.1 (720p60) | level 3.1 0: highest bitrate 26250 kbit/s (26250 kbit/s)
PASS | component | H.264 Level 3.1 (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | component | H.264 Level 3.1 (720p60) | level 3.1 0: H.264 level 40
PASS | component | H.264 Level 3.1 (720p60) | level 3.1 0: CBR 26250 kbit/s measured (27276 kbit/s)
PASS | component | H.264 Level 3.1 (720p60) | level 3.1 0: 60 pictures per second (the source's rate) (59.8 frames/s, 59.8 pictures/s)
PASS | component | bitrate: CBR measured (720p60) | CBR 26250 kbit/s measured (27398 kbit/s)
PASS | component | capture at the source size, DV timings (1080i) | stream 1920x1080 (60000/1001|30000/1001) tt
PASS | component | capture at the source size, DV timings (1080i) | DV timings: 1080 lines, interlaced
PASS | component | output sizes (1080i) | 1280x720 offered
PASS | component | output sizes (1080i) | stream 1280x720 (30/1|30000/1001) progressive
PASS | component | output sizes (1080i) | 640x480 offered
PASS | component | output sizes (1080i) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (1080i) | 480x360 offered
PASS | component | output sizes (1080i) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | H.264 Level 3.1 (1080i) | inactive for 1080i (no effect)
PASS | component | bitrate: CBR measured (1080i) | CBR 30000 kbit/s measured (31218 kbit/s)
PASS | component | capture at the source size, DV timings (1080p60) | stream 1920x1080 (30/1|30000/1001) progressive
PASS | component | capture at the source size, DV timings (1080p60) | DV timings: 1080 lines, progressive
PASS | component | output sizes (1080p60) | 1280x720 offered
PASS | component | output sizes (1080p60) | stream 1280x720 (30/1|30000/1001) progressive
PASS | component | output sizes (1080p60) | 640x480 offered
PASS | component | output sizes (1080p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (1080p60) | 480x360 offered
PASS | component | output sizes (1080p60) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | H.264 Level 3.1 (1080p60) | inactive for 1080p60 (no effect)
PASS | component | bitrate: CBR measured (1080p60) | CBR 30000 kbit/s measured (31150 kbit/s)
PASS | component | capture at the source size, DV timings (576i) | stream 720x576 (50/1|25/1) tt
PASS | component | capture at the source size, DV timings (576i) | DV timings: 576 lines, interlaced
PASS | component | output sizes (576i) | 640x480 offered
PASS | component | output sizes (576i) | stream 640x480 (25/1) progressive
PASS | component | output sizes (576i) | 480x360 offered
PASS | component | output sizes (576i) | stream 480x360 (25/1) progressive
PASS | component | H.264 Level 3.1 (576i) | inactive for 576i (no effect)
PASS | component | bitrate: CBR measured (576i) | CBR 11250 kbit/s measured (11939 kbit/s)
PASS | component | capture at the source size, DV timings (576p) | stream 720x576 (50/1) progressive
PASS | component | capture at the source size, DV timings (576p) | DV timings: 576 lines, progressive
PASS | component | output sizes (576p) | 640x480 offered
PASS | component | output sizes (576p) | stream 640x480 (25/1) progressive
PASS | component | output sizes (576p) | 480x360 offered
PASS | component | output sizes (576p) | stream 480x360 (25/1) progressive
PASS | component | H.264 Level 3.1 (576p) | active for 576p
PASS | component | H.264 Level 3.1 (576p) | level 3.1 1: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | component | H.264 Level 3.1 (576p) | stream 720x576 (50/1) progressive
PASS | component | H.264 Level 3.1 (576p) | level 3.1 1: H.264 level 31
PASS | component | H.264 Level 3.1 (576p) | level 3.1 1: CBR 15000 kbit/s measured (15875 kbit/s)
PASS | component | H.264 Level 3.1 (576p) | level 3.1 1: 50 pictures per second (the source's rate) (49.8 frames/s, 49.8 pictures/s)
PASS | component | H.264 Level 3.1 (576p) | level 3.1 0: highest bitrate 15000 kbit/s (15000 kbit/s)
PASS | component | H.264 Level 3.1 (576p) | stream 720x576 (50/1) progressive
PASS | component | H.264 Level 3.1 (576p) | level 3.1 0: H.264 level 30
PASS | component | H.264 Level 3.1 (576p) | level 3.1 0: CBR 15000 kbit/s measured (15802 kbit/s)
PASS | component | H.264 Level 3.1 (576p) | level 3.1 0: 50 pictures per second (the source's rate) (49.8 frames/s, 49.8 pictures/s)
PASS | component | bitrate: CBR measured (576p) | CBR 15000 kbit/s measured (15801 kbit/s)
PASS | component | picture settings measured | brightness +100: brighter (Y 101.4 -> 240.2)
PASS | component | picture settings measured | brightness -100: darker (Y 101.4 -> 3.0)
PASS | component | picture settings measured | saturation -100: no color (saturation 27.2 -> 0.0)
PASS | component | picture settings measured | saturation +100: more color (saturation 27.2 -> 53.0)
PASS | component | picture settings measured | contrast +100: levels further from black (bright picture, the top clipped) (10% 57.8 -> 122.2, 90% 167.4 -> 254.0)
PASS | component | picture settings measured | contrast -100: narrower luma spread (spread 109.6 -> 0)
PASS | component | picture settings measured | hue control active
PASS | component | picture settings measured | hue +90: colors shifted (hue 298.9 -> 328.7)
PASS | component | picture settings measured | hue -90: colors shifted (hue 298.9 -> 268.2)
PASS | component | picture settings measured | no encoder restart for a picture change
PASS | component | bitrate: VBR, limits, per output size, change while capturing | VBR at the lowest: lower than CBR at the highest (VBR 5005, CBR 15771 kbit/s)
PASS | component | bitrate: VBR, limits, per output size, change while capturing | above the highest: refused or limited
PASS | component | bitrate: VBR, limits, per output size, change while capturing | below the lowest: refused or limited
PASS | component | bitrate: VBR, limits, per output size, change while capturing | 480x360 kept its bitrate
PASS | component | bitrate: VBR, limits, per output size, change while capturing | source size kept its bitrate
PASS | component | bitrate: VBR, limits, per output size, change while capturing | bitrate changed while capturing
PASS | component | bitrate: VBR, limits, per output size, change while capturing | encoder restarted for it
PASS | component | source mode change while capturing | change to 576i followed
PASS | component | source mode change while capturing | stream 720x576 (50/1|25/1) tt
PASS | component | audio gain measured | gain -6 dB measured (-18.3 -> -24.4 dB)
PASS | component | audio gain measured | gain -12 dB measured (-18.3 -> -30.4 dB)
PASS | component | audio gain measured | gain 6 dB measured (-18.3 -> -12.4 dB)
PASS | component | audio gain measured | gain +12 dB measured (10-14; less if the sound clips) (-18.3 -> -6.3 dB)
PASS | component | H.264 format | H.264 format
PASS | component | close and reopen | first capture
PASS | component | close and reopen | second capture right after
PASS | component | close and reopen | third capture
PASS | component | signal lost and back while capturing | signal lost logged
PASS | component | signal lost and back while capturing | input reports no signal
PASS | component | signal lost and back while capturing | source found again after the loss
PASS | component | signal lost and back while capturing | The picture came back by itself after the cable was put back?
PASS | component | USB unplugged while capturing | device back after the replug
PASS | component | USB unplugged while capturing | input kept after the replug
PASS | component | USB unplugged while capturing | capture after the replug
PASS | component | settings kept after a replug and a driver reload | kept after a replug
PASS | component | settings kept after a replug and a driver reload | kept after the driver was loaded again
FAIL | component | v4l2-compliance | v4l2-compliance: 0 failures (expected /Failed: 0/, got: Total for elgato-gchd device /dev/elgato-gchd: 115, Succeeded: 113, Failed: 2, Warnings: 4)
PASS: 126  FAIL: 1  WARN: 0  SKIP: 0
