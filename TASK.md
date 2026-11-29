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

## Hardware test (maintainer)

1. A quick look at the two Allow 50/60 fps captures (720p60) of your
   last run, the option off first, then on: frames per second, then
   pictures per second (repeated frames apart):

```sh
cd ~ && git -C elgato-gchd fetch origin
rm -rf gchd-tests && mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
for f in $(ls -tr ~/gchd-test-logs/suite-component-deep-20261129-230951/*Allow*720p60*.ts); do bash -c '. ~/gchd-tests/lib/measure.sh; echo "$1: $(picture_rate "$1")"' _ "$f"; done
```

2. Then component deep with 0.5.25 (`fix/compliance-allow`, suite
   0.4.4), and HDMI deep:

```sh
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch fix/compliance-allow component deep
bash gchd-tests/gchd-test hdmi deep
```

Paste the output of 1 and the summaries.

## Maintainer comments

I ran a shortened component deep test with same problems on "allow 50/60fps". I checked on Windows and it does report the output being 30p. The bitrate lowers to max 15.0 Mbit/s and min 4 Mbit/s.

== development (--repo): installing the driver of /home/ff5/elgato-gchd (fix/compliance-allow) before the test
commit: b1290eb Bitrate range after a detection without capture (VIDIOC_S_INPU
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
   - This kernel never originally had a module by this name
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
gchd-test component deep 20261129-235353; suite 0.4.4 (2026-11-29); device /dev/elgato-gchd USB 0fd9:005d; driver 0.5.25; kernel 6.8.0-146-generic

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
capture: 22118400 bytes, ~27477 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27477 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1280 	Active height: 720 	Total width: 1650 	Total height: 750 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (60.00 frames per second) 	Horizontal frontporch: 110 	Horizontal sync: 40 	Horizontal backporch: 220 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 20 	Standards: CTA-861 	CTA-861 VIC: 4 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 720 lines, progressive
--- kernel messages
[41535.882917] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104629 comm=v4l2-ctl
[41535.892493] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104639 comm=bash
[41535.915714] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41535.915720] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41535.915723] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41535.915727] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41536.997057] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41537.020336] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41537.020711] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41537.022108] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41537.023007] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41537.023710] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41537.026696] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[41537.027823] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.028265] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.028706] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.029203] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.029663] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.030292] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.030807] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.031261] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.031770] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.032217] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.032586] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.032915] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.033323] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.033634] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.033944] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.034277] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.060920] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41537.092514] elgato_gchd 1-2:1.0: START poll=199 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[41537.093052] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41537.411819] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41537.431644] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41537.451099] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41537.471595] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41537.490849] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41545.861527] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104685 comm=v4l2-ctl

=== component: output sizes (720p60)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9875456 bytes, ~11958 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 0
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~11958 kbit/s, decode errors 0
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 1699840 bytes, ~2122 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 2
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~2122 kbit/s, decode errors 2
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[41546.498593] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104705 comm=v4l2-ctl
[41546.511202] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104708 comm=v4l2-ctl
[41546.530934] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104721 comm=bash
[41546.547566] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41546.547570] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41546.547573] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41546.547576] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41547.550450] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41547.564935] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41547.565200] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41547.566661] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41547.567566] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41547.567964] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41547.570885] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[41547.571558] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.571815] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.572105] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.572404] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.572677] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.572927] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.573260] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.573563] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.573816] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.574105] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.574525] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.575065] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.575375] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.575658] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.575931] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.576287] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.599594] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.628114] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41547.636942] elgato_gchd 1-2:1.0: START poll=228 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0152 ack=0
[41547.637259] elgato_gchd 1-2:1.0: START poll=229 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0152 ack=1
[41547.637691] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41547.974263] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[41547.974410] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41548.021237] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41548.067360] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41548.112473] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41548.155747] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41555.850990] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104764 comm=v4l2-ctl
[41555.854177] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104767 comm=v4l2-ctl
[41555.869002] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=104780 comm=bash
[41555.891272] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41555.891279] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41555.891283] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41555.891289] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41557.066059] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41557.081378] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41557.081587] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41557.083141] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41557.083719] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41557.084211] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41557.087295] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41557.088031] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.088345] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.088616] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.088899] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.089239] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.089527] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.089811] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.090106] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.090393] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.090649] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.090938] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.091237] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.091578] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.091854] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.092143] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.092440] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.121374] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.153288] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41557.153819] elgato_gchd 1-2:1.0: START poll=201 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41557.154609] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41557.728578] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[41557.728734] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41558.000358] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41558.269852] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41558.536075] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41558.794016] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41565.631558] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105216 comm=v4l2-ctl

