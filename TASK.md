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

## Hardware test (maintainer)

Component deep again (driver 0.5.24 on `dev`, suite 0.4.3: the 60 Hz
source first, then the 50 Hz one), then HDMI deep (the laptop; RGB):

```sh
cd ~ && git -C elgato-gchd fetch origin
rm -rf gchd-tests && mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch dev component deep
bash gchd-tests/gchd-test hdmi deep
```

Paste the summaries (and anything awkward); the logs and `kernel.log`
are in `~/gchd-test-logs/`.

## Maintainer comments

Some of the same errors as before.

== development (--repo): installing the driver of /home/ff5/elgato-gchd (dev) before the test
commit: 88831c0 TODO: T-108 in the summary; fix/component-signal to delete
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.5.24[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.5.24/build/elgato_gchd.ko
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

   installed (0.5.24); its output is in the log
gchd-test component deep 20261129-230951; suite 0.4.3 (2026-11-29); device /dev/elgato-gchd USB 0fd9:005d; driver 0.5.24; kernel 6.8.0-146-generic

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
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
----- 480i
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Connect the 60 Hz (NTSC) source to the Elgato's Component input, switch it on and set its output to 480i. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 9621504 bytes, ~11921 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~11921 kbit/s, decode errors 0
[PASS] stream 720x480 (60000/1001|30000/1001) tt
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 480 	Total width: 858 	Total height: 525 	Frame format: interlaced 	Polarities: -vsync -hsync 	Pixelclock: 13500000 Hz (59.94 fields per second) 	Horizontal frontporch: 19 	Horizontal sync: 62 	Horizontal backporch: 57 	Field 1: 	Vertical frontporch: 4 	Vertical sync: 3 	Vertical backporch: 15 	Field 2: 	Vertical frontporch: 4 	Vertical sync: 3 	Vertical backporch: 16 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 6 	Flags: half-line, CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 480 lines, interlaced
--- kernel messages
[39044.597057] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97659 comm=v4l2-ctl
[39044.606017] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97669 comm=bash
[39044.625878] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0x9576
[39044.625885] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[39044.625889] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=1
[39044.625891] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=1
[39045.685866] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39045.700536] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39045.700747] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39045.702699] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39045.703585] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=1
[39045.704020] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39045.706419] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[39045.707103] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.707344] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.707642] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.707904] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.708176] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.708418] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.708694] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.708970] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.709219] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.709494] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.709774] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.710021] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.710262] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.710499] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.710780] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.711028] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.732466] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.757634] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.782927] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39045.805963] elgato_gchd 1-2:1.0: START poll=383 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[39045.806482] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39046.181017] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39046.226918] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39046.271040] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39046.315610] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39046.360745] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39053.874275] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97717 comm=v4l2-ctl

=== component: output sizes (480i)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9551872 bytes, ~11927 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 2
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~11927 kbit/s, decode errors 2
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 2547712 bytes, ~3284 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~3284 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[39054.531523] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97737 comm=v4l2-ctl
[39054.536198] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97740 comm=v4l2-ctl
[39054.545071] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97751 comm=bash
[39054.563733] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0x9577
[39054.563741] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[39054.563746] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=1
[39054.563749] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=1
[39055.663594] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39055.678134] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39055.678321] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39055.680024] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39055.680699] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=1
[39055.681100] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39055.684062] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[39055.684771] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.685018] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.685266] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.685753] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.686020] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.686278] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.686755] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.687018] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.687270] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.687804] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.688210] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.688871] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.689266] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.690345] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.690684] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.690970] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.714858] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.740901] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.768401] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[39055.783515] elgato_gchd 1-2:1.0: START poll=356 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0152 ack=1
[39055.783927] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39056.155695] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39056.156125] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39056.203879] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39056.247075] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39056.293436] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39056.337737] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39064.037918] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97796 comm=v4l2-ctl
[39064.040906] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97799 comm=v4l2-ctl
[39064.047312] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97810 comm=bash
[39064.070395] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0x9576
[39064.070401] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[39064.070404] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=1
[39064.070406] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=1
[39065.357880] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39065.376039] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39065.376367] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39065.377765] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39065.378333] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=1
[39065.379009] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39065.382073] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39065.382847] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.383146] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.383426] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.383729] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.384053] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.384342] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.384688] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.384994] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.385306] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.385609] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.385930] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.386311] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.386649] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.386950] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.387230] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.387632] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.413403] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.441756] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.471063] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39065.481600] elgato_gchd 1-2:1.0: START poll=332 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39065.482050] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39066.040737] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39066.040912] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39066.147703] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39066.369359] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39066.606824] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39066.675275] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39073.891231] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97856 comm=v4l2-ctl

=== component: Allow 50/60 fps (480i)
[SKIP] Allow 50/60 fps: not for 480i
--- kernel messages


=== component: bitrate: CBR measured (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
capturing 12s
capture: 15634432 bytes, ~12033 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~12033 kbit/s, decode errors 1
[PASS] CBR 11250 kbit/s measured (12033 kbit/s)
--- kernel messages
[39075.213962] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97889 comm=v4l2-ctl
[39075.222319] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97896 comm=v4l2-ctl
[39075.226804] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97898 comm=v4l2-ctl
[39075.232226] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=97908 comm=bash
[39075.249965] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0x9576
[39075.249972] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[39075.249975] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=1
[39075.249977] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=1
[39076.320429] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39076.335948] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39076.336162] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39076.337374] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39076.338378] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=1
[39076.338806] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39076.341868] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39076.342566] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.342861] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.343140] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.343394] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.343708] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.343993] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.344259] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.344517] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.344801] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.345075] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.345352] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.345625] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.346227] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.346737] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.347118] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.347448] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.371494] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.398385] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.425235] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.453472] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39076.458157] elgato_gchd 1-2:1.0: START poll=418 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39076.458818] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39076.832307] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39076.877867] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39076.922949] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39076.968551] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39077.013433] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 480p
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 60 Hz (NTSC) source's output to 480p. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 12820480 bytes, ~15926 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15926 kbit/s, decode errors 1
[PASS] stream 720x480 (60/1|60000/1001) progressive
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 480 	Total width: 858 	Total height: 525 	Frame format: progressive 	Polarities: -vsync -hsync 	Pixelclock: 27000000 Hz (59.94 frames per second) 	Horizontal frontporch: 16 	Horizontal sync: 62 	Horizontal backporch: 60 	Vertical frontporch: 9 	Vertical sync: 6 	Vertical backporch: 30 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 2 	Flags: CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 480 lines, progressive
--- kernel messages
[39152.804167] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98033 comm=v4l2-ctl
[39152.813605] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98043 comm=bash
[39152.832999] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa153
[39152.833005] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[39152.833008] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[39152.833011] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[39153.951635] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39153.968452] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39153.968755] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39153.970117] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39153.970924] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[39153.971443] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39153.974486] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39153.975304] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.975658] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.975969] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.976298] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.976650] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.976982] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.977280] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.977641] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.977968] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.978272] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.978762] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.979111] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.979418] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.979741] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.980035] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39153.980326] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39154.009986] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39154.040823] elgato_gchd 1-2:1.0: START poll=185 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39154.041324] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39154.353780] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39154.389158] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39154.423241] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39154.456848] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39154.489210] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39162.438042] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98090 comm=v4l2-ctl

=== component: output sizes (480p)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x480
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9420800 bytes, ~11888 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~11888 kbit/s, decode errors 1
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
[39163.088183] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98110 comm=v4l2-ctl
[39163.099302] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98113 comm=v4l2-ctl
[39163.109738] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98124 comm=bash
[39163.132765] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa153
[39163.132772] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[39163.132775] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[39163.132778] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[39164.402224] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39164.420654] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39164.420954] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39164.422078] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39164.422711] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[39164.423233] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39164.426703] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39164.427504] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.427843] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.428181] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.428541] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.428912] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.429231] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.429602] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.429957] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.430333] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.430737] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.431051] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.431350] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.431780] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.432104] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.432479] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.432876] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.462939] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39164.492999] elgato_gchd 1-2:1.0: START poll=176 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39164.493553] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39164.831356] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39164.831762] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39164.879182] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39164.922846] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39164.969256] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39165.013740] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39172.573340] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98172 comm=v4l2-ctl
[39172.577363] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98175 comm=v4l2-ctl
[39172.584681] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98186 comm=bash
[39172.610853] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa150
[39172.610859] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[39172.610861] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[39172.610864] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[39173.772312] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39173.787528] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39173.787823] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39173.789095] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39173.789610] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[39173.790084] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39173.793597] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39173.794286] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.794585] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.794866] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.795158] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.795473] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.795759] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.796034] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.796307] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.796600] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.796901] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.797185] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.797466] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.797745] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.798022] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.798314] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.798608] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.822709] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.851208] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39173.859658] elgato_gchd 1-2:1.0: START poll=228 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39173.860176] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39174.352987] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39174.353211] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39174.466219] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39174.703661] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39174.886676] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39175.001827] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39182.447456] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98231 comm=v4l2-ctl

=== component: Allow 50/60 fps (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=0
capturing 8s
capture: 12820480 bytes, ~15844 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15844 kbit/s, decode errors 0
[PASS] stream 720x480 (60/1|60000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=1
capturing 8s
capture: 13017088 bytes, ~15842 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15842 kbit/s, decode errors 1
[PASS] stream 720x480 (60/1|60000/1001) progressive
[PASS] on: 60 frames per second counted (59.8 frames/s)
--- kernel messages
[39183.086881] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98250 comm=v4l2-ctl
[39183.094062] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98255 comm=v4l2-ctl
[39183.102003] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98266 comm=bash
[39183.117979] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa150
[39183.117986] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[39183.117989] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[39183.117992] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[39184.219843] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39184.235042] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39184.235254] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39184.236795] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39184.237415] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[39184.237873] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39184.240972] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39184.241731] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.242023] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.242303] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.242604] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.242900] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.243178] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.243461] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.243747] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.244026] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.244304] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.244627] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.244928] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.245205] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.245544] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.245857] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.246149] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.271051] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.300265] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39184.307088] elgato_gchd 1-2:1.0: START poll=224 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39184.307533] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39184.619657] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39184.655008] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39184.688512] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39184.722526] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39184.756890] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39192.612483] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98308 comm=v4l2-ctl
[39192.618743] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98318 comm=bash
[39192.638021] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa153
[39192.638031] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[39192.638035] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[39192.638039] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[39193.636546] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39193.652855] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39193.653165] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39193.654619] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39193.655393] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[39193.656020] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39193.659076] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39193.659828] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.660097] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.660374] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.660855] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.661108] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.661369] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.661888] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.662182] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.662528] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.662815] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.663067] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.663317] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.663611] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.663901] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.664161] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.664565] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.688013] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.715323] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39193.724992] elgato_gchd 1-2:1.0: START poll=232 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39193.725402] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39194.038225] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39194.072885] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39194.107884] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39194.141737] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39194.174799] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: bitrate: CBR measured (480p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 12s
capture: 20541440 bytes, ~15887 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=60000/1001  ~15887 kbit/s, decode errors 1
[PASS] CBR 15000 kbit/s measured (15887 kbit/s)
--- kernel messages
[39202.937648] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98382 comm=v4l2-ctl
[39202.944174] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98388 comm=v4l2-ctl
[39202.946566] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98390 comm=v4l2-ctl
[39202.952603] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98401 comm=bash
[39202.975822] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa153
[39202.975828] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[39202.975830] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x480 fps=60/1 interlaced=0
[39202.975833] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x480 fps=60/1 interlaced=0
[39204.161014] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39204.176113] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39204.176316] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39204.177474] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39204.178059] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x480 fps=60/1 interlaced=0
[39204.178689] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39204.182078] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39204.182796] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.183073] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.183394] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.183673] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.183962] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.184241] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.184525] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.184811] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.185081] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.185383] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.185819] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.186145] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.186567] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.187068] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.187626] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.188034] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.215353] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39204.248387] elgato_gchd 1-2:1.0: START poll=200 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39204.248816] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39204.561361] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39204.596922] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39204.631496] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39204.663895] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39204.698292] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 720p60
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 60 Hz (NTSC) source's output to 720p60. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 22372352 bytes, ~27228 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27228 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1280 	Active height: 720 	Total width: 1650 	Total height: 750 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (60.00 frames per second) 	Horizontal frontporch: 110 	Horizontal sync: 40 	Horizontal backporch: 220 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 20 	Standards: CTA-861 	CTA-861 VIC: 4 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 720 lines, progressive
--- kernel messages
[39274.809631] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98535 comm=v4l2-ctl
[39274.818716] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98545 comm=bash
[39274.836689] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[39274.836694] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[39274.836697] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[39274.836699] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[39275.868574] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39275.884947] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39275.885263] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39275.886596] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39275.887121] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[39275.887627] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39275.891208] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39275.891964] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.892235] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.892554] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.892839] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.893116] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.893399] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.893715] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.894020] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.894319] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.894621] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.894908] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.895199] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.895505] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.895820] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.896117] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.896417] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.919976] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.949019] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39275.957124] elgato_gchd 1-2:1.0: START poll=227 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39275.957543] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39276.278474] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39276.298053] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39276.317146] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39276.337796] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39276.356512] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39284.988322] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98592 comm=v4l2-ctl

