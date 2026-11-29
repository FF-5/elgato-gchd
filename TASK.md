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
   50/60 fps / colour range, bitrate modes and limits, picture settings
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
  now also compared with +100, and a warning for dark or colourless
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
  picture too dark or colourless to measure makes the tester show a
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
  testers; colour range of RGB sources measured, Expanded wider than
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
    documented behaviour, as Windows), and the case read the signalled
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

## Hardware test (maintainer)

1. The picture count of this run's two Allow 50/60 fps captures (the
   option off first, then on; frames per second, then pictures per
   second without repeats):

```sh
cd ~ && git -C elgato-gchd fetch origin
rm -rf gchd-tests && mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
for f in $(ls -tr ~/gchd-test-logs/suite-component-deep-20261129-235353/*Allow*720p60*.ts); do bash -c '. ~/gchd-tests/lib/measure.sh; echo "$1: $(picture_rate "$1")"' _ "$f"; done
```

2. Component deep (driver 0.5.25 on `dev`, suite 0.4.5), then HDMI deep:

```sh
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch dev component deep
bash gchd-tests/gchd-test hdmi deep
```

Paste the output of 1 and the summaries.

## Maintainer comments

== development (--repo): installing the driver of /home/ff5/elgato-gchd (dev) before the test
commit: 1310d1e Merge fix/compliance-allow: bitrate range after a detection wi
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.5.25[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.5.25/build/elgato_gchd.ko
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

   installed (0.5.25); its output is in the log
PROMPT: Plug in the Elgato Game Capture HD (the driver must be installed).
gchd-test component deep 20261130-001023; suite 0.4.5 (2026-11-29); device /dev/elgato-gchd USB 0fd9:005d; driver 0.5.25; kernel 6.8.0-146-generic

##### Component (deep test)
$ v4l2-ctl -d /dev/elgato-gchd -i 1
Video input set to 1 (Component: Camera, no signal)
ASKED: Do you have a 60 Hz (NTSC) source for Component (a console or player of that TV system)? -> yes
ASKED: Can the 60 Hz (NTSC) source output 480i? -> no
ASKED: Can the 60 Hz (NTSC) source output 480p? -> no
ASKED: Can the 60 Hz (NTSC) source output 720p60? -> yes
ASKED: Can the 60 Hz (NTSC) source output 1080i? -> no
ASKED: Can the 60 Hz (NTSC) source output 1080p60? -> no
ASKED: Do you have a 50 Hz (PAL) source for Component (a console or player of that TV system)? -> no
ASKED: Can you play a steady sound (a constant tone, e.g. from a phone with a 3.5 mm to RCA cable) into the red/white audio input for the audio level test? -> no
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
----- 720p60
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Connect the 60 Hz (NTSC) source to the Elgato's Component input, switch it on and set its output to 720p60. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 21848064 bytes, ~27425 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27425 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1280 	Active height: 720 	Total width: 1650 	Total height: 750 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (60.00 frames per second) 	Horizontal frontporch: 110 	Horizontal sync: 40 	Horizontal backporch: 220 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 20 	Standards: CTA-861 	CTA-861 VIC: 4 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 720 lines, progressive
--- kernel messages
[42511.321995] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109622 comm=v4l2-ctl
[42511.331925] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109632 comm=bash
[42511.354230] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42511.354238] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42511.354242] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42511.354248] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42512.520900] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42512.537666] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42512.538017] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42512.539430] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42512.540110] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42512.540794] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42512.543678] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[42512.544431] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.544772] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.545061] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.545364] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.545677] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.545990] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.546290] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.546627] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.546996] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.547311] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.547624] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.547995] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.548292] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.548608] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.548917] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.549211] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.574701] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.604304] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42512.609798] elgato_gchd 1-2:1.0: START poll=219 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[42512.610215] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42512.930215] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42512.950103] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42512.968861] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42512.988787] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42513.007561] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42521.268124] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109679 comm=v4l2-ctl

=== component: output sizes (720p60)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9355264 bytes, ~11930 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~11930 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 1634304 bytes, ~2040 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 0
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~2040 kbit/s, decode errors 0
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[42521.938494] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109699 comm=v4l2-ctl
[42521.944639] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109702 comm=v4l2-ctl
[42521.951594] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109713 comm=bash
[42521.972055] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42521.972064] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42521.972068] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42521.972074] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42523.294512] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42523.310575] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42523.310957] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42523.312107] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42523.313060] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42523.314506] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42523.317759] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[42523.318999] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.319391] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.319932] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.320349] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.320751] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.321117] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.321505] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.321923] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.322290] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.322976] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.323322] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.323735] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.324118] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.324712] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.325283] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.325729] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.358614] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42523.382798] elgato_gchd 1-2:1.0: START poll=182 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0152 ack=1
[42523.383347] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42523.719810] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[42523.719958] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42523.766785] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42523.812866] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42523.857296] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42523.902862] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42531.219954] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109760 comm=v4l2-ctl
[42531.223412] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109763 comm=v4l2-ctl
[42531.232176] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109774 comm=bash
[42531.259692] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42531.259699] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42531.259702] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42531.259707] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42532.406176] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42532.428616] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42532.429161] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42532.430456] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42532.431175] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42532.431719] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42532.434738] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42532.435630] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.436031] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.436371] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.436887] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.437240] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.437626] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.437984] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.438336] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.438736] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.439089] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.439460] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.439849] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.440215] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.440597] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.440987] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.441333] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.466682] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42532.500746] elgato_gchd 1-2:1.0: START poll=199 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42532.501234] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42533.076224] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[42533.076372] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42533.346784] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42533.618036] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42533.883305] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42534.142078] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42541.160479] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109819 comm=v4l2-ctl