=== component: Allow 50/60 fps (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=0
capturing 8s
capture: 9678848 bytes, ~12023 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~12023 kbit/s, decode errors 1
[PASS] stream 1280x720 [0-9/]+ progressive
frames/s none, pictures/s (not repeats) none
[FAIL] off: 30 pictures per second counted (none frames/s, none pictures/s)
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=1
capturing 8s
capture: 22241280 bytes, ~27346 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27346 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
frames/s none, pictures/s (not repeats) none
[FAIL] on: 60 pictures per second counted (none frames/s, none pictures/s)
--- kernel messages
[41566.319409] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105235 comm=v4l2-ctl
[41566.324863] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105240 comm=v4l2-ctl
[41566.331252] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105250 comm=bash
[41566.346122] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41566.346127] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41566.346129] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41566.346133] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41567.446200] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41567.462324] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41567.462534] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41567.463472] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41567.464031] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41567.464658] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41567.468219] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41567.468890] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.469314] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.469598] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.469904] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.470434] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.470704] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.470978] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.471279] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.471556] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.471829] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.472241] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.472526] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.472812] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.473341] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.473629] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.473917] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.499188] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.531447] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41567.534612] elgato_gchd 1-2:1.0: START poll=210 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41567.535120] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41567.875074] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41567.917464] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41567.967131] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41568.013119] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41568.055302] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41576.020918] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105296 comm=v4l2-ctl
[41576.027664] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105306 comm=bash
[41576.048458] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41576.048463] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41576.048466] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41576.048470] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41577.106684] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41577.121701] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41577.121902] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41577.123392] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41577.124066] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41577.125016] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41577.127608] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41577.128363] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.128683] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.129001] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.129311] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.129603] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.129884] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.130185] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.130476] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.130764] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.131083] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.131364] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.131647] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.131960] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.132279] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.132625] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.132927] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.159486] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41577.193835] elgato_gchd 1-2:1.0: START poll=199 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41577.194328] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41577.513644] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41577.532880] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41577.552276] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41577.572362] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41577.595102] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: bitrate: CBR measured (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 12s
capture: 35655680 bytes, ~27400 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27400 kbit/s, decode errors 1
[PASS] CBR 26250 kbit/s measured (27400 kbit/s)
--- kernel messages
[41586.897223] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105368 comm=v4l2-ctl
[41586.903877] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105374 comm=v4l2-ctl
[41586.907767] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105376 comm=v4l2-ctl
[41586.913899] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105388 comm=bash
[41586.931492] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41586.931503] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41586.931507] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41586.931514] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41588.070929] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41588.087615] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41588.087837] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41588.088711] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41588.089260] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41588.089748] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41588.093555] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41588.094285] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.094672] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.095131] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.095620] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.096054] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.096413] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.096714] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.097189] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.097497] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.097773] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.098065] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.098367] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.098680] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.098984] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.099312] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.099624] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.125720] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.159580] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41588.159882] elgato_gchd 1-2:1.0: START poll=201 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41588.160419] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41588.478419] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41588.497881] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41588.518679] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41588.538367] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41588.557073] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: picture settings measured
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 18448384 bytes, ~27303 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27303 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 124.6 31.6 295.1 83.3 203.4
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 124.6, saturation 31.6, hue 295.1, Y 10-90% 83.3-203.4
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=100
capturing 7s
capture: 18644992 bytes, ~27258 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27258 kbit/s, decode errors 1
picture brightness=100: 249.3 32.4 295.6 242.3 254.0
  picture brightness=100: Y 249.3, saturation 32.4, hue 295.6, Y 10-90% 242.3-254.0
[PASS] brightness +100: brighter (Y 124.6 -> 249.3)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=-100
capturing 7s
capture: 19038208 bytes, ~27170 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27170 kbit/s, decode errors 1
picture brightness=-100: 7.6 32.3 296.7 1.0 32.0
  picture brightness=-100: Y 7.6, saturation 32.3, hue 296.7, Y 10-90% 1.0-32.0
[PASS] brightness -100: darker (Y 124.6 -> 7.6)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,saturation=-100
capturing 7s
capture: 18972672 bytes, ~27238 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27238 kbit/s, decode errors 1
picture brightness=0,saturation=-100: 131.8 0.0 0.0 89.0 213.0
  picture brightness=0,saturation=-100: Y 131.8, saturation 0.0, hue 0.0, Y 10-90% 89.0-213.0
[PASS] saturation -100: no colour (saturation 31.6 -> 0.0)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=100
capturing 7s
capture: 18841600 bytes, ~27545 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27545 kbit/s, decode errors 1
picture saturation=100: 117.5 60.8 295.1 70.3 194.1
  picture saturation=100: Y 117.5, saturation 60.8, hue 295.1, Y 10-90% 70.3-194.1
[PASS] saturation +100: more colour (saturation 31.6 -> 60.8)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0,contrast=100
capturing 7s
capture: 18251776 bytes, ~27180 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 2
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27180 kbit/s, decode errors 2
picture saturation=0,contrast=100: 212.4 32.1 295.0 163.1 254.0
  picture saturation=0,contrast=100: Y 212.4, saturation 32.1, hue 295.0, Y 10-90% 163.1-254.0
[FAIL] contrast +100: wider luma spread (spread 120.1 -> 90.9)
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=-100
capturing 7s
capture: 19103744 bytes, ~27263 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27263 kbit/s, decode errors 0
picture contrast=-100: 16.0 32.9 296.4 16.0 16.0
  picture contrast=-100: Y 16.0, saturation 32.9, hue 296.4, Y 10-90% 16.0-16.0