=== component: output sizes (720p60)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 1280x720
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9809920 bytes, ~11878 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~11878 kbit/s, decode errors 1
[PASS] stream 640x480 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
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
[39285.651781] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98612 comm=v4l2-ctl
[39285.660886] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98615 comm=v4l2-ctl
[39285.669517] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98626 comm=bash
[39285.690709] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[39285.690719] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[39285.690728] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[39285.690732] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[39286.699677] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39286.714980] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39286.715183] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39286.716475] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39286.717144] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[39286.717623] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39286.720865] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39286.721548] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.721835] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.722087] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.722348] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.722645] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.722919] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.723194] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.723508] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.724284] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.724719] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.724989] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.725260] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.725566] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.725874] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.726151] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.726427] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.752036] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.779255] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39286.787001] elgato_gchd 1-2:1.0: START poll=228 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39286.787423] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39287.126384] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39287.126566] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39287.174080] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39287.217143] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39287.263921] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39287.308047] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39295.135220] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98672 comm=v4l2-ctl
[39295.138863] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98675 comm=v4l2-ctl
[39295.144464] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98686 comm=bash
[39295.171930] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[39295.171936] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[39295.171944] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[39295.171946] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[39296.368105] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39296.384870] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39296.385099] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39296.386312] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39296.386912] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[39296.388047] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39296.390900] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39296.391697] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.391988] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.392305] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.392618] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.392915] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.393206] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.393516] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.393812] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.394111] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.394418] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.394777] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.395086] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.395450] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.395766] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.396047] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.396353] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.424416] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.453122] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39296.457077] elgato_gchd 1-2:1.0: START poll=214 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39296.457511] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39296.953234] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39296.953360] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39297.072958] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39297.315728] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39297.564639] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39297.751781] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39305.180976] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98730 comm=v4l2-ctl

=== component: Allow 50/60 fps (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=0
capturing 8s
capture: 9613312 bytes, ~11942 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~11942 kbit/s, decode errors 1
[PASS] stream 1280x720 [0-9/]+ progressive
[FAIL] off: 30 frames per second counted (59.8 frames/s)
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=1
capturing 8s
capture: 22372352 bytes, ~27228 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27228 kbit/s, decode errors 1
[PASS] stream 1280x720 (60/1|60000/1001) progressive
[PASS] on: 60 frames per second counted (59.8 frames/s)
--- kernel messages
[39305.826569] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98749 comm=v4l2-ctl
[39305.835040] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98754 comm=v4l2-ctl
[39305.841068] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98764 comm=bash
[39305.862164] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[39305.862168] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[39305.862171] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[39305.862186] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[39307.008219] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39307.023701] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39307.023972] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39307.025126] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39307.025761] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[39307.026331] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39307.029654] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39307.030372] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.030657] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.030941] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.031242] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.031555] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.031844] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.032180] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.032534] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.032841] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.033121] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.033423] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.033716] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.033998] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.034277] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.034571] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.034872] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.058921] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.089755] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39307.095748] elgato_gchd 1-2:1.0: START poll=217 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39307.096183] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39307.435063] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39307.478547] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39307.527637] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39307.572093] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39307.614829] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39315.621602] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98811 comm=v4l2-ctl
[39315.627525] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98821 comm=bash
[39315.646781] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[39315.646786] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[39315.646789] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[39315.646790] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[39316.674753] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39316.689600] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39316.689907] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39316.690858] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39316.691435] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[39316.691880] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39316.695511] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39316.696146] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.696413] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.696688] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.696966] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.697213] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.697506] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.697779] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.698040] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.698285] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.698573] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.698860] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.699134] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.699413] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.699686] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.699974] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.700226] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.724355] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.750716] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39316.761631] elgato_gchd 1-2:1.0: START poll=241 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39316.762025] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39317.083805] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39317.102990] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39317.122618] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39317.142569] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39317.161807] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: bitrate: CBR measured (720p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
capturing 12s
capture: 35979264 bytes, ~27298 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=60000/1001  ~27298 kbit/s, decode errors 1
[PASS] CBR 26250 kbit/s measured (27298 kbit/s)
--- kernel messages
[39326.328186] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98884 comm=v4l2-ctl
[39326.335544] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98890 comm=v4l2-ctl
[39326.338116] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98892 comm=v4l2-ctl
[39326.345405] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=98903 comm=bash
[39326.359259] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[39326.359264] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[39326.359266] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[39326.359268] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[39327.391689] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39327.407915] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39327.408118] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39327.409237] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39327.410114] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[39327.410829] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39327.413812] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39327.414585] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.414843] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.415126] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.415473] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.415778] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.416042] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.416294] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.416748] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.417002] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.417249] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.417523] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.417804] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.418073] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.418329] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.418764] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.419018] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.446071] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.477871] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39327.480145] elgato_gchd 1-2:1.0: START poll=207 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39327.480717] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39327.801459] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39327.821156] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39327.840701] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39327.860717] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39327.880310] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 1080i
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=26250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 60 Hz (NTSC) source's output to 1080i. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (1080i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 9224192 bytes, ~12052 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=tt r_frame_rate=60000/1001  ~12052 kbit/s, decode errors 1
[PASS] stream 1920x1080 (60000/1001|30000/1001) tt
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1920 	Active height: 1080 	Total width: 2200 	Total height: 1125 	Frame format: interlaced 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (60.00 fields per second) 	Horizontal frontporch: 88 	Horizontal sync: 44 	Horizontal backporch: 148 	Field 1: 	Vertical frontporch: 2 	Vertical sync: 5 	Vertical backporch: 15 	Field 2: 	Vertical frontporch: 2 	Vertical sync: 5 	Vertical backporch: 16 	Standards: CTA-861 	CTA-861 VIC: 5 	Flags: framerate can be reduced by 1/1.001, half-line, CE-video, has CTA-861 VIC 
[PASS] DV timings: 1080 lines, interlaced
--- kernel messages
[39396.269703] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99035 comm=v4l2-ctl
[39396.278014] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99045 comm=bash
[39396.297622] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[39396.297629] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[39396.297632] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39396.297635] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39397.560206] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39397.575347] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39397.575555] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39397.577367] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39397.578111] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39397.578633] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39397.581223] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39397.581912] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.582185] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.582457] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.582738] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.583001] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.583284] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.583582] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.583848] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.584100] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.584384] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.584655] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.584920] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.585196] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.585446] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.585721] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.585973] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.607732] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.636099] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.662701] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.690369] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39397.697405] elgato_gchd 1-2:1.0: START poll=425 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39397.697814] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39398.130960] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39398.173359] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39398.224791] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39398.269479] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39398.315017] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39406.045087] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99092 comm=v4l2-ctl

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
capture: 9224192 bytes, ~11890 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~11890 kbit/s, decode errors 1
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
capture: 9355264 bytes, ~11930 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~11930 kbit/s, decode errors 1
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
[39406.718392] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99112 comm=v4l2-ctl
[39406.723639] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99115 comm=v4l2-ctl
[39406.730380] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99126 comm=bash
[39406.757100] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[39406.757108] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[39406.757112] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39406.757115] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39408.052294] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39408.072282] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39408.072648] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39408.073956] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39408.074646] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39408.075282] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39408.078462] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39408.079429] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.079815] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.080158] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.080539] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.080929] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.081351] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.081751] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.082120] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.082544] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.082932] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.083286] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.083676] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.084041] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.084504] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.084877] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.085214] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.115519] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.147566] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39408.177847] elgato_gchd 1-2:1.0: START poll=292 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39408.178321] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39408.572807] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39408.615738] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39408.658189] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39408.711699] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39408.755980] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39416.370227] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99172 comm=v4l2-ctl
[39416.374132] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99175 comm=v4l2-ctl
[39416.381151] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99186 comm=bash
[39416.403871] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[39416.403877] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[39416.403879] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39416.403882] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39417.613017] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39417.629427] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39417.629735] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39417.631093] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39417.631827] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39417.632311] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39417.635355] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39417.636125] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.636449] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.636764] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.637050] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.637337] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.637637] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.637929] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.638208] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.638502] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.638810] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.639088] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.639377] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.639684] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.639994] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.640339] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.640648] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.668647] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.699017] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.728872] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39417.751697] elgato_gchd 1-2:1.0: START poll=367 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39417.752112] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39418.123645] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39418.123798] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39418.170980] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39418.214032] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39418.260865] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39418.305398] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39425.983357] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99233 comm=v4l2-ctl
[39425.986879] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99236 comm=v4l2-ctl
[39425.993310] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99247 comm=bash
[39426.017067] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[39426.017072] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[39426.017075] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39426.017077] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39427.221589] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39427.236682] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39427.236999] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39427.238120] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39427.238638] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39427.239111] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39427.242733] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39427.243443] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.243763] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.244075] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.244377] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.244673] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.244977] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.245293] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.245602] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.245892] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.246198] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.246504] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.246828] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.247138] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.247481] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.247799] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.248107] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.273851] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.304947] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.335619] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39427.359047] elgato_gchd 1-2:1.0: START poll=379 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39427.359506] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39427.888386] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39427.888587] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39428.007423] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39428.249709] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39428.499320] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39428.686822] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39435.802124] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99292 comm=v4l2-ctl