=== component: Allow 50/60 fps (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=0
capturing 8s
capture: 9744384 bytes, ~12105 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~12105 kbit/s, decode errors 1
[PASS] stream 1280x720 [0-9/]+ progressive
frames/s 59.9, pictures/s (not repeats) 59.9
[FAIL] off: 30 pictures per second counted (59.9 frames/s, 59.9 pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=1
capturing 8s
capture: 22372352 bytes, ~27367 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27367 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
frames/s 59.7, pictures/s (not repeats) 59.7
[PASS] on: 60 pictures per second counted (59.7 frames/s, 59.7 pictures/s)
--- kernel messages
[42541.846029] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109838 comm=v4l2-ctl
[42541.853490] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109842 comm=v4l2-ctl
[42541.859893] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109853 comm=bash
[42541.876694] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42541.876703] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42541.876705] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42541.876710] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42542.930507] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42542.949067] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42542.949277] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42542.951176] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42542.951761] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42542.952221] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42542.955004] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42542.955794] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.956049] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.956297] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.956822] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.957080] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.957340] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.957623] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.957924] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.958193] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.958532] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.958826] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.959079] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.959328] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.959854] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.960122] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.960370] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42542.983336] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42543.019069] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42543.021367] elgato_gchd 1-2:1.0: START poll=206 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42543.022094] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42543.361173] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42543.403897] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42543.453943] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42543.498933] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42543.542559] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42551.555059] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109919 comm=v4l2-ctl
[42551.562597] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=109929 comm=bash
[42551.576986] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42551.576992] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42551.576994] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42551.577005] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42552.605279] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42552.622664] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42552.622866] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42552.624178] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42552.625186] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42552.626159] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42552.628810] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42552.629810] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.630078] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.630348] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.630641] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.630938] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.631215] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.631654] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.632101] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.632437] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.632772] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.633274] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.633656] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.633944] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.634213] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.634514] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.634818] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.657367] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.682783] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42552.694691] elgato_gchd 1-2:1.0: START poll=241 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42552.695085] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42553.014122] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42553.033962] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42553.053857] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42553.072574] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42553.092852] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: bitrate: CBR measured (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 12s
capture: 35459072 bytes, ~27424 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27424 kbit/s, decode errors 1
[PASS] CBR 26250 kbit/s measured (27424 kbit/s)
--- kernel messages
[42562.171377] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110011 comm=v4l2-ctl
[42562.180771] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110017 comm=v4l2-ctl
[42562.183274] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110019 comm=v4l2-ctl
[42562.188924] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110030 comm=bash
[42562.206884] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42562.206892] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42562.206895] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42562.206901] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42563.392289] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42563.408956] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42563.409173] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42563.411836] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42563.412863] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42563.414098] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42563.415161] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42563.416060] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.416814] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.417194] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.417600] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.417941] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.418246] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.418723] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.419037] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.419343] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.419827] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.420347] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.420893] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.421201] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.421668] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.421972] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.422275] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.448575] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.478034] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42563.481001] elgato_gchd 1-2:1.0: START poll=210 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42563.481485] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42563.800730] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42563.820571] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42563.839816] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42563.860577] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42563.879893] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: picture settings measured
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 18841600 bytes, ~27545 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27545 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 119.6 31.9 296.2 76.6 194.5
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 119.6, saturation 31.9, hue 296.2, Y 10-90% 76.6-194.5
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=100
capturing 7s
capture: 18448384 bytes, ~27303 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27303 kbit/s, decode errors 1
picture brightness=100: 250.5 32.4 295.3 247.0 254.0
  picture brightness=100: Y 250.5, saturation 32.4, hue 295.3, Y 10-90% 247.0-254.0
[PASS] brightness +100: brighter (Y 119.6 -> 250.5)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=-100
capturing 7s
capture: 18513920 bytes, ~27232 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27232 kbit/s, decode errors 1
picture brightness=-100: 7.7 32.5 296.7 1.0 33.2
  picture brightness=-100: Y 7.7, saturation 32.5, hue 296.7, Y 10-90% 1.0-33.2
[PASS] brightness -100: darker (Y 119.6 -> 7.7)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,saturation=-100
capturing 7s
capture: 18579456 bytes, ~27328 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27328 kbit/s, decode errors 1
picture brightness=0,saturation=-100: 131.8 0.0 0.0 89.0 213.0
  picture brightness=0,saturation=-100: Y 131.8, saturation 0.0, hue 0.0, Y 10-90% 89.0-213.0
[PASS] saturation -100: no colour (saturation 31.9 -> 0.0)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=100
capturing 7s
capture: 18841600 bytes, ~27545 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27545 kbit/s, decode errors 1
picture saturation=100: 119.0 61.2 294.9 71.2 198.6
  picture saturation=100: Y 119.0, saturation 61.2, hue 294.9, Y 10-90% 71.2-198.6