[PASS] contrast -100: narrower luma spread (spread 120.1 -> 0)
$ sh -c v4l2-ctl -d /dev/elgato-gchd -l | grep -E '^ *hue ' | grep -v inactive
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=slider
[PASS] hue control active
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=0,hue=90
capturing 7s
capture: 18956288 bytes, ~27379 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27379 kbit/s, decode errors 1
picture contrast=0,hue=90: 132.1 31.3 325.5 89.3 212.5
  picture contrast=0,hue=90: Y 132.1, saturation 31.3, hue 325.5, Y 10-90% 89.3-212.5
[PASS] hue +90: colours shifted (hue 295.1 -> 325.5)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=-90
capturing 7s
capture: 18710528 bytes, ~27521 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27521 kbit/s, decode errors 1
picture hue=-90: 124.4 33.1 265.7 74.8 211.1
  picture hue=-90: Y 124.4, saturation 33.1, hue 265.7, Y 10-90% 74.8-211.1
[PASS] hue -90: colours shifted (hue 295.1 -> 265.7)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=0
capturing 10s
during capture: v4l2-ctl -d /dev/elgato-gchd -c saturation=-100
capture: 29175808 bytes, ~27325 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27325 kbit/s, decode errors 1
$ kcount encoder restart
0
[PASS] no encoder restart for a picture change
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0
--- kernel messages
[41602.075357] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105437 comm=v4l2-ctl
[41602.080761] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105440 comm=v4l2-ctl
[41602.085664] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105449 comm=bash
[41602.100404] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41602.100409] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41602.100411] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41602.100415] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41603.282090] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41603.301328] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41603.301644] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41603.302894] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41603.303682] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41603.304282] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41603.307397] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41603.308127] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.308418] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.308709] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.309008] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.309312] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.309590] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.309870] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.310205] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.310502] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.311041] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.311707] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.312386] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.312995] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.313594] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.314258] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.314741] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.346232] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41603.373775] elgato_gchd 1-2:1.0: START poll=179 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41603.374356] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41603.692905] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41603.712804] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41603.732308] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41603.752341] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41603.771604] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41612.374306] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105533 comm=v4l2-ctl
[41612.380491] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=105542 comm=bash
[41612.399645] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41612.399650] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41612.399653] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41612.399657] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41613.510558] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41613.526228] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41613.526437] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41613.527676] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41613.528713] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41613.529344] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41613.532272] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41613.533178] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.533542] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.533872] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.534436] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.534780] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.535286] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.535649] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.536017] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.536634] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.537044] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.537468] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.537834] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.538354] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.538812] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.539183] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.539545] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.564436] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.594921] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41613.598560] elgato_gchd 1-2:1.0: START poll=212 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41613.599111] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41613.915573] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41613.934625] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41613.953713] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41613.973157] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41613.992858] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41622.393182] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106003 comm=v4l2-ctl
[41622.400467] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106012 comm=bash
[41622.420955] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41622.420962] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41622.420965] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41622.420970] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41623.427718] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41623.443219] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41623.443434] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41623.444743] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41623.445467] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41623.445899] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41623.449475] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41623.450184] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.450479] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.450749] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.451020] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.451304] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.451576] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.451851] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.452130] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.452426] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.452693] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.453251] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.453822] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.454129] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.454425] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.454690] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.455000] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.478378] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.505629] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41623.515237] elgato_gchd 1-2:1.0: START poll=237 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41623.515648] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41623.831849] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41623.851852] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41623.871616] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41623.891475] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41623.910453] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41632.428703] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106085 comm=v4l2-ctl
[41632.434396] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106094 comm=bash
[41632.453423] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf58
[41632.453428] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41632.453430] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41632.453434] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41633.490277] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41633.505020] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41633.505218] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41633.506510] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41633.507279] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41633.507779] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41633.510875] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41633.511561] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.511855] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.512174] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.512453] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.512696] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.512992] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.513281] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.513541] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.513797] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.514080] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.514354] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.514602] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.514851] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.515130] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.515404] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.515655] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.537656] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.563403] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41633.577112] elgato_gchd 1-2:1.0: START poll=254 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41633.577508] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41633.895185] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41633.915340] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41633.933733] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41633.953211] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41633.972836] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41642.329092] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106171 comm=v4l2-ctl
[41642.334654] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106180 comm=bash
[41642.353607] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41642.353612] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41642.353614] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41642.353618] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41643.416563] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41643.431838] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41643.432108] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41643.433353] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41643.433943] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41643.434508] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41643.437694] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41643.438374] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.438662] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.438905] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.439170] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.439441] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.439691] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.439953] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.440239] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.440513] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.440776] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.441032] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.441282] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.441528] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.441790] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.442071] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.442348] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.464109] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.490070] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41643.503906] elgato_gchd 1-2:1.0: START poll=253 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41643.504356] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41643.824607] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41643.844318] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41643.863379] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41643.883457] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41643.903035] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41652.596639] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106253 comm=v4l2-ctl
[41652.603597] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106262 comm=bash
[41652.622613] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41652.622619] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41652.622623] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41652.622628] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41653.862787] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41653.878026] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41653.878228] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41653.879478] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41653.880183] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41653.880643] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41653.884010] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41653.884716] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.885019] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.885323] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.885616] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.885938] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.886240] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.886545] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.886810] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.887142] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.887444] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.887726] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.888012] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.888324] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.888598] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.888880] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.889194] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.912920] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.941446] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41653.950261] elgato_gchd 1-2:1.0: START poll=231 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41653.950702] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41654.269764] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41654.289007] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41654.308470] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41654.328891] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41654.349053] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41663.046647] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106337 comm=v4l2-ctl
[41663.052619] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106346 comm=bash
[41663.070380] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41663.070386] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41663.070388] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41663.070392] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41664.053845] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41664.068449] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41664.068680] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41664.070151] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41664.070728] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41664.071253] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41664.074305] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41664.074943] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.075231] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.075496] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.075756] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.076036] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.076318] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.076602] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.076849] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.077117] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.077407] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.077703] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.077956] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.078227] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.078489] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.078742] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.079004] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.100598] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.128010] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41664.140730] elgato_gchd 1-2:1.0: START poll=249 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41664.141135] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41664.457366] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41664.477168] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41664.496308] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41664.515964] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41664.535408] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41672.506012] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106422 comm=v4l2-ctl
[41672.509724] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106427 comm=v4l2-ctl
[41672.515098] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106436 comm=bash
[41672.533419] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41672.533424] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41672.533426] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41672.533430] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41673.563697] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41673.578035] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41673.578359] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41673.579621] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41673.580108] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41673.580510] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41673.584060] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41673.584685] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.584951] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.585252] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.585510] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.585757] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.586073] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.586359] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.586600] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.586851] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.587145] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.587504] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.587774] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.588034] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.588324] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.588598] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.588848] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.611073] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.636317] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41673.650231] elgato_gchd 1-2:1.0: START poll=255 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41673.650605] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41673.972577] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41673.991594] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41674.010944] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41674.030838] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41674.050173] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41682.840400] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106508 comm=v4l2-ctl
[41682.846443] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106517 comm=bash
[41682.862231] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf5e
[41682.862236] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41682.862238] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41682.862242] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41683.958690] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41683.973820] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41683.974070] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41683.975154] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41683.975666] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41683.976177] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41683.979702] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41683.980468] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.980747] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.981080] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.981388] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.981663] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.981956] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.982296] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.982583] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.982877] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.983220] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.983505] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.983780] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.984080] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.984416] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.984696] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41683.984990] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41684.009821] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41684.041788] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41684.046110] elgato_gchd 1-2:1.0: START poll=215 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41684.046518] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41684.365376] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41684.384409] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41684.404088] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41684.424306] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41684.444467] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41693.142554] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106588 comm=v4l2-ctl
[41693.517946] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106604 comm=bash
[41693.533061] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41693.533065] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41693.533067] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41693.533070] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41694.584692] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41694.601024] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41694.601269] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41694.602720] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41694.603818] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41694.604550] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41694.606924] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41694.607603] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.607878] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.608399] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.608671] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.609086] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.609366] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.609630] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.609881] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.610451] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.610733] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.611012] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.611297] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.611550] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.611808] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.612279] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.612544] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.635323] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.661979] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41694.673143] elgato_gchd 1-2:1.0: START poll=241 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41694.673584] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41694.993357] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41695.012727] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41695.032277] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41695.053428] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41695.071936] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41697.525277] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106607 comm=v4l2-ctl
[41706.270242] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106651 comm=v4l2-ctl