=== component: Allow 50/60 fps (1080i)
[SKIP] Allow 50/60 fps: not for 1080i
--- kernel messages


=== component: bitrate: CBR measured (1080i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 12s
capture: 40300544 bytes, ~31219 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=tt r_frame_rate=60000/1001  ~31219 kbit/s, decode errors 1
[PASS] CBR 30000 kbit/s measured (31219 kbit/s)
--- kernel messages
[39437.151897] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99325 comm=v4l2-ctl
[39437.158309] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99332 comm=v4l2-ctl
[39437.161620] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99334 comm=v4l2-ctl
[39437.167273] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99344 comm=bash
[39437.184488] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[39437.184493] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[39437.184496] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39437.184498] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39438.290016] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39438.306817] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39438.307078] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39438.308386] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39438.308963] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[39438.309665] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39438.313468] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39438.314515] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.314898] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.315251] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.315552] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.315844] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.316118] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.316390] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.316693] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.316992] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.317248] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.317502] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.317797] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.318085] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.318368] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.318643] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.318925] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.343118] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.371543] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.398369] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.424777] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39438.428966] elgato_gchd 1-2:1.0: START poll=416 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39438.429401] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39438.837439] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39438.854440] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39438.870892] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39438.889045] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39438.905272] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 1080p60
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 60 Hz (NTSC) source's output to 1080p60. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 24727552 bytes, ~31203 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~31203 kbit/s, decode errors 1
[PASS] stream 1920x1080 (30/1|30000/1001) progressive
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 1920 	Active height: 1080 	Total width: 2200 	Total height: 1125 	Frame format: progressive 	Polarities: +vsync +hsync 	Pixelclock: 74250000 Hz (30.00 frames per second) 	Horizontal frontporch: 88 	Horizontal sync: 44 	Horizontal backporch: 148 	Vertical frontporch: 4 	Vertical sync: 5 	Vertical backporch: 36 	Standards: CTA-861 	CTA-861 VIC: 34 	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC 
[PASS] DV timings: 1080 lines, progressive
--- kernel messages
[39513.868950] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99472 comm=v4l2-ctl
[39513.876693] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99482 comm=bash
[39513.897634] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf5
[39513.897647] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[39513.897649] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39513.897651] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39515.000578] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39515.015880] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39515.016099] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39515.017536] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39515.018332] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39515.018779] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39515.021829] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39515.022585] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.022862] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.023136] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.023479] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.023783] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.024053] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.024342] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.024623] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.024889] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.025171] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.025491] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.025763] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.026048] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.026375] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.026725] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.027028] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.052240] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.083519] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39515.088289] elgato_gchd 1-2:1.0: START poll=215 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39515.089105] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39515.517735] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39515.534027] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39515.550960] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39515.567408] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39515.584089] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39524.357742] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99530 comm=v4l2-ctl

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
capture: 9551872 bytes, ~12053 kbit/s; codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=1280 height=720 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~12053 kbit/s, decode errors 1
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
capture: 2224128 bytes, ~2866 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~2866 kbit/s, decode errors 1
[PASS] stream 480x360 (30/1|30000/1001) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[39524.994143] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99550 comm=v4l2-ctl
[39524.999164] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99553 comm=v4l2-ctl
[39525.005410] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99564 comm=bash
[39525.021634] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf5
[39525.021639] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[39525.021641] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39525.021643] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39526.119222] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39526.137296] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39526.137641] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39526.139801] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39526.140423] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39526.140888] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39526.143406] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39526.144827] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.145362] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.145748] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.146057] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.146380] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.146698] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.146985] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.147279] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.147590] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.148053] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.148369] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.148674] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.148991] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.149304] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.149622] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.149948] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.176111] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.206581] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39526.209425] elgato_gchd 1-2:1.0: START poll=210 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39526.209886] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39526.621995] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39526.664918] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39526.707919] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39526.760305] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39526.803775] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39534.665848] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99610 comm=v4l2-ctl
[39534.669151] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99613 comm=v4l2-ctl
[39534.675294] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99624 comm=bash
[39534.698255] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf4
[39534.698263] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[39534.698267] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39534.698271] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39535.790155] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39535.806666] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39535.806906] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39535.808227] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39535.808836] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39535.809423] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39535.812609] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39535.813390] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.813770] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.814087] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.814413] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.814768] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.815083] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.815410] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.815720] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.816039] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.816343] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.816667] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.816958] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.817267] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.817583] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.817882] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.818184] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.843642] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.875982] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39535.879034] elgato_gchd 1-2:1.0: START poll=210 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39535.879511] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39536.268419] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39536.268569] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39536.316283] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39536.359431] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39536.406027] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39536.450306] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39544.098154] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99670 comm=v4l2-ctl
[39544.102236] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99673 comm=v4l2-ctl
[39544.108161] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99684 comm=bash
[39544.130976] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf5
[39544.130989] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[39544.130999] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39544.131004] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39545.378311] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39545.396893] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39545.397260] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39545.398582] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39545.399407] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39545.400254] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39545.403250] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39545.404229] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.404628] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.405006] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.405402] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.405896] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.406403] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.406831] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.407234] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.407610] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.408122] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.408505] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.408864] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.409213] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.409592] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.409980] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.410354] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.437936] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39545.468926] elgato_gchd 1-2:1.0: START poll=198 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39545.469356] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39546.014346] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39546.014538] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39546.133311] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39546.380023] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39546.628941] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39546.818254] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39553.912348] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99729 comm=v4l2-ctl

=== component: Allow 50/60 fps (1080p60)
[SKIP] Allow 50/60 fps: not for 1080p60
--- kernel messages


=== component: bitrate: CBR measured (1080p60)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
capturing 12s
capture: 39579648 bytes, ~31011 kbit/s; codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=1920 height=1080 display_aspect_ratio=16:9 field_order=progressive r_frame_rate=30000/1001  ~31011 kbit/s, decode errors 1
[PASS] CBR 30000 kbit/s measured (31011 kbit/s)
--- kernel messages
[39555.192334] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99762 comm=v4l2-ctl
[39555.197905] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99769 comm=v4l2-ctl
[39555.200489] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99771 comm=v4l2-ctl
[39555.207336] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99781 comm=bash
[39555.224467] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbbf5
[39555.224475] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=30/1 interlaced=0 signal_present=1
[39555.224479] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39555.224482] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39556.529022] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39556.555123] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39556.555867] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39556.557121] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39556.558053] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=30/1 interlaced=0
[39556.559005] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39556.561364] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39556.562467] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.562885] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.563386] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.563863] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.564415] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.564827] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.565582] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.566077] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.566898] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.567481] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.568201] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.568900] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.569340] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.569775] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.570200] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.570854] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.600235] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39556.627320] elgato_gchd 1-2:1.0: START poll=173 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39556.627847] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39557.057663] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39557.074878] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39557.091985] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39557.108564] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39557.125492] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 576i
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=30000000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. The 60 Hz (NTSC) modes are done. Connect the 50 Hz (PAL) source to the Elgato's Component input (or switch the same source to 50 Hz) and set its output to 576i. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 9420800 bytes, ~11962 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11962 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1|25/1) tt
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 576 	Total width: 864 	Total height: 625 	Frame format: interlaced 	Polarities: -vsync -hsync 	Pixelclock: 13500000 Hz (50.00 fields per second) 	Horizontal frontporch: 12 	Horizontal sync: 63 	Horizontal backporch: 69 	Field 1: 	Vertical frontporch: 2 	Vertical sync: 3 	Vertical backporch: 19 	Field 2: 	Vertical frontporch: 2 	Vertical sync: 3 	Vertical backporch: 20 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 21 	Flags: half-line, CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 576 lines, interlaced
--- kernel messages
[39714.984578] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99915 comm=v4l2-ctl
[39714.995367] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99925 comm=bash
[39715.012638] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[39715.012644] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[39715.012647] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[39715.012650] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[39716.160660] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39716.175817] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39716.176097] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39716.177339] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39716.178022] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[39716.178515] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39716.181778] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39716.182599] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.182938] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.183299] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.183638] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.183976] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.184354] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.184677] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.185101] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.185451] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.185779] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.186125] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.186476] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.186815] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.187233] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.187557] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.187930] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.215587] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.248931] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.281495] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39716.301485] elgato_gchd 1-2:1.0: START poll=352 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39716.302019] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39716.698992] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39716.744603] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39716.789650] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39716.834481] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39716.881443] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39724.237992] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99974 comm=v4l2-ctl

=== component: output sizes (576i)
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x576
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 640x480 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 9289728 bytes, ~11909 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~11909 kbit/s, decode errors 1
[PASS] stream 640x480 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd --list-framesizes MPEG
ioctl: VIDIOC_ENUM_FRAMESIZES
	Size: Discrete 720x576
	Size: Discrete 640x480
	Size: Discrete 480x360
[PASS] 480x360 offered
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 1568768 bytes, ~2091 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 0
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~2091 kbit/s, decode errors 0
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[39724.964824] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99994 comm=v4l2-ctl
[39724.972398] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=99997 comm=v4l2-ctl
[39724.980330] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100008 comm=bash
[39725.003714] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0x9ab9
[39725.003729] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[39725.003734] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[39725.003738] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[39726.234967] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39726.250245] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39726.250472] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39726.251808] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39726.252612] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[39726.253207] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39726.256217] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39726.256900] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.257377] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.257648] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.257932] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.258419] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.258727] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.258998] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.259509] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.259778] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.260075] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.260376] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.260653] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.260938] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.261253] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.261539] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.261812] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.286195] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.318655] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.354693] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.383477] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39726.395563] elgato_gchd 1-2:1.0: START poll=438 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39726.396494] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39726.789447] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39726.789633] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39726.837264] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39726.881488] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39726.926548] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39726.971764] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39734.463441] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100055 comm=v4l2-ctl
[39734.467686] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100058 comm=v4l2-ctl
[39734.477435] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100069 comm=bash
[39734.501095] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9abe
[39734.501102] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[39734.501105] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[39734.501108] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[39735.877012] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39735.893077] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39735.893298] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39735.894467] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39735.895152] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[39735.895666] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39735.899048] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39735.899857] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.900220] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.900539] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.900874] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.901249] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.901557] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.901866] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.902206] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.902518] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.902816] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.903124] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.903435] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.903740] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.904067] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.904395] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.904684] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.929270] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.957910] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39735.986929] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39736.016916] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39736.038585] elgato_gchd 1-2:1.0: START poll=469 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39736.039020] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39736.648069] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39736.648216] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39736.906475] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39737.187361] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39737.427262] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39737.618046] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39744.243476] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100114 comm=v4l2-ctl

=== component: Allow 50/60 fps (576i)
[SKIP] Allow 50/60 fps: not for 576i
--- kernel messages