[PASS] saturation +100: more colour (saturation 31.9 -> 61.2)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0,contrast=100
capturing 7s
capture: 19038208 bytes, ~27333 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27333 kbit/s, decode errors 1
picture saturation=0,contrast=100: 212.5 31.5 294.5 162.5 254.0
  picture saturation=0,contrast=100: Y 212.5, saturation 31.5, hue 294.5, Y 10-90% 162.5-254.0
[PASS] contrast +100: levels further from black (bright picture, the top clipped) (10% 76.6 -> 162.5, 90% 194.5 -> 254.0)
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=-100
capturing 7s
capture: 18579456 bytes, ~27162 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27162 kbit/s, decode errors 0
picture contrast=-100: 16.0 32.7 295.9 16.0 16.0
  picture contrast=-100: Y 16.0, saturation 32.7, hue 295.9, Y 10-90% 16.0-16.0
[PASS] contrast -100: narrower luma spread (spread 117.9 -> 0)
$ sh -c v4l2-ctl -d /dev/elgato-gchd -l | grep -E '^ *hue ' | grep -v inactive
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=slider
[PASS] hue control active
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=0,hue=90
capturing 7s
capture: 18579456 bytes, ~27497 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27497 kbit/s, decode errors 1
picture contrast=0,hue=90: 123.8 31.5 326.3 82.2 201.8
  picture contrast=0,hue=90: Y 123.8, saturation 31.5, hue 326.3, Y 10-90% 82.2-201.8
[PASS] hue +90: colours shifted (hue 296.2 -> 326.3)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=-90
capturing 7s
capture: 18710528 bytes, ~27521 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27521 kbit/s, decode errors 1
picture hue=-90: 131.1 32.7 264.8 86.8 213.8
  picture hue=-90: Y 131.1, saturation 32.7, hue 264.8, Y 10-90% 86.8-213.8