=== component: bitrate: VBR, limits, per output size, change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 10s
capture: 28393472 bytes, ~27450 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27450 kbit/s, decode errors 1
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=10000000
capturing 10s
capture: 10137600 bytes, ~9722 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~9722 kbit/s, decode errors 1
[PASS] VBR at the lowest: lower than CBR at the highest (VBR 9722, CBR 27450 kbit/s)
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
capture: 37814272 bytes, ~39079 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 7
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~39079 kbit/s, decode errors 7
$ v video_bitrate
24250000
[PASS] bitrate changed while capturing
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106843 comm=bash
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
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
elgato_gchd 1-2:1.0: START poll=185 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106846 comm=v4l2-ctl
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
elgato_gchd 1-2:1.0: START poll=216 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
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
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106882 comm=v4l2-ctl
[PASS] encoder restarted for it
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=26250000
--- kernel messages
[41706.940257] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106670 comm=v4l2-ctl
[41706.948457] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106675 comm=v4l2-ctl
[41706.952835] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106680 comm=v4l2-ctl
[41706.959080] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106690 comm=bash
[41706.978636] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41706.978643] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41706.978646] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41706.978650] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41708.228063] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41708.244722] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41708.244942] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41708.246104] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41708.246659] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41708.247167] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41708.250684] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41708.251404] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.251692] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.252016] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.252313] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.252597] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.252860] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.253171] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.253463] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.253754] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.254042] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.254340] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.254615] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.254917] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.255221] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.255502] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.255772] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.280867] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.310367] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41708.316896] elgato_gchd 1-2:1.0: START poll=218 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41708.317628] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41708.636991] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41708.656232] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41708.676097] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41708.696232] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41708.715444] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41719.348508] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106724 comm=v4l2-ctl
[41719.353822] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106733 comm=bash
[41719.374270] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41719.374276] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41719.374283] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41719.374288] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41720.581661] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41720.597683] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41720.598183] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41720.599449] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41720.599975] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41720.600645] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41720.603678] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41720.604471] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.604779] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.605103] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.605413] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.605708] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.606211] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.606687] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.607213] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.607762] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.608163] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.608640] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.609134] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.609533] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.609834] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.610179] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.610511] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.637213] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.669119] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41720.670001] elgato_gchd 1-2:1.0: START poll=203 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41720.670460] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41720.992411] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41721.077251] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41721.144343] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41721.212179] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41721.238348] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41731.746276] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106771 comm=v4l2-ctl
[41731.750453] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106775 comm=v4l2-ctl
[41731.752978] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106777 comm=v4l2-ctl
[41731.755208] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106779 comm=v4l2-ctl
[41731.759211] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106784 comm=v4l2-ctl
[41731.761490] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106787 comm=v4l2-ctl
[41731.767405] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106794 comm=v4l2-ctl
[41731.772163] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106798 comm=v4l2-ctl
[41731.776742] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106802 comm=v4l2-ctl
[41731.781939] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106806 comm=v4l2-ctl
[41731.785555] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106810 comm=v4l2-ctl
[41731.790665] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106815 comm=v4l2-ctl
[41731.794091] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106819 comm=v4l2-ctl
[41731.798511] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106824 comm=v4l2-ctl
[41731.803522] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106828 comm=v4l2-ctl
[41732.127988] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106843 comm=bash
[41732.149069] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41732.149074] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41732.149076] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41732.149081] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41733.270207] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41733.288955] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41733.289325] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41733.290659] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41733.291376] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41733.291984] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41733.295282] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41733.296295] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.296656] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.297040] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.297432] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.297803] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.298260] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.298653] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.299114] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.299672] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.300175] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.300705] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.301293] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.301679] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.302091] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.302494] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.302862] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.330652] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41733.361306] elgato_gchd 1-2:1.0: START poll=185 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41733.361757] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41733.679788] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41733.699180] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41733.719659] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41733.739253] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41733.758597] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41737.134834] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106846 comm=v4l2-ctl
[41737.135895] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[41737.963686] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41737.963973] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41737.965197] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41737.965796] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41737.966380] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41737.967528] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.967807] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.968292] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.968707] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.969474] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.969760] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41737.970531] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.970819] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.971237] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.971530] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.971813] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.972294] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.972602] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.973037] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.973351] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.973653] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.973972] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.974316] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.974611] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.975035] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.975342] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41737.975622] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41738.000629] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41738.030828] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41738.035791] elgato_gchd 1-2:1.0: START poll=216 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41738.036365] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41738.036368] elgato_gchd 1-2:1.0: component output now 0
[41738.356678] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41738.377710] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41738.398900] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41738.420687] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41738.440877] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41748.743608] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106882 comm=v4l2-ctl
[41749.080154] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106894 comm=v4l2-ctl