=== component: bitrate: CBR measured (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
capturing 12s
capture: 14979072 bytes, ~11911 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11911 kbit/s, decode errors 1
[PASS] CBR 11250 kbit/s measured (11911 kbit/s)
--- kernel messages
[39745.543147] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100147 comm=v4l2-ctl
[39745.553191] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100154 comm=v4l2-ctl
[39745.556857] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100156 comm=v4l2-ctl
[39745.563679] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100166 comm=bash
[39745.583141] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[39745.583151] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[39745.583167] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[39745.583171] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[39746.980327] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39747.003949] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39747.004565] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39747.005684] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39747.006589] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[39747.007325] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39747.010015] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39747.010998] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.011421] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.011826] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.012151] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.012505] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.013345] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.013667] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.014002] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.014323] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.014646] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.014954] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.015279] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.015651] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.015974] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.016304] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.016629] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.042796] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.072330] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.100579] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.130580] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39747.149498] elgato_gchd 1-2:1.0: START poll=453 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39747.149993] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39747.548133] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39747.593399] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39747.637923] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39747.683388] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39747.729598] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
----- 576p
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,allow_50_60_fps=1
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 50 Hz (PAL) source's output to 576p. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.

=== component: capture at the source size, DV timings (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
capturing 8s
capture: 12845056 bytes, ~15760 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15760 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
$ sh -c v4l2-ctl -d /dev/elgato-gchd --get-dv-timings | tr '\n' ' '
DV timings: 	Active width: 720 	Active height: 576 	Total width: 864 	Total height: 625 	Frame format: progressive 	Polarities: -vsync -hsync 	Pixelclock: 27000000 Hz (50.00 frames per second) 	Horizontal frontporch: 12 	Horizontal sync: 64 	Horizontal backporch: 68 	Vertical frontporch: 5 	Vertical sync: 5 	Vertical backporch: 39 	Standards: CTA-861 	Picture aspect: 4:3 	CTA-861 VIC: 17 	Flags: CE-video, has picture aspect, has CTA-861 VIC 
[PASS] DV timings: 576 lines, progressive
--- kernel messages
[39806.470898] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100293 comm=v4l2-ctl
[39806.479700] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100303 comm=bash
[39806.500150] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[39806.500156] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39806.500158] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39806.500160] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39807.560898] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39807.582674] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39807.583038] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39807.584512] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39807.585191] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39807.585749] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39807.588784] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39807.589689] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.590033] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.590405] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.590756] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.591140] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.591509] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.591919] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.592418] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.592801] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.593208] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.593535] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.594012] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.594505] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.594928] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.595283] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.595575] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.623081] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.650689] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39807.668070] elgato_gchd 1-2:1.0: START poll=267 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39807.668449] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39807.996250] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39808.031150] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39808.064457] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39808.099217] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39808.131914] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39816.040798] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100351 comm=v4l2-ctl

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
capture: 1437696 bytes, ~1867 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=25/1  ~1867 kbit/s, decode errors 1
[PASS] stream 480x360 (25/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[39816.679489] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100371 comm=v4l2-ctl
[39816.684124] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100374 comm=v4l2-ctl
[39816.692683] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100385 comm=bash
[39816.713914] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[39816.713923] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39816.713927] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39816.713931] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39817.844933] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39817.862093] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39817.862318] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39817.863208] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39817.863820] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39817.864282] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39817.868031] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39817.868747] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.869305] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.869653] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.870015] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.870345] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.870662] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.870964] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.871383] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.871681] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.871978] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.872460] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.872742] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.873181] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.873474] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.873779] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.874257] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.900822] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.930571] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39817.947436] elgato_gchd 1-2:1.0: START poll=259 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39817.947851] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39818.300883] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39818.301422] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39818.348559] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39818.394223] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39818.438454] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39818.483400] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39826.019124] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100431 comm=v4l2-ctl
[39826.024208] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100434 comm=v4l2-ctl
[39826.039759] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100447 comm=bash
[39826.060276] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[39826.060282] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39826.060284] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39826.060287] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39827.321687] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39827.339133] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39827.339750] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39827.341244] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39827.342116] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39827.342592] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39827.345205] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39827.346136] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.346548] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.346917] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.347288] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.347654] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.348060] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.348440] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.348799] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.349180] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.349538] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.349927] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.350397] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.350767] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.351175] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.351531] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.351956] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.378901] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.414629] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39827.424960] elgato_gchd 1-2:1.0: START poll=226 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39827.425463] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39827.993417] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[39827.993573] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39828.333820] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39828.653178] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39828.932492] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39829.178206] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39835.937261] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100490 comm=v4l2-ctl

=== component: Allow 50/60 fps (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=0
capturing 8s
capture: 13017088 bytes, ~15874 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15874 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
$ v4l2-ctl -d /dev/elgato-gchd -c allow_50_60_fps=1
capturing 8s
capture: 12689408 bytes, ~15861 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15861 kbit/s, decode errors 1
[PASS] stream 720x576 (50/1) progressive
[PASS] on: 50 frames per second counted (50.0 frames/s)
--- kernel messages
[39836.613619] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100509 comm=v4l2-ctl
[39836.620557] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100514 comm=v4l2-ctl
[39836.628682] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100525 comm=bash
[39836.643039] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[39836.643049] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39836.643051] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39836.643053] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39837.659670] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39837.675498] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39837.675691] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39837.677597] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39837.678436] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39837.679032] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39837.681559] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39837.682554] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.683018] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.683719] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.684314] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.684831] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.685133] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.685416] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.685687] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.685976] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.686281] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.686554] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.686817] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.687131] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.687402] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.687713] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.688031] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.711944] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.739473] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39837.761116] elgato_gchd 1-2:1.0: START poll=267 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39837.761592] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39838.088463] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39838.123589] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39838.156204] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39838.191061] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39838.225309] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39846.043360] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100568 comm=v4l2-ctl
[39846.050239] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100578 comm=bash
[39846.074619] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[39846.074698] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39846.074703] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39846.074707] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39847.200509] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39847.216000] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39847.216318] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39847.217553] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39847.218268] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39847.219027] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39847.222069] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39847.222811] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.223356] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.223655] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.223959] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.224293] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.224627] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.224928] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.225239] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.225552] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.225853] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.226171] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.226476] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.226776] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.227092] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.227408] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.227712] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.253516] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.288695] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39847.301502] elgato_gchd 1-2:1.0: START poll=244 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39847.301923] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39847.628293] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39847.663853] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39847.697475] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39847.732167] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39847.764884] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: bitrate: CBR measured (576p)
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 12s
capture: 20869120 bytes, ~15809 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15809 kbit/s, decode errors 1
[PASS] CBR 15000 kbit/s measured (15809 kbit/s)
--- kernel messages
[39856.230206] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100641 comm=v4l2-ctl
[39856.237926] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100647 comm=v4l2-ctl
[39856.240391] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100649 comm=v4l2-ctl
[39856.246085] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100660 comm=bash
[39856.261278] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[39856.261284] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39856.261286] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39856.261289] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39857.296525] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39857.314387] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39857.314740] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39857.316060] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39857.317861] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39857.319012] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39857.320882] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39857.321778] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.322123] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.322520] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.322872] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.323241] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.323596] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.323993] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.324300] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.324588] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.325012] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.325300] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.325597] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.325882] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.326172] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.326450] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.326718] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.349831] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.375526] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39857.379860] elgato_gchd 1-2:1.0: START poll=217 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39857.380252] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39857.706941] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39857.742234] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39857.775652] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39857.810146] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39857.842465] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: picture settings measured
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 10924032 bytes, ~15831 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15831 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 98.5 27.1 299.0 57.0 162.1
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 98.5, saturation 27.1, hue 299.0, Y 10-90% 57.0-162.1
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=100
capturing 7s
capture: 10530816 bytes, ~15717 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15717 kbit/s, decode errors 1
picture brightness=100: 240.7 26.9 298.3 228.0 254.0
  picture brightness=100: Y 240.7, saturation 26.9, hue 298.3, Y 10-90% 228.0-254.0
[PASS] brightness +100: brighter (Y 98.5 -> 240.7)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=-100
capturing 7s
capture: 10661888 bytes, ~15679 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15679 kbit/s, decode errors 1
picture brightness=-100: 2.7 27.1 299.1 1.0 7.5
  picture brightness=-100: Y 2.7, saturation 27.1, hue 299.1, Y 10-90% 1.0-7.5
[PASS] brightness -100: darker (Y 98.5 -> 2.7)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,saturation=-100
capturing 7s
capture: 10924032 bytes, ~15718 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15718 kbit/s, decode errors 1
picture brightness=0,saturation=-100: 107.9 0.0 0.0 70.0 170.0
  picture brightness=0,saturation=-100: Y 107.9, saturation 0.0, hue 0.0, Y 10-90% 70.0-170.0
[PASS] saturation -100: no colour (saturation 27.1 -> 0.0)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=100
capturing 7s
capture: 10530816 bytes, ~15835 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15835 kbit/s, decode errors 1
picture saturation=100: 98.7 52.8 298.7 57.1 162.2
  picture saturation=100: Y 98.7, saturation 52.8, hue 298.7, Y 10-90% 57.1-162.2
[PASS] saturation +100: more colour (saturation 27.1 -> 52.8)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0,contrast=100
capturing 7s
capture: 10661888 bytes, ~15795 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15795 kbit/s, decode errors 1
picture saturation=0,contrast=100: 184.3 26.9 298.2 124.0 254.0
  picture saturation=0,contrast=100: Y 184.3, saturation 26.9, hue 298.2, Y 10-90% 124.0-254.0
[PASS] contrast +100: wider luma spread (spread 105.1 -> 130)
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=-100
capturing 7s
capture: 10661888 bytes, ~15679 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15679 kbit/s, decode errors 1
picture contrast=-100: 16.0 27.1 299.1 16.0 16.0
  picture contrast=-100: Y 16.0, saturation 27.1, hue 299.1, Y 10-90% 16.0-16.0
[PASS] contrast -100: narrower luma spread (spread 105.1 -> 0)
$ sh -c v4l2-ctl -d /dev/elgato-gchd -l | grep -E '^ *hue ' | grep -v inactive
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=slider
[PASS] hue control active
$ v4l2-ctl -d /dev/elgato-gchd -c contrast=0,hue=90
capturing 7s
capture: 10661888 bytes, ~15795 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15795 kbit/s, decode errors 1
picture contrast=0,hue=90: 107.9 26.6 329.1 70.0 170.0
  picture contrast=0,hue=90: Y 107.9, saturation 26.6, hue 329.1, Y 10-90% 70.0-170.0
[PASS] hue +90: colours shifted (hue 299.0 -> 329.1)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=-90
capturing 7s
capture: 10661888 bytes, ~15795 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15795 kbit/s, decode errors 1
picture hue=-90: 98.5 27.5 268.4 56.9 162.1
  picture hue=-90: Y 98.5, saturation 27.5, hue 268.4, Y 10-90% 56.9-162.1