[PASS] hue -90: colours shifted (hue 296.2 -> 264.8)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=0
capturing 10s
during capture: v4l2-ctl -d /dev/elgato-gchd -c saturation=-100
capture: 28848128 bytes, ~27338 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27338 kbit/s, decode errors 1
$ kcount encoder restart
0
[PASS] no encoder restart for a picture change
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0
--- kernel messages
[42577.354147] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110081 comm=v4l2-ctl
[42577.361804] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110084 comm=v4l2-ctl
[42577.367618] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110093 comm=bash
[42577.385955] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[42577.385963] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42577.385966] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42577.385970] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42578.465233] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42578.483807] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42578.484047] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42578.485488] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42578.486334] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42578.486897] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42578.489861] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42578.490993] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.491341] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.491860] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.492155] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.492489] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.492816] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.493109] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.493418] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.493732] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.494122] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.495189] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.495667] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.496071] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.496380] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.496714] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.497011] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.523261] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42578.539171] elgato_gchd 1-2:1.0: START poll=155 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42578.539609] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42578.859152] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42578.878513] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42578.897503] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42578.917751] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42578.937613] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42587.797262] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110178 comm=v4l2-ctl
[42587.802901] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110187 comm=bash
[42587.820400] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42587.820412] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42587.820415] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42587.820419] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42588.988441] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42589.007622] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42589.007954] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42589.009077] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42589.009599] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42589.010479] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42589.013566] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42589.014316] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.014693] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.015000] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.015305] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.015901] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.016309] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.016651] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.016958] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.017250] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.017569] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.017880] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.018180] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.018482] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.018811] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.019104] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.019408] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.045601] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.077471] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42589.079857] elgato_gchd 1-2:1.0: START poll=208 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42589.080288] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42589.396623] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42589.416011] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42589.435757] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42589.455186] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42589.474912] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42597.750174] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110261 comm=v4l2-ctl
[42597.755732] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110270 comm=bash
[42597.777670] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42597.777677] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42597.777679] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42597.777684] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42598.937156] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42598.952324] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42598.952598] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42598.953816] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42598.954475] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42598.954943] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42598.958458] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42598.959189] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.959502] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.959783] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.960585] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.961165] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.962005] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.962540] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.962926] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.963302] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.963799] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.964181] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.964580] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.964973] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.965469] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.965919] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.966306] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42598.993872] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42599.023581] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42599.024484] elgato_gchd 1-2:1.0: START poll=203 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42599.025263] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42599.340915] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42599.361120] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42599.380562] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42599.400562] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42599.419123] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42607.617710] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110345 comm=v4l2-ctl
[42607.622665] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110354 comm=bash
[42607.641897] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42607.641903] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42607.641905] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42607.641909] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42608.776771] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42608.794128] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42608.794388] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42608.796512] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42608.796941] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42608.797544] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42608.800080] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42608.800889] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.801190] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.801518] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.801827] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.802134] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.802465] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.802795] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.803105] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.803434] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.803769] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.804200] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.804650] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.804969] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.805258] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.805586] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.805898] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.832823] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.865928] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42608.866233] elgato_gchd 1-2:1.0: START poll=201 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42608.866701] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42609.183755] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42609.202882] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42609.223841] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42609.242583] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42609.262684] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42617.509957] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110432 comm=v4l2-ctl
[42617.515303] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110441 comm=bash
[42617.534080] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42617.534088] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42617.534091] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42617.534096] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42618.587391] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42618.601620] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42618.601861] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42618.603566] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42618.604238] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42618.604910] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42618.607588] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42618.608234] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.608506] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.608778] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.609030] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.609274] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.609570] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.609832] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.610091] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.610334] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.610617] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.610874] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.611157] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.611416] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.611714] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.611995] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.612282] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.634441] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.659988] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42618.673783] elgato_gchd 1-2:1.0: START poll=254 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42618.674176] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42618.994553] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42619.014061] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42619.033123] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42619.053920] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42619.073585] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42627.993917] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110515 comm=v4l2-ctl
[42628.005283] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110525 comm=bash
[42628.021024] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42628.021031] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42628.021033] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42628.021038] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42629.038988] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42629.053345] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42629.053572] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42629.055732] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42629.056359] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42629.056745] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42629.059209] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42629.059874] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.060123] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.060374] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.060648] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.060913] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.061151] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.061413] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.061712] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.061990] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.062238] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.062510] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.062772] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.063032] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.063277] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.063579] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.063837] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.086201] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.111781] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42629.125407] elgato_gchd 1-2:1.0: START poll=254 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42629.125800] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42629.445608] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42629.464280] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42629.483984] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42629.504761] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42629.523763] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42638.719181] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110606 comm=v4l2-ctl
[42638.726058] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110615 comm=bash
[42638.744298] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42638.744303] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42638.744305] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42638.744312] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42639.885516] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42639.900966] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42639.901275] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42639.902473] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42639.903036] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42639.903760] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42639.907261] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42639.908375] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.908809] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.909096] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.909379] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.909681] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.909984] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.910279] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.910602] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.910918] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.911235] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.911549] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.911855] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.912157] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.912468] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.912757] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.913034] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.937881] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.966698] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42639.973007] elgato_gchd 1-2:1.0: START poll=222 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42639.973440] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42640.289861] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42640.309415] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42640.328698] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42640.348779] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42640.367906] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42648.419280] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110692 comm=v4l2-ctl
[42648.423021] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110697 comm=v4l2-ctl
[42648.428890] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110706 comm=bash
[42648.448219] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[42648.448223] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42648.448226] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42648.448229] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42649.575621] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42649.592448] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42649.592674] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42649.594189] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42649.595143] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42649.595784] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42649.598365] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42649.599122] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.599428] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.599718] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.599994] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.600275] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.600556] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.600835] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.601116] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.601399] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.601686] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.602005] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.602316] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.602646] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.602950] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.603282] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.603621] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.629060] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.659153] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42649.664621] elgato_gchd 1-2:1.0: START poll=219 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42649.665049] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42649.986157] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42650.004902] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42650.024577] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42650.045809] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42650.064194] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42658.879942] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110778 comm=v4l2-ctl
[42658.885821] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110787 comm=bash
[42658.904060] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42658.904068] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42658.904072] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42658.904077] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42660.011861] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42660.027324] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42660.027548] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42660.029620] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42660.030247] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42660.030792] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42660.033333] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42660.034068] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.034399] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.034712] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.035028] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.035331] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.035645] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.035987] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.036280] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.036584] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.036863] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.037135] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.037436] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.037742] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.038028] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.038344] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.038639] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.062992] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.093305] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42660.099546] elgato_gchd 1-2:1.0: START poll=220 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42660.099979] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42660.418601] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42660.438341] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42660.457452] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42660.477566] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42660.496928] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42669.103782] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110859 comm=v4l2-ctl
[42669.439985] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110875 comm=bash
[42669.456716] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf5e
[42669.456721] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42669.456728] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42669.456732] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42670.582831] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42670.599509] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42670.599726] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42670.601652] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42670.602159] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42670.602704] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42670.605467] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42670.606134] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.606408] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.606695] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.606994] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.607276] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.607575] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.607861] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.608143] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.608468] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.608752] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.609023] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.609318] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.609624] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.609910] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.610189] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.610494] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.634342] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.665909] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42670.671650] elgato_gchd 1-2:1.0: START poll=218 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42670.672069] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42670.989462] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42671.009401] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42671.029003] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42671.048590] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42671.068066] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42673.452707] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110878 comm=v4l2-ctl
[42681.994257] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110924 comm=v4l2-ctl