=== component: source mode change while capturing
[SKIP] only one mode of the 60 Hz (NTSC) source
--- kernel messages


=== component: audio gain measured
[SKIP] needs: tone
--- kernel messages


=== component: H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=H264
capturing 6s
capture: 14483456 bytes, ~19311 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=120000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=120000/1001  ~19311 kbit/s, decode errors 1
$ ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 /home/ff5/gchd-test-logs/suite-component-deep-20261129-235353/component-H_264_format_-8703.ts
h264
[PASS] H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[41751.123334] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106954 comm=v4l2-ctl
[41751.130609] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106964 comm=bash
[41751.152808] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41751.152816] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41751.152819] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41751.152825] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41752.315177] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41752.337370] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41752.337702] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41752.338796] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41752.339539] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41752.340495] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41752.343437] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41752.344582] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.345175] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.345482] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.345763] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.346081] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.346391] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.346688] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.347026] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.347386] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.347665] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.347971] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.348663] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.349260] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.349734] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.350232] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.350646] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.376639] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.406393] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41752.409471] elgato_gchd 1-2:1.0: START poll=209 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41752.410112] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41752.728919] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41752.748170] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41752.768197] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41752.788234] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41752.807835] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41758.687503] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=106995 comm=v4l2-ctl

=== component: close and reopen
capturing 4s
capture: 8110080 bytes, ~27387 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27387 kbit/s, decode errors 1
[PASS] first capture
capturing 4s
capture: 8110080 bytes, ~27387 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27387 kbit/s, decode errors 1
[PASS] second capture right after
capturing 4s
capture: 7847936 bytes, ~27671 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27671 kbit/s, decode errors 1
[PASS] third capture
--- kernel messages
[41759.368467] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107020 comm=bash
[41759.388625] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf58
[41759.388633] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41759.388637] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41759.388643] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41760.605065] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41760.621685] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41760.621934] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41760.623185] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41760.624165] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41760.624727] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41760.627703] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41760.628537] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.628866] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.629187] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.629505] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.629807] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.630113] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.630414] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.630739] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.631072] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.631839] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.632306] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.632666] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.633006] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.633342] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.633655] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.633962] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.659188] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41760.694633] elgato_gchd 1-2:1.0: START poll=198 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41760.695407] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41761.013088] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41761.032733] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41761.052233] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41761.072667] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41761.091412] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41764.638907] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107060 comm=bash
[41764.657347] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41764.657353] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41764.657355] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41764.657360] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41765.861140] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41765.876503] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41765.876778] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41765.878474] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41765.879205] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41765.879748] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41765.883912] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41765.884757] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.885448] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.885765] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.886093] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.886394] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.886717] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.887052] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.887369] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.887690] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.888020] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.888332] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.888654] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.889024] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.889355] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.889656] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.889970] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.915824] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.945152] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41765.948802] elgato_gchd 1-2:1.0: START poll=212 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41765.949265] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41766.268696] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41766.287805] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41766.306568] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41766.326901] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41766.346385] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41770.990523] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107101 comm=bash
[41771.019105] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41771.019111] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41771.019115] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41771.019121] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41772.288274] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41772.304440] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41772.304760] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41772.305967] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41772.306681] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41772.307211] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41772.310422] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41772.311609] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.311924] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.312357] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.312759] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.313181] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.313550] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.313923] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.314315] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.314714] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.315074] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.315396] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.315708] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.316037] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.316340] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.316610] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.316917] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.346922] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.376414] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41772.376707] elgato_gchd 1-2:1.0: START poll=201 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41772.377177] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41772.696754] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41772.715978] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41772.735753] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41772.755494] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41772.775103] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: signal lost and back while capturing
PROMPT: A window 'Elgato Component' shows the source. Pull the green (Y) component cable now and leave it out.
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107170 comm=read_thread
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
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
elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
elgato_gchd 1-2:1.0: START poll=217 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=492 bytes=32243712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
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
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107170 comm=read_thread elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=217 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: input 1: signal lost; detecting again elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=492 bytes=32243712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107204 comm=v4l2-ctl elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59 elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=194 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
[PASS] The picture came back by itself after the cable was put back?
--- kernel messages
[41777.431386] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107170 comm=read_thread
[41777.449454] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41777.449458] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41777.449460] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41777.449464] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41778.690746] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41778.707578] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41778.707802] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41778.709098] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41778.709647] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41778.710181] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41778.713479] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41778.714251] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.714609] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.714948] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.715237] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.715542] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.715819] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.716149] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.716417] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.716693] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.716999] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.717286] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.717570] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.717846] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.718226] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.718550] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.718829] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.745724] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.774759] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41778.779669] elgato_gchd 1-2:1.0: START poll=217 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41778.780109] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41779.100084] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41779.119780] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41779.138723] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41779.158536] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41779.177155] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41787.341878] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41788.174985] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[41788.193504] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[41788.980748] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41788.980754] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41789.259745] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41789.259752] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41789.538910] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41789.538917] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41789.814935] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41789.814943] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41790.137111] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41790.137128] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41790.435448] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41790.435458] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41790.733629] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41790.733645] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41791.050591] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41791.050611] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41791.369781] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41791.369792] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41791.691802] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41791.691823] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41792.017635] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41792.325070] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41792.600036] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41792.915685] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41793.238949] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41793.553900] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41793.849841] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41794.152306] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41794.152319] gchd_detection_worker: 7 callbacks suppressed
[41794.152324] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41794.447718] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41794.447731] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41794.751507] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41794.751521] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41794.823846] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107204 comm=v4l2-ctl
[41795.064903] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41795.064915] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41795.360933] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41795.360940] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41795.629779] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41795.629786] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41795.939019] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41795.939035] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41796.229953] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41796.229960] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41796.552136] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41796.552152] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41796.858650] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41796.858661] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[41797.178379] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41797.492936] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41797.779891] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41798.096358] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41798.404267] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41798.673827] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb492 raw6867=0xbf5e
[41798.966206] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41798.966211] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41798.966214] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41798.966218] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41800.000973] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41800.020323] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41800.020541] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41800.021944] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41800.022712] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41800.023201] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41800.023939] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.024244] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.024547] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.024819] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.025120] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.025418] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.025698] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.026014] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.026332] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41800.027054] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.027371] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.027673] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.027983] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.028298] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.028592] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.028893] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.029200] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.029488] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.029790] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.030104] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.030426] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.030710] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.030994] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.031399] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.031840] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.061691] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41800.092807] elgato_gchd 1-2:1.0: START poll=194 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41800.093488] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41800.411794] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41800.413436] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41800.430981] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41800.450368] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41800.470964] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41800.491209] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: USB unplugged while capturing
PROMPT: A window 'Elgato Component' shows the source. Unplug the Elgato's USB cable from the computer, wait 5 s, plug it in again.
[PASS] device back after the replug
$ cur_input
1
[PASS] input kept after the replug
capturing 6s
capture: 15654912 bytes, ~27598 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27598 kbit/s, decode errors 1
[PASS] capture after the replug
--- kernel messages
[41817.633375] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107260 comm=read_thread
[41817.650754] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41817.650759] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41817.650761] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41817.650765] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41818.778526] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41818.794677] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41818.794897] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41818.796219] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41818.796798] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41818.797993] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41818.800584] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41818.801383] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.801676] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.801980] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.802283] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.802574] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.802886] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.803195] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.803499] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.803790] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.804115] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.804407] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.804701] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.805051] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.805349] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.805661] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.805975] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.831127] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.862194] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[41818.866847] elgato_gchd 1-2:1.0: START poll=216 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[41818.867302] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41819.186754] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41819.205939] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41819.225692] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41819.246066] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41819.264658] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41824.287801] usb 1-2: USB disconnect, device number 35
[41829.688983] usb 1-2: new high-speed USB device number 36 using xhci_hcd
[41830.067907] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[41830.067912] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[41830.067913] usb 1-2: Product: GameCapture HD
[41830.067914] usb 1-2: Manufacturer: Elgato
[41830.067915] usb 1-2: SerialNumber: 04107F1267
[41830.072951] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[41830.074392] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[41830.086559] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107369 comm=v4l_id
[41830.089548] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[41830.089700] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[41830.090277] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41830.090290] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41830.091608] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41830.091649] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41830.091660] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41830.091669] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41830.091688] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41830.091707] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41831.175950] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107416 comm=read_thread
[41831.176021] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[41831.400106] elgato_gchd 1-2:1.0: transcoder defaults loaded
[41831.466397] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[41831.481505] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41831.481510] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41831.481513] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41831.481520] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41832.286429] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[41833.394511] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41833.409630] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41833.409854] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41833.411341] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41833.412024] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41833.412547] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41833.415523] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0000 ack=1
[41833.416251] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.416547] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.416850] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.417154] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.417428] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.417716] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.418042] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.418362] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.418655] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.418966] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.419248] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.419523] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.419814] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.420098] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.420376] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.420650] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.445862] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.474824] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[41833.481597] elgato_gchd 1-2:1.0: START poll=221 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0010 ack=0
[41833.481885] elgato_gchd 1-2:1.0: START poll=222 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0010 ack=1
[41833.482316] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41833.787118] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[41833.802966] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41833.823114] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41833.841962] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41833.862157] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41833.880849] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[41845.707115] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107447 comm=v4l2-ctl
[41845.714186] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107457 comm=bash
[41845.731832] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[41845.731842] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[41845.731847] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[41845.731853] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[41846.735567] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[41846.750732] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[41846.751134] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[41846.752765] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[41846.753413] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[41846.753838] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[41846.756600] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[41846.757332] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.757612] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.758080] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.758380] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.758650] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.758956] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.759267] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.759530] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.759862] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.760197] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.760454] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.760732] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.761301] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.761558] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.761811] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.762348] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.785077] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.812060] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[41846.822984] elgato_gchd 1-2:1.0: START poll=239 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[41846.823377] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[41847.142670] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[41847.162242] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[41847.181612] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[41847.202044] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[41847.221275] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: settings kept after a replug and a driver reload
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=0,brightness=20,saturation=-30,analog_audio_gain_db=-3
PROMPT: Unplug the Elgato's USB cable, wait 3 s, plug it in again.
$ c_state
input=1 allow=0 20 -30 -3
[PASS] kept after a replug
$ c_state
input=1 allow=0 20 -30 -3
[PASS] kept after the driver was loaded again
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
--- kernel messages
[41854.152959] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107505 comm=v4l2-ctl
[41858.018278] usb 1-2: USB disconnect, device number 36
[41862.549765] usb 1-2: new high-speed USB device number 37 using xhci_hcd
[41862.953570] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[41862.953597] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[41862.953604] usb 1-2: Product: GameCapture HD
[41862.953610] usb 1-2: Manufacturer: Elgato
[41862.953615] usb 1-2: SerialNumber: 04107F1267
[41862.962762] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[41862.966121] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[41862.981392] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107516 comm=v4l_id
[41862.983209] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[41862.983556] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[41862.984255] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41862.984265] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41862.985237] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41862.985263] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41862.985273] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41862.985281] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41862.985525] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41862.985556] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[41863.299954] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107522 comm=v4l2-ctl
[41863.304023] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107525 comm=v4l2-ctl
[41863.310320] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107528 comm=v4l2-ctl
[41863.314005] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107531 comm=v4l2-ctl
[41863.318505] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107534 comm=v4l2-ctl
[41863.331232] usbcore: deregistering interface driver elgato_gchd
[41863.745713] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[41863.745732] usbcore: registered new interface driver elgato_gchd
[41865.792610] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107578 comm=v4l2-ctl
[41865.796426] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107585 comm=v4l2-ctl
[41865.800775] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107587 comm=v4l2-ctl