[PASS] hue -90: colours shifted (hue 299.0 -> 268.4)
$ v4l2-ctl -d /dev/elgato-gchd -c hue=0
capturing 10s
during capture: v4l2-ctl -d /dev/elgato-gchd -c saturation=-100
capture: 16551936 bytes, ~15763 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15763 kbit/s, decode errors 1
$ kcount encoder restart
0
[PASS] no encoder restart for a picture change
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0
--- kernel messages
[39870.723394] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100711 comm=v4l2-ctl
[39870.728978] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100714 comm=v4l2-ctl
[39870.734557] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100723 comm=bash
[39870.755923] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[39870.755928] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39870.755931] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39870.755934] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39871.813279] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39871.828154] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39871.828347] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39871.829504] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39871.830034] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39871.830651] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39871.834091] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39871.834747] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.835212] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.835489] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.835750] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.836242] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.836585] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.836874] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.837349] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.837627] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.837876] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.838320] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.838584] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.838835] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.839414] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.839692] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.839991] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.865048] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.892853] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39871.913433] elgato_gchd 1-2:1.0: START poll=267 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39871.913866] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39872.239597] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39872.274514] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39872.308075] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39872.342768] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39872.375640] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39879.902663] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100808 comm=v4l2-ctl
[39879.910176] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100817 comm=bash
[39879.928543] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4
[39879.928556] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39879.928561] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39879.928565] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39881.148027] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39881.167208] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39881.167568] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39881.169058] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39881.169893] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39881.170601] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39881.173314] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39881.174126] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.174472] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.174802] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.175187] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.175546] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.175874] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.176252] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.176581] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.176921] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.177269] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.177571] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.177889] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.178299] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.178663] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.179010] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.179336] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.205696] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.235913] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39881.252661] elgato_gchd 1-2:1.0: START poll=259 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39881.253092] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39881.579784] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39881.615323] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39881.648612] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39881.683296] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39881.717285] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39888.917051] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100892 comm=v4l2-ctl
[39888.923854] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100901 comm=bash
[39888.942428] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[39888.942435] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39888.942438] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39888.942440] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39890.128572] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39890.143636] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39890.144095] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39890.145549] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39890.146270] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39890.147128] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39890.149714] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39890.150646] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.151001] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.151344] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.151640] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.151993] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.152367] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.152687] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.153043] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.153396] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.153720] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.154031] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.154368] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.154665] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.155012] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.155319] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.155612] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.183240] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.212057] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39890.228990] elgato_gchd 1-2:1.0: START poll=259 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39890.229407] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39890.556585] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39890.590686] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39890.625043] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39890.658697] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39890.693065] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39897.779772] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100975 comm=v4l2-ctl
[39897.784896] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=100984 comm=bash
[39897.806072] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[39897.806084] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39897.806089] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39897.806092] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39898.836106] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39898.851569] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39898.851838] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39898.853271] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39898.853825] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39898.854891] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39898.857591] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39898.858551] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.858934] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.859360] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.859710] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.860110] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.860487] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.860837] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.861229] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.861590] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.862257] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.862813] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.863228] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.863591] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.863966] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.864382] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.864769] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.892385] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.918505] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39898.936892] elgato_gchd 1-2:1.0: START poll=271 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39898.937320] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39899.263045] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39899.298813] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39899.332004] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39899.366095] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39899.400562] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39906.691645] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101062 comm=v4l2-ctl
[39906.699526] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101071 comm=bash
[39906.725195] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[39906.725205] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39906.725209] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39906.725213] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39907.948158] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39907.964900] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39907.965275] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39907.966480] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39907.967026] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39907.967680] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39907.971156] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39907.971931] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.972386] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.972691] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.973134] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.973451] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.973739] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.974055] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.974392] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.974687] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.975051] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.975384] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.975671] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.976208] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.976508] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.976797] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39907.977304] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39908.004229] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39908.043289] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39908.050377] elgato_gchd 1-2:1.0: START poll=218 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39908.050916] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39908.378570] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39908.414782] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39908.447820] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39908.482164] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39908.514360] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39916.015430] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101145 comm=v4l2-ctl
[39916.021697] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101154 comm=bash
[39916.040979] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[39916.040985] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39916.040988] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39916.040991] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39917.216198] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39917.231432] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39917.231748] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39917.232937] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39917.233564] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39917.234203] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39917.237510] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39917.238209] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.238495] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.238771] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.239073] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.239360] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.239637] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.239919] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.240484] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.240776] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.241192] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.241485] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.241763] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.242068] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.242378] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.242668] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.242980] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.267167] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.297655] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39917.317004] elgato_gchd 1-2:1.0: START poll=262 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39917.317412] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39917.644859] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39917.679384] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39917.713139] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39917.747464] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39917.780177] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39925.172468] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101230 comm=v4l2-ctl
[39925.179701] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101239 comm=bash
[39925.199308] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4
[39925.199320] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39925.199323] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39925.199327] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39926.352416] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39926.374190] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39926.374500] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39926.376087] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39926.376663] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39926.377221] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39926.380444] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39926.381348] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.381722] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.382111] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.382474] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.382833] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.383559] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.383992] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.384372] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.384753] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.385130] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.385595] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.385982] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.386356] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.386694] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.387151] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.387539] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.419612] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.449374] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39926.459692] elgato_gchd 1-2:1.0: START poll=235 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39926.460169] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39926.786677] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39926.821784] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39926.855661] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39926.889444] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39926.923278] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39933.825216] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101316 comm=v4l2-ctl
[39933.828721] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101321 comm=v4l2-ctl
[39933.834647] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101330 comm=bash
[39933.857605] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[39933.857611] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39933.857615] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39933.857617] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39935.033630] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39935.048933] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39935.049141] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39935.050383] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39935.051116] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39935.051700] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39935.054904] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39935.055630] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.055906] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.056210] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.056472] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.056760] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.057078] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.057541] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.057859] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.058247] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.058542] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.058825] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.059153] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.059459] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.059728] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.060007] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.060322] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.085193] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.113659] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39935.134513] elgato_gchd 1-2:1.0: START poll=271 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39935.134933] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39935.462742] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39935.498342] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39935.532778] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39935.566145] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39935.598983] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39942.966049] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101403 comm=v4l2-ctl
[39942.973982] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101412 comm=bash
[39942.994048] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[39942.994054] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39942.994057] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39942.994060] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39944.170522] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39944.187096] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39944.187314] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39944.188564] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39944.189522] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39944.190274] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39944.193240] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39944.194063] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.194363] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.194708] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.195232] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.195538] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.195848] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.196182] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.196967] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.197547] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.198408] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.199800] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.200434] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.200736] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.201261] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.201559] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.201889] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.229666] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.259146] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39944.272566] elgato_gchd 1-2:1.0: START poll=232 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39944.273165] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39944.599982] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39944.634346] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39944.667720] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39944.702053] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39944.735485] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39952.184267] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101484 comm=v4l2-ctl
[39952.503107] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101500 comm=bash
[39952.518203] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[39952.518209] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39952.518212] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39952.518214] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39953.713201] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39953.728732] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39953.728983] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39953.730354] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39953.731041] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39953.731717] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39953.734711] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39953.735520] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.735840] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.736192] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.736500] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.736877] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.737239] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.737528] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.737835] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.738196] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.738520] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.738867] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.739197] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.739497] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.739808] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.740148] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.740468] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.766334] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.796439] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39953.814243] elgato_gchd 1-2:1.0: START poll=263 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39953.814646] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39954.142076] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39954.177849] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39954.211922] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39954.245293] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39954.279149] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39956.510955] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101503 comm=v4l2-ctl
[39964.453807] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101548 comm=v4l2-ctl

=== component: bitrate: VBR, limits, per output size, change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=15000000
capturing 10s
capture: 16420864 bytes, ~15789 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15789 kbit/s, decode errors 1
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=8000000
capturing 10s
capture: 4968448 bytes, ~4777 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~4777 kbit/s, decode errors 1
[PASS] VBR at the lowest: lower than CBR at the highest (VBR 4777, CBR 15789 kbit/s)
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
capture: 21196800 bytes, ~21519 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 6
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~21519 kbit/s, decode errors 6
$ v video_bitrate
13000000
[PASS] bitrate changed while capturing
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101742 comm=bash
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
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=278 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101745 comm=v4l2-ctl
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
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=260 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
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
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101783 comm=v4l2-ctl
[PASS] encoder restarted for it
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate=15000000
--- kernel messages
[39965.111753] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101567 comm=v4l2-ctl
[39965.119321] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101571 comm=v4l2-ctl
[39965.123119] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101577 comm=v4l2-ctl
[39965.128724] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101587 comm=bash
[39965.152454] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4
[39965.152465] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39965.152467] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39965.152469] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39966.414348] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39966.433610] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39966.434233] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39966.436100] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39966.436582] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39966.437281] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39966.439684] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39966.440509] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.440809] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.441132] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.441417] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.441693] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.442291] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.442685] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.443109] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.443415] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.443696] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.444176] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.444602] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.445125] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.445519] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.445871] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.446400] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.477954] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.507375] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39966.519197] elgato_gchd 1-2:1.0: START poll=239 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39966.519616] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39966.847111] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39966.882721] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39966.916609] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39966.951220] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39966.983438] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39976.831095] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101622 comm=v4l2-ctl
[39976.838634] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101631 comm=bash
[39976.855471] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[39976.855477] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39976.855479] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39976.855483] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39978.054735] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39978.070247] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39978.070457] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39978.071836] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39978.072422] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39978.072887] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39978.076206] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39978.076943] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.077237] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.077519] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.077814] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.078124] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.078427] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.078709] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.078991] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.079283] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.079577] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.079864] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.080158] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.080478] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.080770] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.081064] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.081367] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.109132] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.139341] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39978.155886] elgato_gchd 1-2:1.0: START poll=242 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39978.156401] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39978.588222] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39978.713444] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39978.834992] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39978.957531] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39979.095170] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39988.943716] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101670 comm=v4l2-ctl
[39988.948085] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101674 comm=v4l2-ctl
[39988.950133] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101676 comm=v4l2-ctl
[39988.952354] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101678 comm=v4l2-ctl
[39988.955774] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101683 comm=v4l2-ctl
[39988.959180] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101686 comm=v4l2-ctl
[39988.963430] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101692 comm=v4l2-ctl
[39988.967694] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101696 comm=v4l2-ctl
[39988.970948] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101700 comm=v4l2-ctl
[39988.976498] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101705 comm=v4l2-ctl
[39988.979838] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101709 comm=v4l2-ctl
[39988.983531] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101714 comm=v4l2-ctl
[39988.987147] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101718 comm=v4l2-ctl
[39988.992491] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101723 comm=v4l2-ctl
[39988.996613] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101727 comm=v4l2-ctl
[39989.325871] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101742 comm=bash
[39989.355508] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[39989.355516] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[39989.355520] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[39989.355523] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[39990.424680] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[39990.440111] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39990.440313] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39990.442196] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39990.442712] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39990.443152] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39990.446042] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39990.446668] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.446925] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.447241] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.447517] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.448214] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.448730] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.449091] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.449375] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.449647] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.449954] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.450249] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.450518] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.450787] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.451059] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.451341] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.451617] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.474794] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.501961] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39990.525382] elgato_gchd 1-2:1.0: START poll=278 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39990.525812] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39990.852381] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39990.887294] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39990.920781] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39990.955262] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39990.988406] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[39994.327124] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101745 comm=v4l2-ctl
[39994.327269] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[39995.025460] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[39995.025684] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[39995.027324] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[39995.028253] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[39995.028772] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[39995.029614] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.029914] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.030427] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.030712] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.031018] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.031331] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39995.032097] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.032395] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.032680] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.033160] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.033455] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.033741] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.034270] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.034577] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.034918] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.035432] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.035743] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.036210] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.036504] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.036820] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.037341] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.037625] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.063127] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.093579] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[39995.110975] elgato_gchd 1-2:1.0: START poll=260 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[39995.111424] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[39995.111427] elgato_gchd 1-2:1.0: component output now 0
[39995.443249] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[39995.484550] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[39995.522823] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[39995.561602] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[39995.601556] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40005.196671] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101783 comm=v4l2-ctl
[40005.517674] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101795 comm=v4l2-ctl