=== component: bitrate: VBR, limits, per output size, change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 10s
capture: 28782592 bytes, ~27384 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27384 kbit/s, decode errors 1
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=10000000
capturing 10s
capture: 9875456 bytes, ~9509 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~9509 kbit/s, decode errors 1
[PASS] VBR at the lowest: lower than CBR at the highest (VBR 9509, CBR 27384 kbit/s)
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
capture: 37158912 bytes, ~38401 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 7
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~38401 kbit/s, decode errors 7
$ v video_bitrate
24250000
[PASS] bitrate changed while capturing
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111118 comm=bash
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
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
elgato_gchd 1-2:1.0: START poll=184 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111121 comm=v4l2-ctl
elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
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
elgato_gchd 1-2:1.0: START poll=188 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: component output now 0
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=224 bytes=14680064 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111159 comm=v4l2-ctl
[PASS] encoder restarted for it
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=26250000
--- kernel messages
[42682.643216] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110943 comm=v4l2-ctl
[42682.651174] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110948 comm=v4l2-ctl
[42682.655815] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110953 comm=v4l2-ctl
[42682.660865] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110963 comm=bash
[42682.679337] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42682.679343] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42682.679346] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42682.679351] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42683.828157] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42683.843311] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42683.843528] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42683.844989] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42683.845639] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42683.846156] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42683.849218] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42683.849936] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.850210] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.850534] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.850810] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.851091] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.851377] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.851667] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.851936] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.852220] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.852533] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.852843] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.853149] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.853763] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.854639] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.854940] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.855235] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.885717] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42683.915569] elgato_gchd 1-2:1.0: START poll=187 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42683.915988] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42684.235904] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42684.255056] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42684.274900] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42684.294632] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42684.313941] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42695.012594] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=110998 comm=v4l2-ctl
[42695.018491] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111007 comm=bash
[42695.045313] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42695.045326] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42695.045330] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42695.045337] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42696.297459] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42696.315764] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42696.316118] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42696.317491] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42696.318159] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42696.318690] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42696.321814] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42696.322758] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.323060] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.323360] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.323718] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.324015] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.324341] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.324655] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.324975] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.325301] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.325622] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.325916] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.326264] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.326596] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.326881] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.327185] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.327588] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.365370] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42696.387995] elgato_gchd 1-2:1.0: START poll=164 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42696.388483] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42696.711090] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42696.795264] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42696.862525] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42696.930914] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42696.956309] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42707.263856] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111046 comm=v4l2-ctl
[42707.268050] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111050 comm=v4l2-ctl
[42707.270021] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111052 comm=v4l2-ctl
[42707.272042] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111054 comm=v4l2-ctl
[42707.276715] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111059 comm=v4l2-ctl
[42707.279032] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111062 comm=v4l2-ctl
[42707.283809] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111067 comm=v4l2-ctl
[42707.288076] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111072 comm=v4l2-ctl
[42707.291913] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111077 comm=v4l2-ctl
[42707.294884] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111081 comm=v4l2-ctl
[42707.300976] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111085 comm=v4l2-ctl
[42707.305495] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111090 comm=v4l2-ctl
[42707.309157] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111094 comm=v4l2-ctl
[42707.316734] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111099 comm=v4l2-ctl
[42707.320321] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111103 comm=v4l2-ctl
[42707.655152] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111118 comm=bash
[42707.676358] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42707.676363] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42707.676366] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42707.676370] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42708.957630] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42708.972842] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42708.973063] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42708.974035] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42708.974610] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42708.975109] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42708.978840] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42708.979646] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.980017] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.980343] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.980671] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.981076] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.981446] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.981955] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.982280] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.982701] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.983017] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.983361] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.983692] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.984016] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.984340] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.984657] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42708.984973] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42709.015680] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42709.045023] elgato_gchd 1-2:1.0: START poll=184 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42709.045511] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42709.364318] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42709.384028] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42709.403349] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42709.423757] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42709.443028] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42712.659131] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111121 comm=v4l2-ctl
[42712.671176] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[42713.470026] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42713.470276] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42713.471464] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42713.472083] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42713.472721] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42713.473631] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.473951] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.474232] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.474678] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.474957] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.475266] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.475871] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42713.477189] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.477552] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.477833] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.478115] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.478690] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.478999] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.479504] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.479826] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.480114] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.480714] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.481037] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.481832] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.482334] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.483028] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.483545] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.483937] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.513956] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42713.542078] elgato_gchd 1-2:1.0: START poll=188 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42713.542642] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42713.542647] elgato_gchd 1-2:1.0: component output now 0
[42713.863064] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42713.883882] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42713.905564] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42713.926919] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42713.947571] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42724.270754] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111159 comm=v4l2-ctl
[42724.604076] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111171 comm=v4l2-ctl

=== component: source mode change while capturing
[SKIP] only one mode of the 60 Hz (NTSC) source
--- kernel messages


=== component: audio gain measured
[SKIP] needs: tone
--- kernel messages


=== component: H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=H264
capturing 6s
capture: 14856192 bytes, ~19808 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=120000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=120000/1001  ~19808 kbit/s, decode errors 1
$ ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 /home/ff5/gchd-test-logs/suite-component-deep-20261130-001023/component-H_264_format_-11502.ts
h264
[PASS] H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[42726.653905] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111231 comm=v4l2-ctl
[42726.662450] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111241 comm=bash
[42726.679999] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42726.680004] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42726.680007] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42726.680010] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42727.733388] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42727.748177] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42727.748493] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42727.749664] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42727.750313] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42727.751053] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42727.754113] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42727.754867] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.755124] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.755403] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.755689] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.756435] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.756889] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.757173] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.757463] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.757748] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.758012] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.758308] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.758600] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.758885] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.759164] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.759445] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.759743] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.783537] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.810451] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42727.820371] elgato_gchd 1-2:1.0: START poll=238 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42727.820760] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42728.140634] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42728.159622] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42728.178591] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42728.199823] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42728.218970] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42734.432897] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111273 comm=v4l2-ctl