=== component: v4l2-compliance
$ grep -E ^Total /home/ff5/gchd-test-logs/suite-component-deep-20261129-235353/compliance-component.txt
Total for elgato-gchd device /dev/elgato-gchd: 115, Succeeded: 115, Failed: 0, Warnings: 4
[PASS] v4l2-compliance: 0 failures
--- kernel messages
[41866.461608] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461683] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461692] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461693] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461696] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461697] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461700] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461701] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461703] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461705] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461706] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461708] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461710] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461711] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461713] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461715] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461716] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461718] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461720] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461721] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461723] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461725] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461727] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461728] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461730] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461732] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461733] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461735] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461737] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461739] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461740] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461742] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461744] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461745] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461747] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461749] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461750] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461752] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461754] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461756] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461757] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461759] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461761] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461762] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461764] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461766] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461767] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461769] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461770] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461772] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461774] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461775] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461777] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461785] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461787] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461789] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461790] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461792] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461794] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461839] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461841] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461843] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461856] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461859] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461862] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461864] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461866] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461868] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461869] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461871] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461873] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461874] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461876] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461878] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461880] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461882] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461886] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461888] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461890] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461892] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461894] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461895] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461897] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461899] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461901] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461903] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461905] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461907] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461909] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461911] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461913] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461915] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461917] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461919] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461922] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461924] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461926] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461929] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461931] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461933] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.461935] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.462016] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[41866.462045] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[41866.462049] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[41866.462056] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.462058] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[41866.462065] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[41866.462067] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[41866.462084] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[41866.462087] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[41866.462094] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.462096] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[41866.462102] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[41866.462105] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[41866.462112] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.462114] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[41866.462121] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[41866.462123] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[41866.462130] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[41866.462137] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[41866.462144] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[41866.462148] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[41866.462154] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.462157] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[41866.462164] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[41866.462169] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[41866.462176] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[41866.462181] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[41866.462188] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[41866.462208] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[41866.462215] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.462236] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[41866.462243] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[41866.462245] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[41866.462253] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[41866.462256] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[41866.462263] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[41866.462266] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[41866.462273] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.462275] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[41866.462282] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[41866.462284] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[41866.462291] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[41866.462293] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[41866.462300] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[41866.462307] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[41866.462315] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.462317] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[41866.462324] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[41866.462327] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[41866.462334] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[41866.462337] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[41866.462344] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[41866.466503] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.466627] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.466647] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.466743] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.466753] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[41866.466777] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.469050] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.469110] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.469117] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.469172] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.469179] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[41866.469214] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[41866.471034] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.471079] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.471084] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.471120] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.471125] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[41866.471134] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[41866.473067] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.473108] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.473113] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.473147] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.473151] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.473154] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[41866.473164] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[41866.473197] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.473201] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[41866.473203] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance
[41866.473206] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[41866.473215] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=107605 comm=v4l2-compliance