=== component: source mode change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source in 576p. Change the source's output to 576i while it shows, and wait until the picture is back in 576i (close the window if it freezes; it reopens).
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101860 comm=read_thread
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
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=271 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=744 bytes=48758784 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
elgato_gchd 1-2:1.0: component poll: 2B=ba 2A=f2 raw6665=0xb4a0 raw6867=0xa6b4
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
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=325 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=218 bytes=14286848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=333 bytes=21823488 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[PASS] change to 576i followed
capturing 8s
capture: 9289728 bytes, ~11948 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11948 kbit/s, decode errors 0
[PASS] stream 720x576 (50/1|25/1) tt
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato Component' shows the source. Set the 50 Hz (PAL) source's output to 576p. Keep a bright, colourful picture on screen. If the picture freezes, close the window (it reopens). The window closes when you press Enter.
--- kernel messages
[40006.191813] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101837 comm=v4l2-ctl
[40006.639025] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101860 comm=read_thread
[40006.654860] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40006.654866] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40006.654869] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40006.654871] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40007.894467] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40007.909466] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40007.909673] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40007.910853] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40007.911437] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40007.911865] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40007.915392] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40007.916143] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.916425] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.916711] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.917031] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.917338] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.917615] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.917928] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.918237] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.918512] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.918798] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.919113] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.919450] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.919742] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.920027] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.920302] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.920589] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.944719] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.973225] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40007.995053] elgato_gchd 1-2:1.0: START poll=271 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40007.995499] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40008.320866] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40008.356316] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40008.389625] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40008.424435] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40008.457188] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40037.262483] elgato_gchd 1-2:1.0: component poll: 2B=ba 2A=f2 raw6665=0xb4a0 raw6867=0xa6b4
[40038.097914] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[40038.097922] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[40038.102966] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[40038.957188] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[40038.957195] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[40038.957198] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[40038.957201] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[40040.167985] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40040.192418] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40040.192776] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40040.198684] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40040.199403] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[40040.200216] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40040.201033] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40040.201831] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.202154] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.202481] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.202838] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.203367] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.203918] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.204237] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.204546] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.204856] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.205163] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.205490] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.205884] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.206548] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.207003] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.207319] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.207637] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.243048] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.281397] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.325147] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40040.338319] elgato_gchd 1-2:1.0: START poll=325 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40040.338908] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40040.736825] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40040.782174] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40040.826855] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40040.872339] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40040.918361] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40061.828968] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101914 comm=bash
[40061.845120] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[40061.845127] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[40061.845131] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[40061.845134] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[40063.076051] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40063.093733] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40063.093983] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40063.095572] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40063.096136] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[40063.096783] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40063.099732] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40063.100565] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.100880] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.101186] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.101494] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.101796] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.102113] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.102416] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.102736] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.103068] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.103366] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.103661] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.103975] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.104344] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.104694] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.105282] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.105840] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.131729] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.161469] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.194797] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40063.219173] elgato_gchd 1-2:1.0: START poll=381 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40063.219622] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40063.618175] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40063.663546] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40063.707886] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40063.753353] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40063.799083] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40071.152662] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101960 comm=v4l2-ctl
[40071.256668] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=101981 comm=read_thread
[40071.271250] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0x9ab9
[40071.271259] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[40071.271261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=1
[40071.271264] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=1
[40072.423655] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40072.443581] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40072.443918] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40072.445204] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40072.445801] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=1
[40072.446784] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40072.449545] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40072.450334] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.450631] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.450928] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.451228] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.451512] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.451795] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.452118] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.452423] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.452724] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.453061] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.453359] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.453648] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.453959] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.454249] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.454548] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.454867] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.480249] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.512355] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.541483] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40072.569062] elgato_gchd 1-2:1.0: START poll=394 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40072.569511] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40072.967371] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40073.013318] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40073.057997] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40073.103242] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40073.148896] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40117.258622] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[40118.099488] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[40118.113019] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[40118.874584] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40118.874602] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40118.874606] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40118.874610] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40120.000088] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40120.017430] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40120.017735] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40120.019212] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40120.019773] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40120.020396] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40120.021123] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.021410] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.021690] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.021998] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.022318] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.022593] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.022879] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.023205] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40120.023905] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.024191] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.024471] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.024742] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.025214] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.025571] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.025880] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.026209] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.026525] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.026894] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.027329] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.027787] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.028237] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.028550] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.028844] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.029143] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.059933] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.091736] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40120.102901] elgato_gchd 1-2:1.0: START poll=237 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40120.103497] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40120.430781] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40120.466123] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40120.498857] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40120.533936] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40120.566100] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: audio gain measured
PROMPT: Start the steady sound now (medium volume) into the red/white audio input and leave it on until asked.
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=0
capturing 8s
capture: 12558336 bytes, ~15796 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15796 kbit/s, decode errors 1
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=-6
capturing 8s
capture: 12492800 bytes, ~15813 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15813 kbit/s, decode errors 1
[PASS] gain -6 dB measured (-18.3 -> -24.3 dB)
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=-12
capturing 8s
capture: 13017088 bytes, ~15778 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15778 kbit/s, decode errors 1
[PASS] gain -12 dB measured (-18.3 -> -30.3 dB)
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=6
capturing 8s
capture: 12165120 bytes, ~15798 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15798 kbit/s, decode errors 1
[PASS] gain 6 dB measured (-18.3 -> -12.3 dB)
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=12
capturing 8s
capture: 12754944 bytes, ~15844 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15844 kbit/s, decode errors 1
[PASS] gain +12 dB measured (10-14; less if the sound clips) (-18.3 -> -6.3 dB)
$ v4l2-ctl -d /dev/elgato-gchd -c analog_audio_gain_db=0
PROMPT: Stop the steady sound.
--- kernel messages
[40164.994215] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102033 comm=v4l2-ctl
[40165.003126] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102042 comm=bash
[40165.020527] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40165.020533] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40165.020536] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40165.020538] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40166.219617] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40166.234759] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40166.234979] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40166.236180] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40166.236930] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40166.237343] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40166.240737] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40166.241458] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.241744] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.242039] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.242333] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.242615] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.242953] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.243252] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.243528] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.243816] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.244114] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.244391] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.244672] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.244977] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.245267] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.245552] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.245839] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.272879] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.304829] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40166.320701] elgato_gchd 1-2:1.0: START poll=244 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40166.321344] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40166.648891] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40166.683448] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40166.716758] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40166.752171] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40166.784621] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40174.454732] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102087 comm=v4l2-ctl
[40174.459972] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102096 comm=bash
[40174.478520] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b4
[40174.478525] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40174.478527] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40174.478529] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40175.744160] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40175.760984] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40175.761211] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40175.762494] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40175.763147] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40175.763817] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40175.766903] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40175.767591] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.767905] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.768245] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.768522] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.768822] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.769276] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.769548] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.769870] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.770170] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.770564] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.771292] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.771602] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.771929] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.772254] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.772534] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.772865] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.799912] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.830707] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40175.846505] elgato_gchd 1-2:1.0: START poll=250 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40175.846974] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40176.174460] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40176.209244] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40176.243187] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40176.277337] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40176.310809] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40184.016517] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102144 comm=v4l2-ctl
[40184.030679] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102155 comm=bash
[40184.044349] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[40184.044355] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40184.044358] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40184.044360] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40185.034620] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40185.049842] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40185.050034] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40185.051442] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40185.052027] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40185.052639] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40185.055724] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40185.056908] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.057181] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.057438] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.057708] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.058307] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.058575] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.059024] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.059508] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.060134] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.060401] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.060674] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.061180] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.061443] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.061723] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.062024] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.062297] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.086079] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.112357] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40185.135406] elgato_gchd 1-2:1.0: START poll=287 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40185.135947] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40185.462499] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40185.497525] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40185.530996] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40185.565886] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40185.597824] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40193.549026] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102202 comm=v4l2-ctl
[40193.554843] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102211 comm=bash
[40193.571537] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40193.571542] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40193.571544] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40193.571550] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40194.977879] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40194.994948] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40194.995173] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40194.996386] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40194.997022] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40194.997612] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40195.000922] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40195.001690] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.002094] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.002399] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.002696] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.003046] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.003342] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.003650] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.003981] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.004291] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.004591] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.004897] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.005196] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.005495] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.005938] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.006276] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.006588] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.032746] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.061368] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40195.080493] elgato_gchd 1-2:1.0: START poll=267 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40195.080944] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40195.408754] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40195.444042] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40195.477651] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40195.511357] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40195.544657] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40203.058184] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102260 comm=v4l2-ctl
[40203.064227] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102269 comm=bash
[40203.083793] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[40203.083798] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40203.083801] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40203.083802] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40204.195429] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40204.212596] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40204.212969] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40204.213858] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40204.214404] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40204.214972] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40204.218659] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40204.219423] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.219752] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.220063] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.220379] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.220686] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.221014] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.221321] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.221623] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.221930] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.222264] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.222612] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.222942] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.223262] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.223737] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.224192] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.224499] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.253377] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.282888] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40204.298342] elgato_gchd 1-2:1.0: START poll=240 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40204.298897] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40204.625155] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40204.659916] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40204.693170] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40204.727439] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40204.760177] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40212.668130] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102318 comm=v4l2-ctl

=== component: H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=H264
capturing 6s
capture: 8056832 bytes, ~10742 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=100/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=100/1  ~10742 kbit/s, decode errors 1
$ ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 /home/ff5/gchd-test-logs/suite-component-deep-20261129-230951/component-H_264_format_-952.ts
h264
[PASS] H.264 format
$ v4l2-ctl -d /dev/elgato-gchd -v width=1920,height=1080,pixelformat=MPEG
--- kernel messages
[40239.164516] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102339 comm=v4l2-ctl
[40239.174757] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102348 comm=bash
[40239.194745] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[40239.194754] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40239.194758] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40239.194761] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40240.457190] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40240.472619] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40240.472852] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40240.474541] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40240.475049] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40240.475535] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40240.478506] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40240.479259] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.479546] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.479885] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.480176] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.480493] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.481264] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.481736] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.482114] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.482432] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.482742] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.483061] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.483365] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.483677] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.484010] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.484357] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.484732] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.512078] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.543199] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40240.558257] elgato_gchd 1-2:1.0: START poll=240 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40240.558779] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40240.885155] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40240.919856] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40240.952938] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40240.986960] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40241.021180] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40246.397083] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102382 comm=v4l2-ctl