=== component: close and reopen
capturing 4s
capture: 8568832 bytes, ~27392 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27392 kbit/s, decode errors 1
[PASS] first capture
capturing 4s
capture: 8568832 bytes, ~27763 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27763 kbit/s, decode errors 1
[PASS] second capture right after
capturing 4s
capture: 8699904 bytes, ~27446 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27446 kbit/s, decode errors 1
[PASS] third capture
--- kernel messages
[42735.086728] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111298 comm=bash
[42735.119401] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42735.119410] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42735.119415] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42735.119420] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42736.166988] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42736.182102] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42736.182584] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42736.184301] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42736.185212] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42736.185890] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42736.188021] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42736.188888] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.189146] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.189685] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.189942] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.190222] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.190792] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.191058] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.191476] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.191762] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.192023] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.192280] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.192847] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.193095] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.193816] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.194079] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.194525] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.216597] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.242014] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42736.254183] elgato_gchd 1-2:1.0: START poll=244 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42736.254750] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42736.574862] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42736.594202] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42736.613430] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42736.633899] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42736.653559] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42740.430883] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111340 comm=bash
[42740.444463] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[42740.444469] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42740.444472] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42740.444476] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42741.513097] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42741.528000] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42741.528194] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42741.529645] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42741.530247] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42741.530754] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42741.533930] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42741.534638] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.534890] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.535151] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.535637] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.535884] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.536132] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.536554] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.536795] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.537184] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.537841] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.538227] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.538639] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.538890] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.539136] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.539673] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.539933] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.568920] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42741.600161] elgato_gchd 1-2:1.0: START poll=182 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42741.600962] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42741.917458] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42741.936786] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42741.956882] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42741.976760] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42741.996589] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42746.779983] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111382 comm=bash
[42746.796535] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42746.796542] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42746.796545] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42746.796549] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42747.840114] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42747.854189] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42747.854531] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42747.856097] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42747.857122] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42747.857564] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42747.860177] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42747.860895] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.861150] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.861474] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.861739] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.862016] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.862272] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.862561] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.862822] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.863103] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.863362] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.863656] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.863934] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.864221] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.864557] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.864851] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.865105] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.889982] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.916720] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42747.926301] elgato_gchd 1-2:1.0: START poll=237 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42747.926698] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42748.247063] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42748.266415] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42748.285305] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42748.305818] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42748.324313] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: signal lost and back while capturing
PROMPT: A window 'Elgato Component' shows the source. Pull the green (Y) component cable now and leave it out.
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111450 comm=read_thread
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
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
elgato_gchd 1-2:1.0: START poll=185 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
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
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111450 comm=read_thread elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58 elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=185 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: input 1: signal lost; detecting again elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111488 comm=v4l2-ctl elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf58 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=176 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58 elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
[PASS] The picture came back by itself after the cable was put back?
--- kernel messages
[42753.270875] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111450 comm=read_thread
[42753.289138] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42753.289145] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42753.289148] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42753.289153] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42754.519100] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42754.538361] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42754.538595] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42754.540092] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42754.540704] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42754.541682] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42754.544432] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42754.545234] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.545804] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.546189] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.546553] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.546878] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.547233] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.547619] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.547987] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.548366] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.548698] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.549021] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.549363] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.549741] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.550064] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.550468] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.550813] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.576859] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42754.610523] elgato_gchd 1-2:1.0: START poll=185 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42754.611018] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42754.930481] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42754.950067] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42754.969573] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42754.989740] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42755.008307] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42761.552522] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42762.379216] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[42762.395309] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[42763.055950] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42763.055958] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42763.335470] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42763.335478] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42763.619912] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42763.619922] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42763.891002] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42763.891008] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42764.171039] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42764.171046] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42764.475058] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42764.475085] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42764.783687] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42764.783716] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42765.089394] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42765.089414] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42765.387811] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42765.387832] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42765.657078] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42765.657086] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42765.943191] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42766.227073] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42766.529530] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42766.847377] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42767.147792] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42767.450550] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42767.746141] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42768.054839] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42768.344217] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42768.344227] gchd_detection_worker: 8 callbacks suppressed
[42768.344229] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42768.653199] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42768.653205] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42768.974144] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42768.974152] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42769.282212] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42769.282233] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42769.434790] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111488 comm=v4l2-ctl
[42769.558146] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42769.558153] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42769.889889] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42769.889905] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42770.201739] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42770.201747] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42770.527746] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42770.527760] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42770.837344] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42770.837351] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42771.151196] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42771.151217] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42771.453467] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42771.725202] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42772.024920] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42772.306517] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42772.604553] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42772.905302] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42773.211794] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42773.529687] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42773.529706] gchd_detection_worker: 7 callbacks suppressed
[42773.529711] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42773.820518] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42773.820527] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42774.149378] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42774.149388] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42774.462609] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42774.462617] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42774.741004] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42774.741010] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42775.020728] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42775.020735] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42775.332664] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42775.332681] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42775.647208] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42775.647220] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42775.940520] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42775.940533] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42776.247393] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42776.247407] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[42776.554880] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42776.841533] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42777.156421] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42777.461812] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf59
[42777.737295] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb49a raw6867=0xbf58
[42778.054491] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42778.054506] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42778.054513] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42778.054524] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42779.170049] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42779.189667] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42779.189896] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42779.191149] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42779.191721] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42779.192279] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42779.193310] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.193627] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.194022] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.194355] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.194683] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.195004] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.195311] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.195636] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42779.196402] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.196694] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.196998] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.197338] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.197687] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.198006] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.198543] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.198922] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.199332] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.199737] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.200130] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.200558] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.200934] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.201349] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.201806] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.202178] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.232049] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42779.262015] elgato_gchd 1-2:1.0: START poll=176 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42779.262539] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42779.570695] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42779.580871] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42779.600017] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42779.620325] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42779.639270] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42779.658568] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: USB unplugged while capturing
PROMPT: A window 'Elgato Component' shows the source. Unplug the Elgato's USB cable from the computer, wait 5 s, plug it in again.
[PASS] device back after the replug
$ cur_input
1
[PASS] input kept after the replug
capturing 6s
capture: 15241216 bytes, ~27270 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27270 kbit/s, decode errors 1
[PASS] capture after the replug
--- kernel messages
[42798.251367] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111548 comm=read_thread
[42798.266624] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf5e
[42798.266628] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42798.266629] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42798.266634] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42799.306872] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42799.324467] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42799.324732] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42799.325673] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42799.326291] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42799.326727] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42799.330399] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42799.331116] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.331434] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.331728] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.332038] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.332754] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.333559] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.333900] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.334196] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.334487] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.334766] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.335039] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.335365] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.335687] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.335980] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.336277] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.336578] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.359430] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.387059] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[42799.396664] elgato_gchd 1-2:1.0: START poll=236 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[42799.397068] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42799.716871] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42799.736513] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42799.755435] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42799.775782] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42799.794558] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42815.293047] usb 1-2: USB disconnect, device number 38
[42820.933723] usb 1-2: new high-speed USB device number 39 using xhci_hcd
[42821.320979] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[42821.320988] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[42821.320991] usb 1-2: Product: GameCapture HD
[42821.320993] usb 1-2: Manufacturer: Elgato
[42821.320994] usb 1-2: SerialNumber: 04107F1267
[42821.322403] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[42821.325115] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[42821.353355] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111656 comm=v4l_id
[42821.355057] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[42821.355401] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[42821.355818] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42821.355838] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42821.356617] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42821.356659] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42821.356676] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42821.356690] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42821.356717] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42821.356745] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42822.423257] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111671 comm=read_thread
[42822.423329] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[42822.670001] elgato_gchd 1-2:1.0: transcoder defaults loaded
[42822.736309] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[42822.750459] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf58
[42822.750463] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42822.750466] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42822.750471] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42823.541587] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[42824.008988] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42824.008997] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42824.009001] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42824.009007] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42825.060326] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42825.075957] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42825.076530] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42825.077832] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42825.078483] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42825.079033] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42825.081853] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0000 ack=1
[42825.082634] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.082903] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.083169] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.083703] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.083989] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.084414] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.084705] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.084982] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.085452] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.085738] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.086011] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.086465] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.086763] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.087060] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.087600] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.087880] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.113112] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.141544] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[42825.148015] elgato_gchd 1-2:1.0: START poll=222 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0010 ack=1
[42825.148509] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42825.460163] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[42825.469295] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42825.488990] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42825.508053] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42825.527921] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42825.546656] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[42835.502910] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111702 comm=v4l2-ctl
[42835.509533] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111712 comm=bash
[42835.532629] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[42835.532637] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[42835.532641] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[42835.532647] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[42836.660444] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[42836.681393] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[42836.681733] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[42836.682904] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[42836.683664] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[42836.684524] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[42836.687552] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[42836.688798] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.689645] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.690169] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.690682] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.691131] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.691828] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.692289] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.692806] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.693650] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.694273] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.694924] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.695403] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.696027] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.696604] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.697289] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.697900] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.730483] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[42836.753660] elgato_gchd 1-2:1.0: START poll=166 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[42836.754186] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[42837.073399] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[42837.092859] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[42837.112586] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[42837.132576] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[42837.151775] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: settings kept after a replug and a driver reload
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=0,brightness=20,saturation=-30,analog_audio_gain_db=-3
PROMPT: Unplug the Elgato's USB cable, wait 3 s, plug it in again.
$ c_state
input=1 allow=0 20 -30 -3
[PASS] kept after a replug
$ c_state
input=1 allow=0 20 -30 -3
[PASS] kept after the driver was loaded again
$ v4l2-ctl -d /dev/video0 -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/video0 -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/video0 -c video_bitrate_mode=1,video_bitrate=11250000
--- kernel messages
[42843.816985] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111762 comm=v4l2-ctl
[42847.673892] usb 1-2: USB disconnect, device number 39
[42853.604347] usb 1-2: new high-speed USB device number 40 using xhci_hcd
[42853.995165] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[42853.995178] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[42853.995193] usb 1-2: Product: GameCapture HD
[42853.995196] usb 1-2: Manufacturer: Elgato
[42853.995210] usb 1-2: SerialNumber: 04107F1267
[42853.998677] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[42854.000963] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[42854.016828] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111776 comm=v4l_id
[42854.018128] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[42854.019102] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[42854.019487] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42854.019498] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42854.019841] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42854.019871] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42854.019881] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42854.019889] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42854.020328] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42854.020353] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[42861.158013] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111783 comm=v4l2-ctl
[42861.161686] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111786 comm=v4l2-ctl
[42861.164174] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111789 comm=v4l2-ctl
[42861.166487] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111792 comm=v4l2-ctl
[42861.169813] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111795 comm=v4l2-ctl
[42861.182152] usbcore: deregistering interface driver elgato_gchd
[42861.247266] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[42861.247289] usbcore: registered new interface driver elgato_gchd
[42863.309293] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111843 comm=v4l2-ctl
[42863.316027] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111850 comm=v4l2-ctl
[42863.318495] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111852 comm=v4l2-ctl