=== gchd-test summary
test: component (deep)
device: USB 0fd9:005d; driver: 0.5.25
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.4.4 (2026-11-29)
built: b1290eb Bitrate range after a detection without capture (VIDIOC_S_INPU
PASS | component | capture at the source size, DV timings (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | component | capture at the source size, DV timings (720p60) | DV timings: 720 lines, progressive
PASS | component | output sizes (720p60) | 640x480 offered
PASS | component | output sizes (720p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (720p60) | 480x360 offered
PASS | component | output sizes (720p60) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | Allow 50/60 fps (720p60) | stream 1280x720 [0-9/]+ progressive
FAIL | component | Allow 50/60 fps (720p60) | off: 30 pictures per second counted (none frames/s, none pictures/s)
PASS | component | Allow 50/60 fps (720p60) | stream 1280x720 (60/1|60000/1001) progressive
FAIL | component | Allow 50/60 fps (720p60) | on: 60 pictures per second counted (none frames/s, none pictures/s)
PASS | component | bitrate: CBR measured (720p60) | CBR 26250 kbit/s measured (27400 kbit/s)
PASS | component | picture settings measured | brightness +100: brighter (Y 124.6 -> 249.3)
PASS | component | picture settings measured | brightness -100: darker (Y 124.6 -> 7.6)
PASS | component | picture settings measured | saturation -100: no colour (saturation 31.6 -> 0.0)
PASS | component | picture settings measured | saturation +100: more colour (saturation 31.6 -> 60.8)
FAIL | component | picture settings measured | contrast +100: wider luma spread (spread 120.1 -> 90.9)
PASS | component | picture settings measured | contrast -100: narrower luma spread (spread 120.1 -> 0)
PASS | component | picture settings measured | hue control active
PASS | component | picture settings measured | hue +90: colours shifted (hue 295.1 -> 325.5)
PASS | component | picture settings measured | hue -90: colours shifted (hue 295.1 -> 265.7)
PASS | component | picture settings measured | no encoder restart for a picture change
PASS | component | bitrate: VBR, limits, per output size, change while capturing | VBR at the lowest: lower than CBR at the highest (VBR 9722, CBR 27450 kbit/s)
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
PASS: 39  FAIL: 3  WARN: 0  SKIP: 2