=== component: close and reopen
capturing 4s
capture: 4775936 bytes, ~15919 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15919 kbit/s, decode errors 1
[PASS] first capture
capturing 4s
capture: 4968448 bytes, ~15772 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15772 kbit/s, decode errors 1
[PASS] second capture right after
capturing 4s
capture: 4837376 bytes, ~15860 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15860 kbit/s, decode errors 1
[PASS] third capture
--- kernel messages
[40247.064500] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102407 comm=bash
[40247.089131] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[40247.089141] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40247.089145] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40247.089150] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40248.228304] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40248.244046] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40248.244258] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40248.245828] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40248.246378] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40248.246941] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40248.249942] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40248.250640] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.251008] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.251317] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.251632] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.251957] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.252261] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.252868] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.253474] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.253773] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.254203] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.254500] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.254904] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.255199] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.255545] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.256024] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.256324] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.286598] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.325972] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40248.329974] elgato_gchd 1-2:1.0: START poll=205 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40248.330489] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40248.657845] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40248.693184] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40248.727239] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40248.760507] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40248.793921] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40252.256837] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102448 comm=bash
[40252.272223] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40252.272232] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40252.272234] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40252.272236] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40253.344121] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40253.360516] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40253.360723] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40253.361895] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40253.362662] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40253.363149] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40253.366407] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40253.367099] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.367369] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.367666] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.367943] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.368205] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.368461] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.368705] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.368999] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.369283] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.369541] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.369811] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.370089] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.370371] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.370691] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.370969] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.371251] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.395135] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.421945] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40253.426046] elgato_gchd 1-2:1.0: START poll=216 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40253.426430] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40253.752362] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40253.787305] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40253.820128] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40253.854619] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40253.887001] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40258.445928] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102490 comm=bash
[40258.465263] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40258.465268] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40258.465270] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40258.465272] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40259.604265] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40259.620236] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40259.620450] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40259.621430] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40259.621989] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40259.622489] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40259.626197] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40259.626966] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.627245] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.627529] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.627849] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.628140] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.628424] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.628720] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.629042] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.629331] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.629637] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.629945] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.630238] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.630517] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.630862] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.631147] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.631425] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.656661] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40259.685770] elgato_gchd 1-2:1.0: START poll=200 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40259.686214] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40260.012987] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40260.048591] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40260.082317] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40260.116501] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40260.149351] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: signal lost and back while capturing
PROMPT: A window 'Elgato Component' shows the source. Pull the green (Y) component cable now and leave it out.
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102558 comm=read_thread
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
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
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
elgato_gchd 1-2:1.0: START poll=232 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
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
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102558 comm=read_thread elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7 elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=232 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36 elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35 elgato_gchd 1-2:1.0: input 1: signal lost; detecting again elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011 elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102594 comm=v4l2-ctl elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: no signal on input=1; retrying detection elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4 elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: capture setup: input configuration completed elgato_gchd 1-2:1.0: capture setup: encoder programming completed elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0 elgato_gchd 1-2:1.0: START poll=252 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1 elgato_gchd 1-2:1.0: gchd-diag START transition completed elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7 elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
[PASS] The picture came back by itself after the cable was put back?
--- kernel messages
[40264.779691] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102558 comm=read_thread
[40264.795795] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40264.795800] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40264.795802] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40264.795804] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40265.933063] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40265.949979] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40265.950206] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40265.951565] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40265.952633] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40265.953120] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40265.956057] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40265.956997] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.957434] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.957805] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.958361] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.958727] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.959427] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.960164] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.960700] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.961227] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.961684] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.962158] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.962499] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.962992] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.963342] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.963778] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.964158] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40265.992630] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40266.023512] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40266.035651] elgato_gchd 1-2:1.0: START poll=232 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40266.036233] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40266.363114] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40266.398216] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40266.431695] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40266.466503] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40266.499010] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40275.466169] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40276.302000] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[40276.304274] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[40276.976028] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40276.976034] gchd_detection_worker: 6 callbacks suppressed
[40276.976035] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40277.253081] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40277.253091] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40277.526551] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40277.526563] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40277.807867] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40277.807876] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40278.088515] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40278.088522] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40278.364188] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40278.364195] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40278.670199] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40278.670211] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40278.976288] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40278.976304] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40279.284315] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40279.284333] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40279.569285] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40279.569293] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40279.871527] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40280.161040] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40280.463317] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40280.769208] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40281.077966] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40281.360593] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40281.648171] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40281.976345] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40282.274936] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40282.274944] gchd_detection_worker: 8 callbacks suppressed
[40282.274945] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40282.601384] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40282.601394] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40282.925966] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40282.925988] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40282.970685] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102594 comm=v4l2-ctl
[40283.212613] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40283.212620] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40283.516635] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40283.516644] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40283.801533] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40283.801539] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40284.092390] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40284.092396] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40284.382143] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40284.382154] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40284.692294] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40284.692305] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40284.996321] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40284.996333] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40285.286197] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40285.604311] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40285.898863] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40286.184779] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40286.487272] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40286.779520] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40287.062097] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40287.367683] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40287.367703] gchd_detection_worker: 7 callbacks suppressed
[40287.367709] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40287.685152] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40287.685166] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40287.978554] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40287.978570] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40288.283503] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40288.283517] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40288.576453] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40288.576459] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40288.881698] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40288.881712] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40289.186677] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40289.186694] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40289.475958] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40289.475965] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40289.775286] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40289.775299] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40290.079012] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40290.079024] elgato_gchd 1-2:1.0: no signal on input=1; retrying detection
[40290.375462] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40290.673888] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40290.969538] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40291.269533] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40291.565761] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40291.878642] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40292.198793] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=b2 2A=b2 raw6665=0xb4a4 raw6867=0xa6b4
[40292.498250] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[40292.498260] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40292.498264] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40292.498268] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40293.546850] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40293.564230] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40293.564440] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40293.565653] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40293.566243] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40293.566989] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40293.567797] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.568103] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.568403] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.568732] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.569046] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.569343] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.569643] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.569948] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40293.570638] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.570932] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.571220] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.571511] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.571838] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.572135] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.572405] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.572704] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.573001] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.573273] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.573555] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.573886] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.574182] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.574469] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.574794] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.575130] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.601044] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.632811] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40293.649619] elgato_gchd 1-2:1.0: START poll=252 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40293.650097] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40293.962428] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40293.976822] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40294.011752] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40294.044807] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40294.079352] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40294.111798] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== component: USB unplugged while capturing
PROMPT: A window 'Elgato Component' shows the source. Unplug the Elgato's USB cable from the computer, wait 5 s, plug it in again.
[PASS] device back after the replug
$ cur_input
1
[PASS] input kept after the replug
capturing 6s
capture: 8699904 bytes, ~15818 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1 ; decode errors 1
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=progressive r_frame_rate=50/1  ~15818 kbit/s, decode errors 1
[PASS] capture after the replug
--- kernel messages
[40316.722269] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102653 comm=read_thread
[40316.734667] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40316.734671] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40316.734673] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40316.734675] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40317.812261] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40317.827997] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40317.828204] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40317.829536] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40317.830149] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40317.830712] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[40317.833961] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40317.834663] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.835160] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.835414] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.835673] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.836138] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.836413] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.836672] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.837160] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.837625] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.838214] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.838512] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.838952] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.839239] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.839503] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.840021] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.840321] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.864124] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.891818] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[40317.913505] elgato_gchd 1-2:1.0: START poll=273 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[40317.914491] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40318.239802] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40318.275200] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40318.309022] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40318.343062] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40318.376405] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40323.407321] usb 1-2: USB disconnect, device number 32
[40329.455797] usb 1-2: new high-speed USB device number 33 using xhci_hcd
[40329.863937] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[40329.863958] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[40329.863964] usb 1-2: Product: GameCapture HD
[40329.863969] usb 1-2: Manufacturer: Elgato
[40329.863975] usb 1-2: SerialNumber: 04107F1267
[40329.870869] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[40329.872951] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[40329.887645] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102764 comm=v4l_id
[40329.889277] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[40329.889842] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[40329.890309] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40329.890321] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40329.890740] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40329.890771] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40329.890781] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40329.890789] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40329.891865] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40329.891891] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40330.329762] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102779 comm=read_thread
[40330.329882] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[40331.549994] elgato_gchd 1-2:1.0: transcoder defaults loaded
[40331.621352] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[40331.637598] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40331.637603] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40331.637606] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40331.637608] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40332.417153] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[40333.576041] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40333.596776] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40333.597133] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40333.598335] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40333.598909] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40333.599457] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[40333.602723] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0000 ack=1
[40333.603489] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.603843] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.604672] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.605182] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.605485] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.605784] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.606082] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.606370] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.606735] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.607075] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.607410] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.607746] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.608088] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.608401] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.608715] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.609043] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.639158] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.671439] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0000 ack=0
[40333.682232] elgato_gchd 1-2:1.0: START poll=235 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0010 ack=1
[40333.682653] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40333.983141] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb74 raw6867=0xa6b7
[40334.009921] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40334.045085] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40334.078464] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40334.112883] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40334.146859] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[40343.709707] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102811 comm=v4l2-ctl
[40343.720846] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102821 comm=bash
[40343.741254] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[40343.741262] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[40343.741266] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[40343.741269] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[40344.913354] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[40344.929901] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[40344.930135] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[40344.931561] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[40344.932543] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[40344.933160] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[40344.935883] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[40344.936641] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.937016] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.937328] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.937630] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.937950] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.938280] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.938583] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.938914] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.939200] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.939510] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.939856] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.940155] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.940440] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.940776] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.941100] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.941406] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.967610] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40344.998654] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[40345.015476] elgato_gchd 1-2:1.0: START poll=255 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[40345.015942] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[40345.342455] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[40345.376258] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[40345.409652] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[40345.443735] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[40345.477045] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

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
[40351.711114] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102870 comm=v4l2-ctl
[40354.749725] usb 1-2: USB disconnect, device number 33
[40358.994479] workqueue: hub_event hogged CPU for >10000us 32 times, consider switching to WQ_UNBOUND
[40359.119886] usb 1-2: new high-speed USB device number 34 using xhci_hcd
[40359.503020] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[40359.503044] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[40359.503051] usb 1-2: Product: GameCapture HD
[40359.503057] usb 1-2: Manufacturer: Elgato
[40359.503061] usb 1-2: SerialNumber: 04107F1267
[40359.508791] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[40359.510646] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[40359.527076] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102885 comm=v4l_id
[40359.528831] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[40359.529010] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[40359.529416] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40359.529429] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40359.529768] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40359.529795] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40359.529805] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40359.529814] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40359.530192] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40359.530219] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[40359.895428] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102889 comm=v4l2-ctl
[40359.900889] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102892 comm=v4l2-ctl
[40359.906147] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102895 comm=v4l2-ctl
[40359.910504] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102898 comm=v4l2-ctl
[40359.913252] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102901 comm=v4l2-ctl
[40363.735284] usbcore: deregistering interface driver elgato_gchd
[40363.839174] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[40363.839197] usbcore: registered new interface driver elgato_gchd
[40365.889605] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102946 comm=v4l2-ctl
[40365.893939] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102953 comm=v4l2-ctl
[40365.897179] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102956 comm=v4l2-ctl