=== component: v4l2-compliance
$ grep -E ^Total /home/ff5/gchd-test-logs/suite-component-deep-20261130-001023/compliance-component.txt
Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
[PASS] v4l2-compliance: 0 failures
--- kernel messages
[42864.053547] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053732] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053757] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053762] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053767] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053772] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053777] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053781] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053786] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053791] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053796] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053801] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053806] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053810] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053815] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053820] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053825] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053829] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053834] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053838] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053846] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053851] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053856] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053865] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053870] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053875] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053894] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053900] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053904] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053909] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053913] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053918] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053923] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053928] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053933] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053937] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053942] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053947] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053952] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053959] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053964] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053970] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053976] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053980] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053985] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053989] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053994] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.053999] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054003] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054008] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054012] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054017] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054022] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054027] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054031] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054036] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054044] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054049] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054054] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054059] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054064] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054069] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054079] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054083] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054088] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054093] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054097] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054103] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054110] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054115] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054120] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054125] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054129] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054134] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054142] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054147] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054152] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054156] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054162] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054168] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054173] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054180] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054185] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054191] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054196] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054202] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054209] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054214] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054218] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054223] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054228] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054232] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054237] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054244] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054249] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054254] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054259] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054265] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054271] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054278] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054283] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.054588] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[42864.054655] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[42864.054665] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[42864.054688] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.054693] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[42864.054712] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[42864.054718] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[42864.054737] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[42864.054743] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[42864.054761] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.054767] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[42864.054785] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[42864.054791] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[42864.054809] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.054815] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[42864.054834] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[42864.054839] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[42864.054858] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[42864.054873] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[42864.054900] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[42864.054909] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[42864.054926] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.054933] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[42864.054950] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[42864.054964] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[42864.054981] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[42864.054994] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[42864.055011] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[42864.055061] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[42864.055093] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.055249] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[42864.055278] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[42864.055289] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[42864.055317] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[42864.055328] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[42864.055355] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[42864.055363] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[42864.055389] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.055396] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[42864.055426] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[42864.055434] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[42864.055460] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[42864.055468] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[42864.055494] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[42864.055521] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[42864.055549] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.055558] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[42864.055584] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[42864.055594] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[42864.055620] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[42864.055631] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[42864.055657] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[42864.059439] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.059509] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.059516] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.059581] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.059588] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[42864.059604] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.060718] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.060776] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.060790] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.060834] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.060839] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[42864.060857] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[42864.063407] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.063452] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.063458] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.063494] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.063499] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[42864.063511] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[42864.065381] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.065427] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.065433] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.065472] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.065476] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.065479] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[42864.065489] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[42864.065524] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.065527] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[42864.065530] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance
[42864.065532] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[42864.065542] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=111870 comm=v4l2-compliance

=== gchd-test summary
test: component (deep)
device: USB 0fd9:005d; driver: 0.5.25
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.4.5 (2026-11-29)
built: 1310d1e Merge fix/compliance-allow: bitrate range after a detection wi
PASS | component | capture at the source size, DV timings (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | component | capture at the source size, DV timings (720p60) | DV timings: 720 lines, progressive
PASS | component | output sizes (720p60) | 640x480 offered
PASS | component | output sizes (720p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (720p60) | 480x360 offered
PASS | component | output sizes (720p60) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | Allow 50/60 fps (720p60) | stream 1280x720 [0-9/]+ progressive
FAIL | component | Allow 50/60 fps (720p60) | off: 30 pictures per second counted (59.9 frames/s, 59.9 pictures/s)
PASS | component | Allow 50/60 fps (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | component | Allow 50/60 fps (720p60) | on: 60 pictures per second counted (59.7 frames/s, 59.7 pictures/s)
PASS | component | bitrate: CBR measured (720p60) | CBR 26250 kbit/s measured (27424 kbit/s)
PASS | component | picture settings measured | brightness +100: brighter (Y 119.6 -> 250.5)
PASS | component | picture settings measured | brightness -100: darker (Y 119.6 -> 7.7)
PASS | component | picture settings measured | saturation -100: no colour (saturation 31.9 -> 0.0)
PASS | component | picture settings measured | saturation +100: more colour (saturation 31.9 -> 61.2)
PASS | component | picture settings measured | contrast +100: levels further from black (bright picture, the top clipped) (10% 76.6 -> 162.5, 90% 194.5 -> 254.0)
PASS | component | picture settings measured | contrast -100: narrower luma spread (spread 117.9 -> 0)
PASS | component | picture settings measured | hue control active
PASS | component | picture settings measured | hue +90: colours shifted (hue 296.2 -> 326.3)
PASS | component | picture settings measured | hue -90: colours shifted (hue 296.2 -> 264.8)
PASS | component | picture settings measured | no encoder restart for a picture change
PASS | component | bitrate: VBR, limits, per output size, change while capturing | VBR at the lowest: lower than CBR at the highest (VBR 9509, CBR 27384 kbit/s)
PASS | component | bitrate: VBR, limits, per output size, change while capturing | above the highest: refused or limited
PASS | component | bitrate: VBR, limits, per output size, change while capturing | below the lowest: refused or limited
PASS | component | bitrate: VBR, limits, per output size, change while capturing | 480x360 kept its bitrate
PASS | component | bitrate: VBR, limits, per output size, change while capturing | source size kept its bitrate
PASS | component | bitrate: VBR, limits, per output size, change while capturing | bitrate changed while capturing
PASS | component | bitrate: VBR, limits, per output size, change while capturing | encoder restarted for it
SKIP | component | source mode change while capturing | only one mode of the 60 Hz (NTSC) source
SKIP | component | audio gain measured | needs: tone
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
PASS | component | v4l2-compliance | v4l2-compliance: 0 failures
PASS: 41  FAIL: 1  WARN: 0  SKIP: 2