=== component: v4l2-compliance
		fail: v4l2-test-controls.cpp(413): returned control value out of range
		fail: v4l2-test-controls.cpp(498): s_ctrl returned invalid control contents (009909cf)
	test VIDIOC_G/S_CTRL: FAIL
		fail: v4l2-test-controls.cpp(413): returned control value out of range
		fail: v4l2-test-controls.cpp(498): s_ctrl returned invalid control contents (009909cf)
	test VIDIOC_G/S_CTRL: FAIL
$ grep -E ^Total /home/ff5/gchd-test-logs/suite-component-deep-20261129-230951/compliance-component.txt
Total for elgato-gchd device /dev/elgato-gchd: 115, Succeeded: 113, Failed: 2, Warnings: 4
[FAIL] v4l2-compliance: 0 failures (expected /Failed: 0/, got: Total for elgato-gchd device /dev/elgato-gchd: 115, Succeeded: 113, Failed: 2, Warnings: 4)
--- kernel messages
[40366.528235] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528486] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528521] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528530] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528539] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528548] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528554] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528562] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528568] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528575] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528582] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528588] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528595] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528602] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528608] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528615] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528622] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528629] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528637] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528646] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528653] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528662] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528669] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528676] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528683] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528689] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528696] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528703] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528710] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528717] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528812] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528823] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528833] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528843] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528853] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528862] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528871] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528881] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528892] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528901] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528911] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528921] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528933] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528956] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528967] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528979] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.528990] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529001] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529012] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529023] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529035] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529046] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529057] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529070] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529081] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529092] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529103] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529115] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529128] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529141] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529153] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529163] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529174] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529184] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529194] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529204] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529213] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529222] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529232] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529241] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529249] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529259] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529269] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529279] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529290] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529300] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529310] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529321] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529330] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529341] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529352] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529362] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529371] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529381] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529391] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529401] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529410] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529420] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529430] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529439] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529466] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529475] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529482] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529490] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529498] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529507] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529516] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529524] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529532] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529542] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529551] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.529893] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[40366.529990] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[40366.530006] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[40366.530050] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.530060] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[40366.530099] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[40366.530111] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[40366.530859] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[40366.530884] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[40366.530920] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.530929] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[40366.530962] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[40366.531116] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[40366.531152] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.531160] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[40366.531189] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[40366.531198] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[40366.531228] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[40366.531253] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[40366.531284] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[40366.531299] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[40366.531326] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.531336] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[40366.531366] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[40366.531385] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[40366.531415] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[40366.531431] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[40366.531472] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[40366.531544] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[40366.531582] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.531905] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[40366.531954] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[40366.531965] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[40366.531992] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[40366.532003] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[40366.532029] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[40366.532037] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[40366.532088] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.532094] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[40366.532124] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[40366.532131] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[40366.532158] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[40366.532166] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[40366.532196] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[40366.532226] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[40366.532253] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.532265] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[40366.532298] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[40366.532305] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[40366.532334] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[40366.532344] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[40366.532369] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[40366.535901] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.535995] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.536017] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.536108] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.536118] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[40366.536151] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.538401] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.538450] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.538456] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.538511] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.538516] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[40366.538527] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[40366.539747] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.539792] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.539798] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.539834] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.539839] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[40366.539849] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[40366.540858] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.540897] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.540902] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.540936] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.540941] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.540944] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[40366.540953] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[40366.540989] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.540992] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[40366.540995] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance
[40366.540997] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[40366.541008] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=102974 comm=v4l2-compliance

=== gchd-test summary
test: component (deep)
device: USB 0fd9:005d; driver: 0.5.24
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.4.3 (2026-11-29)
built: 88831c0 TODO: T-108 in the summary; fix/component-signal to delete
PASS | component | capture at the source size, DV timings (480i) | stream 720x480 (60000/1001|30000/1001) tt
PASS | component | capture at the source size, DV timings (480i) | DV timings: 480 lines, interlaced
PASS | component | output sizes (480i) | 640x480 offered
PASS | component | output sizes (480i) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (480i) | 480x360 offered
PASS | component | output sizes (480i) | stream 480x360 (30/1|30000/1001) progressive
SKIP | component | Allow 50/60 fps (480i) | Allow 50/60 fps: not for 480i
PASS | component | bitrate: CBR measured (480i) | CBR 11250 kbit/s measured (12033 kbit/s)
PASS | component | capture at the source size, DV timings (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | component | capture at the source size, DV timings (480p) | DV timings: 480 lines, progressive
PASS | component | output sizes (480p) | 640x480 offered
PASS | component | output sizes (480p) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (480p) | 480x360 offered
PASS | component | output sizes (480p) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | Allow 50/60 fps (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | component | Allow 50/60 fps (480p) | stream 720x480 (60/1|60000/1001) progressive
PASS | component | Allow 50/60 fps (480p) | on: 60 frames per second counted (59.8 frames/s)
PASS | component | bitrate: CBR measured (480p) | CBR 15000 kbit/s measured (15887 kbit/s)
PASS | component | capture at the source size, DV timings (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | component | capture at the source size, DV timings (720p60) | DV timings: 720 lines, progressive
PASS | component | output sizes (720p60) | 640x480 offered
PASS | component | output sizes (720p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (720p60) | 480x360 offered
PASS | component | output sizes (720p60) | stream 480x360 (30/1|30000/1001) progressive
PASS | component | Allow 50/60 fps (720p60) | stream 1280x720 [0-9/]+ progressive
FAIL | component | Allow 50/60 fps (720p60) | off: 30 frames per second counted (59.8 frames/s)
PASS | component | Allow 50/60 fps (720p60) | stream 1280x720 (60/1|60000/1001) progressive
PASS | component | Allow 50/60 fps (720p60) | on: 60 frames per second counted (59.8 frames/s)
PASS | component | bitrate: CBR measured (720p60) | CBR 26250 kbit/s measured (27298 kbit/s)
PASS | component | capture at the source size, DV timings (1080i) | stream 1920x1080 (60000/1001|30000/1001) tt
PASS | component | capture at the source size, DV timings (1080i) | DV timings: 1080 lines, interlaced
PASS | component | output sizes (1080i) | 1280x720 offered
PASS | component | output sizes (1080i) | stream 1280x720 (30/1|30000/1001) progressive
PASS | component | output sizes (1080i) | 640x480 offered
PASS | component | output sizes (1080i) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (1080i) | 480x360 offered
PASS | component | output sizes (1080i) | stream 480x360 (30/1|30000/1001) progressive
SKIP | component | Allow 50/60 fps (1080i) | Allow 50/60 fps: not for 1080i
PASS | component | bitrate: CBR measured (1080i) | CBR 30000 kbit/s measured (31219 kbit/s)
PASS | component | capture at the source size, DV timings (1080p60) | stream 1920x1080 (30/1|30000/1001) progressive
PASS | component | capture at the source size, DV timings (1080p60) | DV timings: 1080 lines, progressive
PASS | component | output sizes (1080p60) | 1280x720 offered
PASS | component | output sizes (1080p60) | stream 1280x720 (30/1|30000/1001) progressive
PASS | component | output sizes (1080p60) | 640x480 offered
PASS | component | output sizes (1080p60) | stream 640x480 (30/1|30000/1001) progressive
PASS | component | output sizes (1080p60) | 480x360 offered
PASS | component | output sizes (1080p60) | stream 480x360 (30/1|30000/1001) progressive
SKIP | component | Allow 50/60 fps (1080p60) | Allow 50/60 fps: not for 1080p60
PASS | component | bitrate: CBR measured (1080p60) | CBR 30000 kbit/s measured (31011 kbit/s)
PASS | component | capture at the source size, DV timings (576i) | stream 720x576 (50/1|25/1) tt
PASS | component | capture at the source size, DV timings (576i) | DV timings: 576 lines, interlaced
PASS | component | output sizes (576i) | 640x480 offered
PASS | component | output sizes (576i) | stream 640x480 (25/1) progressive
PASS | component | output sizes (576i) | 480x360 offered
PASS | component | output sizes (576i) | stream 480x360 (25/1) progressive
SKIP | component | Allow 50/60 fps (576i) | Allow 50/60 fps: not for 576i
PASS | component | bitrate: CBR measured (576i) | CBR 11250 kbit/s measured (11911 kbit/s)
PASS | component | capture at the source size, DV timings (576p) | stream 720x576 (50/1) progressive
PASS | component | capture at the source size, DV timings (576p) | DV timings: 576 lines, progressive
PASS | component | output sizes (576p) | 640x480 offered
PASS | component | output sizes (576p) | stream 640x480 (25/1) progressive
PASS | component | output sizes (576p) | 480x360 offered
PASS | component | output sizes (576p) | stream 480x360 (25/1) progressive
PASS | component | Allow 50/60 fps (576p) | stream 720x576 (50/1) progressive
PASS | component | Allow 50/60 fps (576p) | stream 720x576 (50/1) progressive
PASS | component | Allow 50/60 fps (576p) | on: 50 frames per second counted (50.0 frames/s)
PASS | component | bitrate: CBR measured (576p) | CBR 15000 kbit/s measured (15809 kbit/s)
PASS | component | picture settings measured | brightness +100: brighter (Y 98.5 -> 240.7)
PASS | component | picture settings measured | brightness -100: darker (Y 98.5 -> 2.7)
PASS | component | picture settings measured | saturation -100: no colour (saturation 27.1 -> 0.0)
PASS | component | picture settings measured | saturation +100: more colour (saturation 27.1 -> 52.8)
PASS | component | picture settings measured | contrast +100: wider luma spread (spread 105.1 -> 130)
PASS | component | picture settings measured | contrast -100: narrower luma spread (spread 105.1 -> 0)
PASS | component | picture settings measured | hue control active
PASS | component | picture settings measured | hue +90: colours shifted (hue 299.0 -> 329.1)
PASS | component | picture settings measured | hue -90: colours shifted (hue 299.0 -> 268.4)
PASS | component | picture settings measured | no encoder restart for a picture change
PASS | component | bitrate: VBR, limits, per output size, change while capturing | VBR at the lowest: lower than CBR at the highest (VBR 4777, CBR 15789 kbit/s)
PASS | component | bitrate: VBR, limits, per output size, change while capturing | above the highest: refused or limited
PASS | component | bitrate: VBR, limits, per output size, change while capturing | below the lowest: refused or limited
PASS | component | bitrate: VBR, limits, per output size, change while capturing | 480x360 kept its bitrate
PASS | component | bitrate: VBR, limits, per output size, change while capturing | source size kept its bitrate
PASS | component | bitrate: VBR, limits, per output size, change while capturing | bitrate changed while capturing
PASS | component | bitrate: VBR, limits, per output size, change while capturing | encoder restarted for it
PASS | component | source mode change while capturing | change to 576i followed
PASS | component | source mode change while capturing | stream 720x576 (50/1|25/1) tt
PASS | component | audio gain measured | gain -6 dB measured (-18.3 -> -24.3 dB)
PASS | component | audio gain measured | gain -12 dB measured (-18.3 -> -30.3 dB)
PASS | component | audio gain measured | gain 6 dB measured (-18.3 -> -12.3 dB)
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
PASS: 98  FAIL: 2  WARN: 0  SKIP: 4
