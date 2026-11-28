# TASK T-102 — Test suite

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** piece (a) written (framework, launcher, composite); hardware test next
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

## Hardware test (maintainer)

The suite runs from the `tests` branch (not `tools`):

```sh
cd ~ && git -C elgato-gchd fetch origin
mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test composite deep
bash gchd-tests/gchd-test composite fast
```

Install `dev` (0.5.17) first (`./install-driver.sh --core --yes`, or
the suite's `--repo ~/elgato-gchd --branch dev`). The deep test takes
about 20 to 30 minutes; it asks which modes your composite source has. Have a steady
sound ready for the audio case (or answer no). The fast test then runs on
the driver as installed. Paste both summaries (and the logs of failures)
into the comments, and anything that was unclear or awkward to do.

## Maintainer comments

== development (--repo): installing the driver of /home/ff5/elgato-gchd (dev) before the test
commit: ca99b40 TODO: merged branches to delete
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.5.18[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.5.18/build/elgato_gchd.ko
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

   installed (0.5.18); its output is in the log
gchd-test svideo deep 20261128-232216; suite 0.2.9 (2026-11-28); device /dev/elgato-gchd USB 0fd9:005d; driver 0.5.18; kernel 6.8.0-146-generic

##### S-video (deep test)
$ v4l2-ctl -d /dev/elgato-gchd -i 3
Video input set to 3 (S-Video: Camera, no signal)
ASKED: Do you have an NTSC (60 Hz, 480i) source for S-video? -> yes
ASKED: Do you have a PAL (50 Hz, 576i) source for S-video (another device or a setting of the same one)? -> yes
ASKED: Can the NTSC source output 240p (e.g. older consoles in games)? -> yes
ASKED: Does it change between 480i and 240p by itself or while you use it (e.g. a game's menu in one, the game in the other)? -> yes
ASKED: Can the PAL source output 288p? -> yes
ASKED: Does it change between 576i and 288p by itself or while you use it? -> yes
ASKED: Can you play a steady sound (a constant tone, e.g. from a phone with a 3.5 mm to RCA cable) into the red/white audio input for the audio level test? -> yes
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,stretch_sd_input=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
----- 480i
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,stretch_sd_input=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
PROMPT: Connect the NTSC source to the Elgato's S-video input (video, and the red/white audio), switch it on and set it to 480i; a window 'Elgato S-video' shows its picture. Keep a bright, colourful picture on screen (e.g. a game's title screen; not a dark menu). The window closes when you press Enter.

=== svideo: capture at the source's mode (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
capturing 8s
capture: 10203136 bytes, ~11904 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~11904 kbit/s, decode errors 1
[PASS] stream 720x480 60000/1001 tt
$ v4l2-ctl -d /dev/elgato-gchd --get-standard
Video Standard = 0x00001000
	NTSC-M
[PASS] standard NTSC
--- kernel messages
[10211.219926] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39608 comm=v4l2-ctl
[10211.227604] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39618 comm=bash
[10211.256038] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10211.418339] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x1e mode=0xe
[10211.420679] gchd_probe_video_source: 17 callbacks suppressed
[10211.420681] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x7e 0x98:F5=0x62
[10211.420684] gchd_detection_worker: 22 callbacks suppressed
[10211.420685] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10211.477815] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10211.486600] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10211.488705] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=89); waiting up to 5000 ms
[10211.488708] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10211.552451] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10211.572944] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10211.581640] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10211.583738] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10211.583740] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10211.583742] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10211.583744] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10211.935627] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2
[10211.944942] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10211.960121] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10211.960597] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10211.965939] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10211.966479] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10211.966904] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10211.967845] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10211.968559] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.968883] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.969174] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.969498] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.969771] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.970038] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.970342] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.970622] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.970893] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.971167] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.971476] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.971747] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.972025] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.972314] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.972690] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10211.973006] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10212.012300] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10212.046864] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10212.065757] elgato_gchd 1-2:1.0: START poll=241 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10212.066757] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10212.438742] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10212.483986] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10212.529531] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10212.574238] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10212.618781] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10220.512510] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39665 comm=v4l2-ctl

=== svideo: every source mode (480i)
capturing 8s
capture: 9875456 bytes, ~11988 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~11988 kbit/s, decode errors 1
[PASS] stream 720x480 60000/1001 tt
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39692 comm=bash
elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0xf2
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=288 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=105 bytes=6881280 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[PASS] 480i detected
PROMPT: A window 'Elgato S-video' shows the source. Set the source to 240p, then keep a bright, colourful picture on screen (e.g. a game's title screen; not a dark menu). The window closes when you press Enter.
capturing 8s
capture: 8896512 bytes, ~12017 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~12017 kbit/s, decode errors 1
[PASS] stream 720x480 60000/1001 tt
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39804 comm=bash
elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0xf2
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x26 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format status 0xee not locked yet
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format status 0xe6 not locked yet
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format status 0xe6 not locked yet
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format initial status=0x66; configuring 240p
elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
elgato_gchd 1-2:1.0: START poll=326 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=105 bytes=6881280 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[PASS] 240p detected
--- kernel messages
[10221.464030] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39692 comm=bash
[10221.491665] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10221.581881] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10221.635604] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10221.637609] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10221.637612] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10221.696467] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10221.699751] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10221.699759] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10221.764253] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10221.789626] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10221.791898] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0xf2
[10221.791901] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10221.853540] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10221.874021] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10221.883076] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10221.885391] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10221.885395] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10221.950597] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10221.961470] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10221.963722] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10221.963725] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10222.033252] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10222.047496] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10222.049882] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10222.049887] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10222.115136] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10222.131147] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10222.133889] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10222.133895] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10222.133900] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10222.133903] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10222.417170] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10222.433010] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10222.433355] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10222.438422] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10222.438931] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10222.439753] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10222.440838] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10222.441785] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.442138] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.442534] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.442921] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.443717] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.444230] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.444673] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.445102] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.445565] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.446002] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.446414] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.446814] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.447318] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.448284] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.448747] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.449133] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.480695] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.509513] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10222.538640] elgato_gchd 1-2:1.0: START poll=288 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10222.539019] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10222.912346] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10222.957518] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10223.002689] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10223.047194] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10223.092628] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10231.129750] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39759 comm=read_thread
[10231.254505] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10231.307529] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x1e mode=0xe
[10231.309574] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10231.309576] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10231.379259] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10231.401412] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10231.403878] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0xf2
[10231.403880] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10231.465905] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10231.481896] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10231.490793] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10231.492909] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10231.492911] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10231.553474] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10231.571814] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10231.580575] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10231.582705] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10231.582707] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10231.655974] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10231.669016] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10231.672137] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10231.672141] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10231.672145] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10231.672149] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10232.015836] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10232.031536] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10232.031848] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10232.037219] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10232.037806] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10232.038331] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10232.039153] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10232.039990] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.040300] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.040586] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.040867] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.041176] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.041489] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.041760] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.042035] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.042340] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.042637] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.042919] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.043209] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.043525] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.043845] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.044171] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.044464] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.069612] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.101773] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.136781] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10232.137094] elgato_gchd 1-2:1.0: START poll=301 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10232.137590] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10232.510752] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10232.555699] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10232.601021] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10232.645435] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10232.690772] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10254.528249] elgato_gchd 1-2:1.0: input 3: signal lost; detecting again
[10271.372873] elgato_gchd 1-2:1.0: decoder status changed while capturing (FA=6 CA=ee E7=e9); configuring again
[10273.004599] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10273.004815] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10273.010483] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10273.010974] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=0
[10273.011443] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10273.012268] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10273.012958] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.013245] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.013516] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.013796] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.014104] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.014803] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.015105] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.015422] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.015709] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.015992] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.016307] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.016616] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.016885] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.017178] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.017523] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.017809] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.045518] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.081038] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.114677] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10273.128660] elgato_gchd 1-2:1.0: START poll=332 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10273.129121] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10273.129123] elgato_gchd 1-2:1.0: analog mode now 240p, output 0
[10273.499095] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10273.546661] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10273.590002] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10273.634770] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10273.679807] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10296.711588] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39804 comm=bash
[10296.815320] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10296.868543] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10296.870439] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10296.870442] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10296.931312] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10296.935066] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10296.935074] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10296.997735] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10297.014849] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10297.017336] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0xf2
[10297.017339] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10297.077498] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10297.097670] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x26 mode=0x6
[10297.106593] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10297.108633] elgato_gchd 1-2:1.0: analog format status 0xee not locked yet
[10297.108635] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10297.171229] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10297.188935] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10297.196561] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10297.198438] elgato_gchd 1-2:1.0: analog format status 0xe6 not locked yet
[10297.198440] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10297.262867] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10297.274027] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10297.276120] elgato_gchd 1-2:1.0: analog format status 0xe6 not locked yet
[10297.276123] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10297.341478] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10297.353679] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10297.355891] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10297.355894] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10297.417077] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10297.433022] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10297.437473] elgato_gchd 1-2:1.0: analog format initial status=0x66; configuring 240p
[10297.437483] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[10297.437490] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=0
[10297.437495] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=0
[10298.299340] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10298.315116] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10298.315326] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10298.320802] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10298.321662] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=0
[10298.322128] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10298.322820] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10298.323543] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.323828] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.324110] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.324449] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.324723] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.324995] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.325292] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.325573] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.325860] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.326149] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.326426] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.326699] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.326969] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.327269] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.327570] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.327829] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.350287] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.378651] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.410594] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10298.420598] elgato_gchd 1-2:1.0: START poll=326 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10298.421134] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10298.794443] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10298.839712] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10298.884714] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10298.929907] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10298.974323] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== svideo: source mode change while capturing (480i)
PROMPT: Get the source ready to change between 480i and 240p (e.g. a game's start screen). After Enter the test captures for up to 90 s: let the source change both ways in that time (e.g. start the game, go back to the menu).
watching for changes between 480i and 240p (up to 90 s) ...
[PASS] followed 480i -> 240p and back while capturing (to 240p: 1, to 480i: 1)
$ ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 /home/ff5/gchd-test-logs/suite-svideo-deep-20261128-232216/svideo-mode-change-480i.ts
720,480

720,480
[PASS] the stream went on at 720x480
--- kernel messages
[10327.584267] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=39876 comm=bash
[10327.616997] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10327.744005] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10327.746157] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10327.746161] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10327.828705] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10327.854979] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10327.864012] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10327.866232] elgato_gchd 1-2:1.0: analog format status 0xe6 not locked yet
[10327.866236] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10327.959461] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10327.976531] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10327.979536] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10327.979547] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10328.048987] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10328.059381] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10328.061606] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10328.125637] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10328.136865] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10328.138831] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10328.215485] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10328.226115] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10328.228216] elgato_gchd 1-2:1.0: analog format initial status=0x66; configuring 240p
[10328.228219] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[10328.228221] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=0
[10328.228223] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=0
[10329.057538] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10329.072832] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10329.073039] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10329.078496] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10329.079101] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=0
[10329.079499] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10329.080238] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10329.080946] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.081203] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.081452] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.081691] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.081934] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.082188] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.082502] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.082740] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.082980] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.083239] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.083536] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.083793] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.084030] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.084316] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.084602] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.084872] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.106366] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.132704] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.158117] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10329.178327] elgato_gchd 1-2:1.0: START poll=375 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10329.178695] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10329.551774] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10329.598347] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10329.642745] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10329.686753] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10329.732401] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10330.901528] elgato_gchd 1-2:1.0: analog mode change detected: 240p -> 480i
[10332.305938] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10332.306170] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10332.311698] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10332.312510] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10332.312878] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10332.313589] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10332.314210] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.314494] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.314886] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.315164] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.315409] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.315661] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.315909] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.316265] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.316559] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.316838] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.317112] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.317719] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.317982] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.318265] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.318549] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.318841] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.340415] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.366859] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.396021] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.422172] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10332.428092] elgato_gchd 1-2:1.0: START poll=423 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10332.428492] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10332.428500] elgato_gchd 1-2:1.0: analog mode now 480i, output 0
[10332.800863] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10332.846777] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10332.891707] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10332.936992] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10332.981627] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10347.967285] elgato_gchd 1-2:1.0: analog mode change detected: 480i -> 240p
[10349.274160] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10349.274399] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10349.279807] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10349.280332] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=0
[10349.281322] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10349.282187] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10349.282905] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.283156] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.283424] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.283703] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.283954] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.284231] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.284563] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.284847] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.285110] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.285405] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.285662] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.285935] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.286213] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.286487] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.286740] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.286988] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.309649] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.339616] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.365860] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.392315] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10349.396420] elgato_gchd 1-2:1.0: START poll=415 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10349.396821] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10349.396824] elgato_gchd 1-2:1.0: analog mode now 240p, output 0
[10349.771203] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10349.817001] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10349.861917] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10349.906164] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10349.950468] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== svideo: output sizes 640x480 and 480x360 (480i)
PROMPT: A window 'Elgato S-video' shows the source. Set the source to 480i, then keep a bright, colourful picture on screen (e.g. a game's title screen; not a dark menu). The window closes when you press Enter.
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
capture: 6737920 bytes, ~11878 kbit/s; codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=640 height=480 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~11878 kbit/s, decode errors 1
[PASS] stream 640x480 30000/1001 progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
capture: 1896448 bytes, ~3919 kbit/s; codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001 ; decode errors 1
  codec_name=h264 width=480 height=360 display_aspect_ratio=4:3 field_order=progressive r_frame_rate=30000/1001  ~3919 kbit/s, decode errors 1
[PASS] stream 480x360 30000/1001 progressive
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
--- kernel messages
[10356.128698] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40073 comm=read_thread
[10356.155198] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10356.320217] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10356.322581] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10356.322585] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10356.607443] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10356.632263] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10356.641203] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10356.643386] elgato_gchd 1-2:1.0: analog format status 0xe6 not locked yet
[10356.643388] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10356.705287] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10356.713470] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10356.715489] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10356.715492] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10356.782103] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10356.795445] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10356.798284] elgato_gchd 1-2:1.0: analog format initial status=0x66; configuring 240p
[10356.798288] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=0 signal_present=1
[10356.798293] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=0
[10356.798297] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=0
[10357.706960] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10357.724621] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10357.724987] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10357.730468] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10357.731406] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=0
[10357.731832] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10357.732589] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10357.733277] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.733596] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.734202] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.734850] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.735189] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.735489] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.735777] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.736065] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.736390] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.736692] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.736980] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.737328] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.737646] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.737960] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.738279] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.738573] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.761647] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.792780] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.822664] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10357.830266] elgato_gchd 1-2:1.0: START poll=328 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10357.830699] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10358.205456] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10358.250797] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10358.294797] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10358.340967] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10358.385504] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10367.563080] elgato_gchd 1-2:1.0: input 3: signal lost; detecting again
[10385.138694] elgato_gchd 1-2:1.0: decoder status changed while capturing (FA=6 CA=fe E7=e9); configuring again
[10386.754179] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10386.754549] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10386.760891] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10386.761621] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10386.762157] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10386.763131] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10386.764014] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.764417] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.764793] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.765169] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.765509] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.765886] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.766283] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.766633] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.767012] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.767419] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.767758] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.768088] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.769152] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.769496] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.769773] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.770078] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.796871] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.832445] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.865524] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10386.876604] elgato_gchd 1-2:1.0: START poll=325 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10386.877057] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10386.877059] elgato_gchd 1-2:1.0: analog mode now 480i, output 0
[10387.249621] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10387.295313] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10387.340864] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10387.385012] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10387.430245] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10455.862426] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40109 comm=v4l2-ctl
[10455.870841] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40120 comm=bash
[10455.896522] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10456.011801] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10456.067977] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10456.070569] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10456.070572] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10456.130677] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10456.148388] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10456.151130] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0xf2
[10456.151134] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10456.219846] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x1e mode=0xe
[10456.224536] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0x72
[10456.224548] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10456.295707] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10456.325505] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10456.335890] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10456.338255] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10456.338259] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10456.410962] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10456.424646] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10456.427473] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10456.427478] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10456.495361] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10456.511846] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10456.515147] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10456.515155] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10456.592883] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10456.605942] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10456.608551] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10456.608557] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10456.608561] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10456.608565] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10456.935898] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10456.951228] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10456.951428] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10456.956726] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10456.957448] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10456.958073] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10456.958862] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10456.959687] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.959949] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.960254] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.960533] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.960814] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.961072] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.961353] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.961613] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.961883] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.962154] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.962468] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.962933] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.963252] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.963542] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.963816] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.964075] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10456.987742] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10457.014379] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10457.041220] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10457.068184] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10457.073386] elgato_gchd 1-2:1.0: START poll=419 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10457.073789] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10457.324868] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 1
[10457.447942] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10457.493888] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10457.538709] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10457.583720] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10457.628725] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10458.906026] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10458.906394] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10458.912435] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10458.913192] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10458.913737] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10458.914683] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[10458.915588] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.915927] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.916329] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.916708] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.917052] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.917421] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.917776] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.918102] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.918433] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.918748] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.919067] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.919382] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.919701] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.920047] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.920350] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.920646] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.947011] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10458.977891] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10459.005167] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[10459.011521] elgato_gchd 1-2:1.0: START poll=323 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0152 ack=0
[10459.011791] elgato_gchd 1-2:1.0: START poll=324 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0152 ack=1
[10459.012232] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10459.012235] elgato_gchd 1-2:1.0: analog mode now 480i, output 1
[10459.385073] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[10459.385241] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10459.428254] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10459.477253] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10459.522203] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10459.567896] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10465.330174] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40166 comm=v4l2-ctl
[10465.336956] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40176 comm=bash
[10465.367583] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10465.532046] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10465.534014] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10465.534017] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10465.598359] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10465.627205] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x1e mode=0xe
[10465.629972] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0xf2
[10465.629974] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10465.722907] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10465.756463] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10465.768083] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10465.770598] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10465.770603] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10465.852873] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10465.862363] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10465.864603] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10465.864605] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10465.923569] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10465.933085] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10465.935241] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10465.935242] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10465.935245] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10465.935246] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10466.260173] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2
[10466.294879] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10466.326208] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10466.326418] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10466.331552] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10466.332187] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10466.332596] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10466.333360] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10466.334486] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.334810] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.335098] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.335397] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.335688] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.335966] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.336252] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.336526] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.336801] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.337066] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.337355] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.337634] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.338354] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.338791] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.339082] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.339392] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.369431] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.399068] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.426858] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10466.431674] elgato_gchd 1-2:1.0: START poll=314 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10466.432137] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10466.685812] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 2
[10466.821734] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10466.979028] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10467.184551] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10467.288362] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10467.363149] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10468.965858] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10468.966083] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10468.972707] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10468.973177] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10468.973645] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10468.974375] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10468.975100] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.975893] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.976200] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.976474] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.976742] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.977018] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.977309] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.977590] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.977859] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.978136] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.978428] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.978712] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.978993] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.979306] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.979589] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10468.979863] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10469.005254] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10469.033447] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10469.061609] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10469.088104] elgato_gchd 1-2:1.0: START poll=395 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10469.088528] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10469.088530] elgato_gchd 1-2:1.0: analog mode now 480i, output 2
[10469.552580] elgato_gchd 1-2:1.0: bulk-IN: first data on ep=0x84 (65536 bytes)
[10469.552734] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10469.718593] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10469.881345] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10469.993185] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10470.179839] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10475.289026] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40222 comm=v4l2-ctl

=== svideo: stretch SD input (480i)
$ v4l2-ctl -d /dev/elgato-gchd -c stretch_sd_input=0
capturing 6s
capture: 6672384 bytes, ~12165 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~12165 kbit/s, decode errors 1
[PASS] stretch off: 4:3 picture (display aspect about 1.33-1.37) (15:11)
$ v4l2-ctl -d /dev/elgato-gchd -c stretch_sd_input=1
capturing 6s
capture: 6672384 bytes, ~12165 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=20:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=20:11 field_order=tt r_frame_rate=60000/1001  ~12165 kbit/s, decode errors 1
[PASS] stream 720x480 60000/1001 tt
[PASS] stretch on: widened (display aspect about 1.78-1.82) (20:11)
$ v4l2-ctl -d /dev/elgato-gchd -c stretch_sd_input=0
--- kernel messages
[10475.932906] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40241 comm=v4l2-ctl
[10475.941276] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40250 comm=bash
[10475.966545] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10476.098118] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10476.100271] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10476.100273] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10476.172304] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10476.178304] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10476.178320] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10476.250485] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10476.285577] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10476.288364] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0xf2
[10476.288369] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10476.366390] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10476.433908] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10476.443854] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10476.445941] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10476.445944] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10476.520803] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10476.537165] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10476.539461] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10476.539463] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10476.617009] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10476.635624] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10476.638908] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10476.638915] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10476.638919] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10476.638922] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10476.986887] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10477.005591] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10477.005837] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10477.011976] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10477.012928] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10477.013723] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10477.015094] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10477.015913] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.016246] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.016803] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.017279] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.017725] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.018048] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.018391] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.018723] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.019036] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.019377] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.019696] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.019997] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.020735] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.021098] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.021496] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.021845] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.050286] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.081714] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.120809] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10477.127788] elgato_gchd 1-2:1.0: START poll=319 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10477.128366] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10477.503120] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10477.548849] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10477.593342] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10477.638936] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10477.682596] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10483.193565] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40292 comm=v4l2-ctl
[10483.200882] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40302 comm=bash
[10483.225411] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10483.330651] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10483.391051] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10483.394355] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10483.394361] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10483.516496] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10483.541500] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10483.543896] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0xf2
[10483.543898] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10483.635802] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10483.682158] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10483.692194] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10483.694677] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10483.694681] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10483.793537] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10483.809750] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10483.812447] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10483.812453] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10483.888590] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10483.896461] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10483.898493] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10483.898495] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10483.898498] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10483.898500] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10484.278690] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10484.303625] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10484.303880] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10484.309459] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10484.309949] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10484.310512] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10484.311434] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10484.312172] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.312456] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.312758] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.313543] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.313840] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.314696] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.315786] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.316773] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.317588] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.318357] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.319032] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.319862] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.320583] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.320977] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.321524] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.321907] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.351297] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.383327] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10484.409083] elgato_gchd 1-2:1.0: START poll=289 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10484.409537] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10484.785167] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10484.830349] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10484.875001] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10484.920449] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10484.965328] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10490.554933] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40354 comm=v4l2-ctl

=== svideo: bitrate: CBR measured (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
capturing 12s
capture: 15896576 bytes, ~12004 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~12004 kbit/s, decode errors 1
[PASS] CBR 11250 kbit/s measured (12004 kbit/s)
--- kernel messages
[10491.201810] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40373 comm=v4l2-ctl
[10491.208810] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40380 comm=v4l2-ctl
[10491.211409] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40382 comm=v4l2-ctl
[10491.218725] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40392 comm=bash
[10491.307482] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10491.356510] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x1e mode=0xe
[10491.358532] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10491.358535] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10491.430037] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10491.432273] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10491.432275] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10491.489080] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10491.504994] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10491.507175] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0xf2
[10491.507177] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10491.563342] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10491.579543] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10491.581549] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0xe2
[10491.581552] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10491.637822] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10491.653001] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10491.661925] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10491.664035] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10491.664042] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10491.729006] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10491.739330] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10491.743308] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10491.743314] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10491.812316] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10491.824024] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10491.826249] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10491.826254] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10491.890250] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10491.902523] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10491.904738] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10491.904741] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10491.904743] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10491.904745] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10492.093456] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10492.108089] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10492.108463] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10492.131486] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10492.132073] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10492.132847] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10492.134110] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10492.134889] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.135441] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.135804] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.136147] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.136729] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.136980] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.137379] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.137686] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.137972] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.138451] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.138727] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.138975] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.139478] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.139747] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.140006] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.140285] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.164399] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.194400] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.222682] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10492.247013] elgato_gchd 1-2:1.0: START poll=396 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10492.247484] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10492.621848] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10492.667533] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10492.711975] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10492.756811] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10492.800761] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== svideo: picture: brightness and saturation measured (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 8241152 bytes, ~11938 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~11938 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 51.8 11.8 144.8 1.0 96.5
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 51.8, saturation 11.8, hue 144.8, Y 10-90% 1.0-96.5
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=100
capturing 7s
capture: 8175616 bytes, ~12137 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~12137 kbit/s, decode errors 1
picture brightness=100: 173.7 11.7 144.8 119.6 224.4
  picture brightness=100: Y 173.7, saturation 11.7, hue 144.8, Y 10-90% 119.6-224.4
[PASS] brightness +100: brighter (Y 51.8 -> 173.7)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=-100
capturing 7s
capture: 8241152 bytes, ~11938 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 0
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~11938 kbit/s, decode errors 0
picture brightness=-100: 4.0 11.8 144.9 1.0 1.5
  picture brightness=-100: Y 4.0, saturation 11.8, hue 144.9, Y 10-90% 1.0-1.5
[PASS] brightness -100: darker (Y 51.8 -> 4.0)
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,saturation=-100
capturing 7s
capture: 8142848 bytes, ~12088 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~12088 kbit/s, decode errors 1
picture brightness=0,saturation=-100: 51.8 1.3 140.1 1.0 96.5
  picture brightness=0,saturation=-100: Y 51.8, saturation 1.3, hue 140.1, Y 10-90% 1.0-96.5
[PASS] saturation -100: no colour (saturation 11.8 -> 1.3)
$ v4l2-ctl -d /dev/elgato-gchd -c saturation=0
--- kernel messages
[10505.394837] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40442 comm=v4l2-ctl
[10505.401194] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40445 comm=v4l2-ctl
[10505.406118] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40454 comm=bash
[10505.433672] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10505.593320] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10505.595567] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10505.595571] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10505.659808] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10505.676707] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10505.678748] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0xf2
[10505.678751] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10505.739050] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10505.742470] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0x72
[10505.742476] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10505.816511] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10505.844396] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10505.853002] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10505.855149] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10505.855151] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10505.918146] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10505.929887] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10505.932173] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10505.932176] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10506.015287] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10506.035969] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10506.038680] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10506.038684] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10506.038687] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10506.038690] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10506.359392] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2
[10506.397308] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10506.422410] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10506.422764] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10506.428823] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10506.429524] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10506.429925] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10506.430677] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10506.431355] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.431652] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.431922] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.432223] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.432483] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.432764] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.433050] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.433512] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.433808] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.434085] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.434405] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.434674] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.434941] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.435249] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.435557] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.435820] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.464609] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.495323] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.525695] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10506.528221] elgato_gchd 1-2:1.0: START poll=308 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10506.528641] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10506.903276] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10506.949233] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10506.993814] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10507.038880] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10507.083005] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10514.302741] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40530 comm=v4l2-ctl
[10514.307884] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40539 comm=bash
[10514.338421] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10514.477668] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x7e mode=0xe
[10514.480271] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10514.480273] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10514.553392] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x2e mode=0xe
[10514.557777] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10514.557786] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10514.635079] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10514.658090] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10514.660297] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0xf2
[10514.660300] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10514.734117] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10514.771767] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10514.780970] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10514.783167] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10514.783169] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10514.850936] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10514.863104] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10514.866060] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10514.866064] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10514.967130] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10515.001616] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10515.007667] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10515.007672] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10515.007675] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10515.007678] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10515.400270] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2
[10515.413830] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10515.437665] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10515.437911] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10515.443563] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10515.444260] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10515.444788] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10515.445607] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10515.446511] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.446800] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.447117] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.447623] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.448062] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.448473] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.448768] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.449064] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.449445] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.449715] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.449967] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.450260] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.450532] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.450808] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.451092] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.451723] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.475672] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.508552] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.537209] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10515.543076] elgato_gchd 1-2:1.0: START poll=321 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10515.543517] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10515.918327] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10515.977415] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10516.008816] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10516.054348] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10516.098630] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10523.075695] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40613 comm=v4l2-ctl
[10523.080984] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40622 comm=bash
[10523.115786] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10523.294952] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10523.305779] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10523.307885] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=d9); waiting up to 5000 ms
[10523.307889] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10523.384388] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10523.418660] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x36 mode=0x6
[10523.427644] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10523.430246] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10523.496915] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10523.513384] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10523.518672] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10523.603552] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10523.619285] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10523.622635] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10523.704942] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10523.725841] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10523.729250] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10523.729255] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10523.729259] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10523.729263] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10524.071561] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10524.086784] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10524.086996] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10524.092654] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10524.093557] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10524.094028] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10524.094938] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10524.095696] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.095984] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.096292] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.096585] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.096868] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.097193] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.097470] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.097756] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.098023] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.098309] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.098587] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.098869] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.099191] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.099514] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.099811] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.100083] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.132423] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.163064] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.193967] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10524.208920] elgato_gchd 1-2:1.0: START poll=351 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10524.209371] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10524.582673] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10524.628084] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10524.673416] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10524.717713] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10524.763272] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10531.699270] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40696 comm=v4l2-ctl
[10531.704839] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40705 comm=bash
[10531.736920] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10531.879875] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x7e mode=0xe
[10531.882412] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10531.882415] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10531.940826] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10531.944368] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xee 0x98:F5=0x62
[10531.944374] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10532.005737] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10532.023019] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10532.031464] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10532.033610] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10532.033613] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10532.123578] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10532.147706] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10532.157155] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10532.159760] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10532.159764] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10532.226358] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10532.242211] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10532.244896] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10532.244902] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10532.320063] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10532.336361] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10532.339034] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10532.411997] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10532.429865] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10532.432729] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10532.432734] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10532.432739] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10532.432742] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10532.807023] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10532.823599] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10532.823819] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10532.830410] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10532.831334] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10532.831988] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10532.832705] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10532.833574] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.833838] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.834110] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.834556] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.834825] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.835114] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.835616] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.835887] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.836325] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.836614] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.836885] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.837787] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.838138] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.838521] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.838882] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.839313] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.862753] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.893547] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.925645] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10532.929534] elgato_gchd 1-2:1.0: START poll=311 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10532.929945] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10533.304538] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10533.350433] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10533.394820] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10533.440477] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10533.483982] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10540.414151] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40783 comm=v4l2-ctl

=== svideo: picture: hue measured (480i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ sh -c v4l2-ctl -d /dev/elgato-gchd -l | grep -E '^ *hue ' | grep -v inactive
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=slider
[PASS] NTSC: hue control active
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
capture: 8699904 bytes, ~12162 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~12162 kbit/s, decode errors 1
picture brightness=0,contrast=0,saturation=0,hue=0: 51.7 11.8 144.9 1.0 96.4
  picture brightness=0,contrast=0,saturation=0,hue=0: Y 51.7, saturation 11.8, hue 144.9, Y 10-90% 1.0-96.4
$ v4l2-ctl -d /dev/elgato-gchd -c hue=90
capturing 7s
capture: 8306688 bytes, ~11890 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~11890 kbit/s, decode errors 1
picture hue=90: 51.8 12.7 159.9 1.0 96.5
  picture hue=90: Y 51.8, saturation 12.7, hue 159.9, Y 10-90% 1.0-96.5
$ v4l2-ctl -d /dev/elgato-gchd -c hue=-90
capturing 7s
capture: 8568832 bytes, ~12120 kbit/s; codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001 ; decode errors 1
  codec_name=h264 width=720 height=480 display_aspect_ratio=15:11 field_order=tt r_frame_rate=60000/1001  ~12120 kbit/s, decode errors 1
picture hue=-90: 51.8 10.9 127.7 1.0 96.4
  picture hue=-90: Y 51.8, saturation 10.9, hue 127.7, Y 10-90% 1.0-96.4
$ v4l2-ctl -d /dev/elgato-gchd -c hue=0
[PASS] hue +90: colours shifted (hue 144.9 -> 159.9)
[PASS] hue -90: colours shifted (hue 144.9 -> 127.7)
--- kernel messages
[10541.050630] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40802 comm=v4l2-ctl
[10541.055556] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40808 comm=v4l2-ctl
[10541.059209] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40813 comm=v4l2-ctl
[10541.064262] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40822 comm=bash
[10541.090168] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10541.186480] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10541.248025] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10541.256647] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10541.258663] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10541.258666] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10541.316148] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10541.336026] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10541.344812] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10541.346797] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10541.415494] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10541.426203] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10541.428388] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10541.428390] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10541.428392] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10541.428394] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10541.773881] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10541.789293] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10541.789489] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10541.796126] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10541.796958] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10541.797444] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10541.798397] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10541.799139] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.799691] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.800111] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.800496] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.800791] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.801103] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.801580] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.801884] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.802299] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.802598] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.802875] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.803364] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.804219] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.804572] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.804856] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.805161] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.830010] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.861488] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.891322] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10541.894821] elgato_gchd 1-2:1.0: START poll=312 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10541.895258] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10542.270077] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10542.316286] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10542.360634] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10542.406272] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10542.450704] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10550.091288] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40898 comm=v4l2-ctl
[10550.096625] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40907 comm=bash
[10550.211945] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10550.262106] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x7e mode=0xe
[10550.264243] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10550.264246] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10550.351022] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10550.387884] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x26 masked_mode=0x6
[10550.392406] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10550.392420] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10550.493417] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10550.543004] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10550.552052] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10550.554346] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=e9); waiting up to 5000 ms
[10550.554351] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10550.624112] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10550.640721] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10550.644179] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10550.719393] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10550.731359] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10550.734033] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10550.734042] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10550.734046] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10550.734049] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10551.019929] elgato_gchd 1-2:1.0: back-end not settled: status 0xe2
[10551.029760] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10551.051762] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10551.052187] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10551.059144] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10551.059819] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10551.060491] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10551.061652] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10551.062555] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.062865] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.063201] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.063560] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.063881] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.064202] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.064557] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.064852] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.065169] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.065489] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.065780] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.066087] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.066438] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.066745] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.067054] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.067378] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.091367] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.121624] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.153407] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10551.173860] elgato_gchd 1-2:1.0: START poll=368 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10551.174621] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10551.549245] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10551.595227] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10551.639979] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10551.684990] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10551.729964] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10558.929850] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40978 comm=v4l2-ctl
[10558.935578] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=40987 comm=bash
[10558.960653] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10559.051307] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10559.098840] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0e mode=0xe
[10559.100793] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10559.100795] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10559.167632] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10559.215908] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x1e mode=0xe
[10559.220060] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0xfe 0x98:F5=0xf2
[10559.220066] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10559.363099] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10559.401282] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10559.409994] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10559.412357] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10559.412361] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10559.412363] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10559.412365] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10559.717751] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10559.742900] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10559.743260] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10559.749166] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10559.749773] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10559.750313] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10559.751218] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10559.751982] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.752306] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.752612] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.753089] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.753434] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.753737] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.754111] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.754418] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.754736] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.755070] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.755406] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.755711] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.756008] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.756399] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.756707] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.757021] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.783866] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.814989] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10559.848336] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10559.848789] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10560.223967] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10560.268909] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10560.315010] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10560.359310] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10560.403324] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10568.004845] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41058 comm=v4l2-ctl
----- 576i
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,stretch_sd_input=0
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000

=== svideo: TV system change 480i -> 576i while capturing
PROMPT: A window 'Elgato S-video' shows the 480i source. Now change to the 576i source (connect the other device to S-video, or change the setting) and wait until its picture is in the window.
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41116 comm=read_thread
elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x36 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x26 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=89); waiting up to 5000 ms
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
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
elgato_gchd 1-2:1.0: START poll=305 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=105 bytes=6881280 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=24
elgato_gchd 1-2:1.0: input 3: signal lost; detecting again
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=220 bytes=14417920 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=335 bytes=21954560 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=450 bytes=29491200 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=565 bytes=37027840 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=680 bytes=44564480 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
elgato_gchd 1-2:1.0: decoder status changed while capturing (FA=6 CA=ee E7=d9); configuring again
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: decoder reports 60 Hz, standard 59 (0x88:E7=59); waiting up to 5000 ms
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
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
elgato_gchd 1-2:1.0: START poll=373 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: analog mode now 576i, output 0
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=104 bytes=6815744 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=219 bytes=14352384 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=334 bytes=21889024 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=449 bytes=29425664 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=564 bytes=36962304 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=679 bytes=44498944 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[PASS] change to 576i followed
capturing 8s
capture: 10399744 bytes, ~11988 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11988 kbit/s, decode errors 0
[PASS] stream 720x576 50/1 tt
[PASS] The window showed the new source's picture after the change (perhaps reopened)?
--- kernel messages
[10569.100305] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41116 comm=read_thread
[10569.206266] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10569.255883] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x3e mode=0xe
[10569.258418] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0e 0x88:CA=0x6e 0x98:F5=0x62
[10569.258421] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10569.333784] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x36 mode=0x6
[10569.358371] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x26 masked_mode=0x6
[10569.361061] elgato_gchd 1-2:1.0: analog format status 0xfe not locked yet
[10569.361065] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10569.427563] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10569.448482] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10569.456492] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x06 masked_mode=0x6
[10569.458503] elgato_gchd 1-2:1.0: decoder standard not settled (0x88:E7=89); waiting up to 5000 ms
[10569.458506] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10569.528638] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10569.540417] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10569.542841] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10569.629299] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x16 mode=0x6
[10569.643565] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10569.646487] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10569.720809] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x06 mode=0x6
[10569.740775] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x16 masked_mode=0x6
[10569.743470] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 480i
[10569.743474] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x480 fps=60/1 interlaced=1 signal_present=1
[10569.743478] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x480 fps=60/1 interlaced=1
[10569.743481] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x480 fps=60/1 interlaced=1
[10570.068222] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10570.084915] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10570.085173] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10570.091533] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10570.091993] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x480 fps=60/1 interlaced=1
[10570.092635] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10570.093491] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10570.094245] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.094558] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.094867] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.095190] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.095509] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.095811] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.096098] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.096412] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.096716] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.097026] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.097340] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.097636] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.097933] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.098237] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.098541] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.098813] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.126016] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.157555] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.189143] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10570.190603] elgato_gchd 1-2:1.0: START poll=305 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10570.191071] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10570.565418] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10570.611173] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10570.655969] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10570.701281] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10570.745876] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10576.961879] elgato_gchd 1-2:1.0: input 3: signal lost; detecting again
[10601.124693] elgato_gchd 1-2:1.0: decoder status changed while capturing (FA=6 CA=ee E7=d9); configuring again
[10602.200807] elgato_gchd 1-2:1.0: decoder reports 60 Hz, standard 59 (0x88:E7=59); waiting up to 5000 ms
[10606.531364] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10606.531743] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10606.539337] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10606.540059] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
[10606.541332] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10606.542736] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10606.543898] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.544326] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.545076] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.545764] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.546181] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.546618] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.547012] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.547424] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.547860] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.548278] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.548606] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.549302] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.549750] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.550056] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.550370] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.550683] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.575952] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.606187] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.636564] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10606.656905] elgato_gchd 1-2:1.0: START poll=373 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10606.657953] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10606.657956] elgato_gchd 1-2:1.0: analog mode now 576i, output 0
[10607.055625] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10607.100114] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10607.144845] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10607.189746] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10607.236340] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10642.793019] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41176 comm=bash
[10642.879053] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10642.936640] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0f mode=0xf
[10642.939038] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0f 0x88:CA=0x6e 0x98:F5=0x62
[10642.939041] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10643.003341] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0f mode=0xf
[10643.008363] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0f 0x88:CA=0x7e 0x98:F5=0x62
[10643.008373] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10643.072116] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x07 mode=0x7
[10643.082539] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x17 masked_mode=0x7
[10643.085075] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[10643.085078] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[10643.085080] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=1
[10643.085083] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=1
[10643.302425] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10643.317033] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10643.317286] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10643.322516] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10643.323141] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
[10643.323647] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10643.324515] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10643.325458] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.325929] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.326256] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.326544] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.326813] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.327086] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.327369] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.327655] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.327905] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.328242] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.328701] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.329125] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.329456] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.329744] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.330046] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.330353] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.353743] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.379336] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.404785] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.434014] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.461364] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10643.462422] elgato_gchd 1-2:1.0: START poll=504 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10643.462845] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10643.861387] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10643.906822] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10643.951663] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10643.996912] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10644.042585] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== svideo: capture at the source's mode (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
capturing 8s
capture: 10399744 bytes, ~11988 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11988 kbit/s, decode errors 0
[PASS] stream 720x576 50/1 tt
$ v4l2-ctl -d /dev/elgato-gchd --get-standard
Video Standard = 0x000000ff
	PAL-B/B1/G/H/I/D/D1/K
[PASS] standard PAL
--- kernel messages
[10668.580386] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41234 comm=v4l2-ctl
[10668.589844] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41245 comm=bash
[10668.706200] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10668.761808] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x1f mode=0xf
[10668.763789] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0f 0x88:CA=0x6e 0x98:F5=0x62
[10668.763792] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10668.832844] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x07 mode=0x7
[10668.848813] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x17 masked_mode=0x7
[10668.852039] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[10668.852042] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[10668.852047] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=1
[10668.852050] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=1
[10669.113847] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10669.134090] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10669.134320] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10669.139942] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10669.140580] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
[10669.141117] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10669.141835] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10669.142582] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.142862] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.143169] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.143459] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.143758] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.144053] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.144377] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.144762] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.145490] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.145790] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.146105] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.146403] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.146687] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.146983] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.147317] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.147725] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.180779] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.214400] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.243194] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10669.259566] elgato_gchd 1-2:1.0: START poll=354 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10669.259996] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10669.657791] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10669.703703] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10669.748561] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10669.793388] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10669.839207] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10677.993058] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41292 comm=v4l2-ctl

=== svideo: every source mode (576i)
capturing 8s
capture: 10465280 bytes, ~11926 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11926 kbit/s, decode errors 0
[PASS] stream 720x576 50/1 tt
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41319 comm=bash
elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x17 mode=0x7
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x07 masked_mode=0x7
elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=1 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=1
elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=1
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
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
elgato_gchd 1-2:1.0: START poll=441 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[PASS] 576i detected
PROMPT: A window 'Elgato S-video' shows the source. Set the source to 288p, then keep a bright, colourful picture on screen (e.g. a game's title screen; not a dark menu). The window closes when you press Enter.
capturing 8s
capture: 9551872 bytes, ~11977 kbit/s; codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1 ; decode errors 0
  codec_name=h264 width=720 height=576 display_aspect_ratio=15:11 field_order=tt r_frame_rate=50/1  ~11977 kbit/s, decode errors 0
[PASS] stream 720x576 50/1 tt
$ kmsg
elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41431 comm=bash
elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0f mode=0xf
elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0f 0x88:CA=0x6e 0x98:F5=0x62
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x07 mode=0x7
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x07 masked_mode=0x7
elgato_gchd 1-2:1.0: analog format status 0x6e not locked yet
elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x07 mode=0x7
elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x07 masked_mode=0x7
elgato_gchd 1-2:1.0: analog format initial status=0x66; configuring 288p
elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=0 signal_present=1
elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: input configuration completed
elgato_gchd 1-2:1.0: capture setup: encoder programming completed
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=0
elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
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
elgato_gchd 1-2:1.0: START poll=474 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
elgato_gchd 1-2:1.0: gchd-diag START transition completed
elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[PASS] 288p detected
--- kernel messages
[10678.982831] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41319 comm=bash
[10679.102653] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10679.158750] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10679.175260] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x17 mode=0x7
[10679.184296] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x07 masked_mode=0x7
[10679.186446] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[10679.186448] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[10679.186450] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=1
[10679.186452] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=1
[10679.418780] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10679.441448] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10679.441726] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10679.449113] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10679.449804] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
[10679.450586] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10679.451732] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10679.452755] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.453106] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.453563] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.454166] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.454703] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.455017] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.455861] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.456206] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.456541] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.456895] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.457276] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.457745] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.458039] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.458859] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.459203] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.459504] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.485039] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.516333] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.547381] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.575123] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10679.586930] elgato_gchd 1-2:1.0: START poll=441 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10679.587440] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10679.985642] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10680.031289] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10680.075945] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10680.120726] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10680.166738] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10688.692957] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41386 comm=read_thread
[10688.808847] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10688.872206] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0f mode=0xf
[10688.874771] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0f 0x88:CA=0x7e 0x98:F5=0x62
[10688.874776] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10688.953124] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x17 mode=0x7
[10688.967722] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x17 masked_mode=0x7
[10688.971191] elgato_gchd 1-2:1.0: analog format initial status=0x7e; configuring 576i
[10688.971198] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=1 signal_present=1
[10688.971204] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=1
[10688.971208] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=1
[10689.213114] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10689.229579] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10689.229785] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10689.236494] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10689.237244] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
[10689.237882] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10689.238899] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10689.239833] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.240337] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.240739] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.241219] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.241594] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.241972] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.242343] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.242712] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.243110] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.243496] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.243835] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.244246] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.244617] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.244961] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.245355] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.245711] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.270871] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.303342] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.331817] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10689.355009] elgato_gchd 1-2:1.0: START poll=384 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10689.355428] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10689.753696] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10689.799321] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10689.844354] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10689.889145] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10689.934627] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10702.828685] elgato_gchd 1-2:1.0: analog mode change detected: 576i -> 288p
[10703.305411] elgato_gchd 1-2:1.0: analog mode now 288p
[10723.871445] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41431 comm=bash
[10723.989753] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10724.061768] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x0f mode=0xf
[10724.063776] elgato_gchd 1-2:1.0: gchd-diag no analog family: 0x88:FA=0x0f 0x88:CA=0x6e 0x98:F5=0x62
[10724.063780] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10724.122526] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x07 mode=0x7
[10724.133576] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x07 masked_mode=0x7
[10724.135933] elgato_gchd 1-2:1.0: analog format status 0x6e not locked yet
[10724.135939] elgato_gchd 1-2:1.0: no signal on input=3; retrying detection
[10724.206666] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10724.249290] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x07 mode=0x7
[10724.258556] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x07 masked_mode=0x7
[10724.260849] elgato_gchd 1-2:1.0: analog format initial status=0x66; configuring 288p
[10724.260852] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[10724.260854] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=0
[10724.260856] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=0
[10724.912478] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10724.928513] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10724.928717] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10724.934698] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10724.935407] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=0
[10724.935960] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10724.937433] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10724.938150] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.938441] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.938703] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.938980] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.939559] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.939812] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.940237] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.940518] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.940778] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.941038] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.941367] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.941631] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.941924] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.942283] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.942547] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.942825] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.968472] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10724.997610] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10725.024640] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10725.051786] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10725.074001] elgato_gchd 1-2:1.0: START poll=474 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10725.074859] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10725.472797] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10725.517770] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10725.561965] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10725.606955] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10725.652958] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680

=== svideo: source mode change while capturing (576i)
PROMPT: Get the source ready to change between 576i and 288p (e.g. a game's start screen). After Enter the test captures for up to 90 s: let the source change both ways in that time (e.g. start the game, go back to the menu).
watching for changes between 576i and 288p (up to 90 s) ...
[PASS] followed 576i -> 288p and back while capturing (to 288p: 1, to 576i: 1)
$ ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 /home/ff5/gchd-test-logs/suite-svideo-deep-20261128-232216/svideo-mode-change-576i.ts
720,576

720,576
[PASS] the stream went on at 720x576
--- kernel messages
[10745.022808] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41501 comm=bash
[10745.148797] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10745.206745] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10745.225824] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x07 mode=0x7
[10745.235396] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x07 masked_mode=0x7
[10745.238067] elgato_gchd 1-2:1.0: analog format initial status=0x66; configuring 288p
[10745.238071] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[10745.238073] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=0
[10745.238079] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=0
[10745.948859] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10745.967388] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10745.967742] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10745.973992] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10745.974783] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=0
[10745.975780] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10745.976706] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10745.978039] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.978406] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.978753] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.979111] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.979480] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.979825] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.980194] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.980540] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.980873] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.981199] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.981569] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.981912] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.982218] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.982543] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.982839] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10745.983146] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10746.007559] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10746.037395] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10746.067143] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10746.095582] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10746.113568] elgato_gchd 1-2:1.0: START poll=460 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10746.114311] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10746.512326] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10746.557288] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10746.601988] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10746.647063] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10746.692649] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10747.900260] elgato_gchd 1-2:1.0: input 3: signal lost; detecting again
[10747.900281] elgato_gchd 1-2:1.0: decoder status changed while capturing (FA=f CA=ee E7=f9); configuring again
[10748.874847] elgato_gchd 1-2:1.0: decoder reports 60 Hz, standard 59 (0x88:E7=59); waiting up to 5000 ms
[10753.277839] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10753.278059] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10753.283536] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10753.284279] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
[10753.284695] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10753.285544] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10753.286251] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.286532] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.286811] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.287079] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.287354] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.287625] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.287900] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.288171] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.288441] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.288727] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.289012] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.289288] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.289576] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.289892] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.290170] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.290448] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.315738] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.345131] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.375042] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.402752] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10753.423415] elgato_gchd 1-2:1.0: START poll=468 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10753.423912] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10753.423914] elgato_gchd 1-2:1.0: analog mode now 576i, output 0
[10753.822981] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10753.867609] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10753.912478] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10753.957683] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10754.002831] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10762.940434] elgato_gchd 1-2:1.0: analog mode change detected: 576i -> 288p
[10763.443080] elgato_gchd 1-2:1.0: analog mode now 288p

=== svideo: output sizes 640x480 and 480x360 (576i)
PROMPT: A window 'Elgato S-video' shows the source. Set the source to 576i, then keep a bright, colourful picture on screen (e.g. a game's title screen; not a dark menu). The window closes when you press Enter.
$ v4l2-ctl -d /dev/elgato-gchd -v width=640,height=480,pixelformat=MPEG
capturing 8s
  no data; once more (the source may still be starting)
[FAIL] capture: no data
--- no data: device state and the driver's last messages
stretch_sd_input: 0
video_bitrate: 11250000
video_bitrate_mode: 1 (Constant Bitrate)
Video input : 3 (S-Video: no signal)
Format Video Capture:
	Width/Height      : 640/480
	Pixel Format      : 'MPEG' (MPEG-1/2/4)
	Field             : None
	Bytes per Line    : 0
	Size Image        : 65424
	Colorspace        : Rec. 709
	Transfer Function : Default (maps to Rec. 709)
	YCbCr/HSV Encoding: Default (maps to Rec. 709)
	Quantization      : Default (maps to Full Range)
	Flags             : 
[10817.585420] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.613028] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.642235] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.670939] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.708188] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.715788] elgato_gchd 1-2:1.0: START poll=425 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10817.716242] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10817.716249] elgato_gchd 1-2:1.0: analog mode now 576i, output 0
[10818.114346] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10818.160171] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10818.205107] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10818.248945] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10818.294915] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10851.987105] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
[10851.987588] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[10882.161635] elgato_gchd 1-2:1.0: capture stop on last close failed: -110
[10882.161643] elgato_gchd 1-2:1.0: device not responding; resetting it
[10882.915540] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[10882.917153] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[10882.918760] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41713 comm=v4l_id
[10882.920177] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[10882.920364] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[10882.920862] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.920872] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921351] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921380] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921391] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921401] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921705] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921730] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10885.186331] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41715 comm=v4l2-ctl
[10885.198354] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41726 comm=bash
[10885.198842] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10885.823000] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10885.823037] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10893.216593] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41734 comm=bash
[10893.217838] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10893.893565] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10893.893574] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10911.235377] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41737 comm=v4l2-ctl
$ v4l2-ctl -d /dev/elgato-gchd -v width=480,height=360,pixelformat=MPEG
capturing 8s
  no data; once more (the source may still be starting)
[FAIL] capture: no data
--- no data: device state and the driver's last messages
stretch_sd_input: 0
video_bitrate: 8000000
video_bitrate_mode: 0 (Variable Bitrate)
Video input : 3 (S-Video: no signal)
Format Video Capture:
	Width/Height      : 480/360
	Pixel Format      : 'MPEG' (MPEG-1/2/4)
	Field             : None
	Bytes per Line    : 0
	Size Image        : 65424
	Colorspace        : Rec. 709
	Transfer Function : Default (maps to Rec. 709)
	YCbCr/HSV Encoding: Default (maps to Rec. 709)
	Quantization      : Default (maps to Full Range)
	Flags             : 
[10818.205107] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10818.248945] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10818.294915] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10851.987105] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
[10851.987588] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[10882.161635] elgato_gchd 1-2:1.0: capture stop on last close failed: -110
[10882.161643] elgato_gchd 1-2:1.0: device not responding; resetting it
[10882.915540] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[10882.917153] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[10882.918760] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41713 comm=v4l_id
[10882.920177] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[10882.920364] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[10882.920862] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.920872] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921351] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921380] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921391] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921401] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921705] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921730] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10885.186331] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41715 comm=v4l2-ctl
[10885.198354] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41726 comm=bash
[10885.198842] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10885.823000] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10885.823037] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10893.216593] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41734 comm=bash
[10893.217838] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10893.893565] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10893.893574] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10911.235377] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41737 comm=v4l2-ctl
[10911.243042] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41743 comm=v4l2-ctl
[10911.248758] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41753 comm=bash
[10911.249243] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10911.821431] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10911.821441] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10919.269408] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41768 comm=bash
[10919.271517] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10919.944564] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10919.944573] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10937.278538] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41772 comm=v4l2-ctl
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
--- kernel messages
[10771.166127] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41679 comm=read_thread
[10771.195656] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[10771.301160] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[10771.363374] elgato_gchd 1-2:1.0: gchd-diag detect s-video: pre-config raw_status=0x07 mode=0x7
[10771.372512] elgato_gchd 1-2:1.0: gchd-diag detect s-video: raw_status=0x07 masked_mode=0x7
[10771.374739] elgato_gchd 1-2:1.0: analog format initial status=0x66; configuring 288p
[10771.374741] elgato_gchd 1-2:1.0: gchd-diag detected input=3 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[10771.374744] elgato_gchd 1-2:1.0: signal detected: input=3 mode=720x576 fps=50/1 interlaced=0
[10771.374745] elgato_gchd 1-2:1.0: capture setup: input=3 mode=720x576 fps=50/1 interlaced=0
[10772.054250] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[10772.071216] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10772.071437] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10772.077523] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10772.078546] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=0
[10772.079655] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10772.081128] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10772.082091] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.082475] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.082847] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.083744] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.084142] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.084531] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.084844] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.085294] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.085594] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.085884] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.086265] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.086576] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.086872] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.087299] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.087600] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.087892] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.116179] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.150889] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.188138] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10772.196692] elgato_gchd 1-2:1.0: START poll=328 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10772.197126] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10772.595819] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10772.640583] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10772.686316] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10772.730883] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10772.776609] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10785.727430] elgato_gchd 1-2:1.0: input 3: signal lost; detecting again
[10815.869819] elgato_gchd 1-2:1.0: decoder status changed while capturing (FA=7 CA=fe E7=f9); configuring again
[10817.570139] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[10817.570447] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[10817.577399] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[10817.578111] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=3 mode=720x576 fps=50/1 interlaced=1
[10817.578542] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x030e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x030e
[10817.579329] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10817.580100] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.580385] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.580674] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.580968] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.581509] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.581870] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.582327] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.582695] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.583146] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.583447] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.583771] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.584087] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.584458] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.584768] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.585068] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.585420] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.613028] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.642235] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.670939] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.708188] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x03d2 ack=0
[10817.715788] elgato_gchd 1-2:1.0: START poll=425 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x03d2 ack=1
[10817.716242] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[10817.716249] elgato_gchd 1-2:1.0: analog mode now 576i, output 0
[10818.114346] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[10818.160171] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[10818.205107] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[10818.248945] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[10818.294915] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[10882.161635] elgato_gchd 1-2:1.0: capture stop on last close failed: -110
[10882.161643] elgato_gchd 1-2:1.0: device not responding; resetting it
[10882.527838] usb 1-2: reset high-speed USB device number 20 using xhci_hcd
[10882.915540] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[10882.917153] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[10882.918760] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41713 comm=v4l_id
[10882.920177] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[10882.920364] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[10882.920862] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.920872] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921351] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921380] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921391] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921401] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921705] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921730] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10885.186331] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41715 comm=v4l2-ctl
[10885.198354] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41726 comm=bash
[10885.198842] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10885.823000] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10885.823037] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10893.216593] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41734 comm=bash
[10893.217838] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10893.893565] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10893.893574] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10911.235377] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41737 comm=v4l2-ctl
[10911.243042] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41743 comm=v4l2-ctl
[10911.248758] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41753 comm=bash
[10911.249243] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10911.821431] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10911.821441] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10919.269408] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41768 comm=bash
[10919.271517] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10919.944564] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10919.944573] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10937.278538] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41772 comm=v4l2-ctl
[10937.290756] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41778 comm=v4l2-ctl
[WARN] kernel log: elgato_gchd 1-2:1.0: capture stop on last close failed: -110

=== svideo: stretch SD input (576i)
$ v4l2-ctl -d /dev/elgato-gchd -c stretch_sd_input=0
capturing 6s
  no data; once more (the source may still be starting)
[FAIL] capture: no data
--- no data: device state and the driver's last messages
stretch_sd_input: 0
video_bitrate: 11250000
video_bitrate_mode: 1 (Constant Bitrate)
Video input : 3 (S-Video: no signal)
Format Video Capture:
	Width/Height      : 720/576
	Pixel Format      : 'MPEG' (MPEG-1/2/4)
	Field             : Interlaced Top-Bottom
	Bytes per Line    : 0
	Size Image        : 65424
	Colorspace        : Rec. 709
	Transfer Function : Default (maps to Rec. 709)
	YCbCr/HSV Encoding: Default (maps to Rec. 709)
	Quantization      : Default (maps to Full Range)
	Flags             : 
[10882.920364] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1376 comm=wireplumber
[10882.920862] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.920872] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921351] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921380] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921391] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921401] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921705] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10882.921730] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=1374 comm=pipewire
[10885.186331] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41715 comm=v4l2-ctl
[10885.198354] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41726 comm=bash
[10885.198842] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10885.823000] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10885.823037] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10893.216593] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41734 comm=bash
[10893.217838] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10893.893565] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10893.893574] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10911.235377] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41737 comm=v4l2-ctl
[10911.243042] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41743 comm=v4l2-ctl
[10911.248758] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41753 comm=bash
[10911.249243] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10911.821431] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10911.821441] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10919.269408] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41768 comm=bash
[10919.271517] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10919.944564] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10919.944573] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10937.278538] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41772 comm=v4l2-ctl
[10937.290756] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41778 comm=v4l2-ctl
[10937.925502] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41797 comm=v4l2-ctl
[10937.934220] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41806 comm=bash
[10937.934955] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10938.728449] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10938.728461] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10943.949579] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41811 comm=bash
[10943.951210] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10944.816405] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10944.816415] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10959.956790] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41813 comm=v4l2-ctl
[PASS] stretch off: 4:3 picture (display aspect about 1.33-1.37)
$ v4l2-ctl -d /dev/elgato-gchd -c stretch_sd_input=1
capturing 6s
  no data; once more (the source may still be starting)
[FAIL] capture: no data
--- no data: device state and the driver's last messages
stretch_sd_input: 1
video_bitrate: 11250000
video_bitrate_mode: 1 (Constant Bitrate)
Video input : 3 (S-Video: no signal)
Format Video Capture:
	Width/Height      : 720/576
	Pixel Format      : 'MPEG' (MPEG-1/2/4)
	Field             : Interlaced Top-Bottom
	Bytes per Line    : 0
	Size Image        : 65424
	Colorspace        : Rec. 709
	Transfer Function : Default (maps to Rec. 709)
	YCbCr/HSV Encoding: Default (maps to Rec. 709)
	Quantization      : Default (maps to Full Range)
	Flags             : 
[10885.198354] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41726 comm=bash
[10885.198842] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10885.823000] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10885.823037] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10893.216593] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41734 comm=bash
[10893.217838] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10893.893565] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10893.893574] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10911.235377] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41737 comm=v4l2-ctl
[10911.243042] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41743 comm=v4l2-ctl
[10911.248758] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41753 comm=bash
[10911.249243] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10911.821431] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10911.821441] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10919.269408] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41768 comm=bash
[10919.271517] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10919.944564] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10919.944573] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10937.278538] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41772 comm=v4l2-ctl
[10937.290756] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41778 comm=v4l2-ctl
[10937.925502] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41797 comm=v4l2-ctl
[10937.934220] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41806 comm=bash
[10937.934955] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10938.728449] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10938.728461] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10943.949579] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41811 comm=bash
[10943.951210] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10944.816405] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10944.816415] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10959.956790] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41813 comm=v4l2-ctl
[10960.002999] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41827 comm=v4l2-ctl
[10960.010195] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41837 comm=bash
[10960.010641] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10960.720252] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10960.720262] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10966.040311] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41844 comm=bash
[10966.040914] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10966.725322] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10966.725332] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10982.052945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41846 comm=v4l2-ctl
[FAIL] stretch on: widened (display aspect about 1.78-1.82)
$ v4l2-ctl -d /dev/elgato-gchd -c stretch_sd_input=0
--- kernel messages
[10937.925502] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41797 comm=v4l2-ctl
[10937.934220] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41806 comm=bash
[10937.934955] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10938.728449] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10938.728461] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10943.949579] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41811 comm=bash
[10943.951210] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10944.816405] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10944.816415] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10959.956790] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41813 comm=v4l2-ctl
[10960.002999] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41827 comm=v4l2-ctl
[10960.010195] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41837 comm=bash
[10960.010641] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10960.720252] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10960.720262] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10966.040311] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41844 comm=bash
[10966.040914] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10966.725322] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10966.725332] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10982.052945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41846 comm=v4l2-ctl
[10982.098560] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41860 comm=v4l2-ctl
[WARN] kernel log: elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a

=== svideo: bitrate: CBR measured (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=1,video_bitrate=11250000
capturing 12s
  no data; once more (the source may still be starting)
[FAIL] capture: no data
--- no data: device state and the driver's last messages
stretch_sd_input: 0
video_bitrate: 11250000
video_bitrate_mode: 1 (Constant Bitrate)
Video input : 3 (S-Video: no signal)
Format Video Capture:
	Width/Height      : 720/576
	Pixel Format      : 'MPEG' (MPEG-1/2/4)
	Field             : Interlaced Top-Bottom
	Bytes per Line    : 0
	Size Image        : 65424
	Colorspace        : Rec. 709
	Transfer Function : Default (maps to Rec. 709)
	YCbCr/HSV Encoding: Default (maps to Rec. 709)
	Quantization      : Default (maps to Full Range)
	Flags             : 
[10911.821441] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10919.269408] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41768 comm=bash
[10919.271517] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10919.944564] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10919.944573] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10937.278538] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41772 comm=v4l2-ctl
[10937.290756] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41778 comm=v4l2-ctl
[10937.925502] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41797 comm=v4l2-ctl
[10937.934220] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41806 comm=bash
[10937.934955] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10938.728449] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10938.728461] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10943.949579] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41811 comm=bash
[10943.951210] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10944.816405] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10944.816415] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10959.956790] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41813 comm=v4l2-ctl
[10960.002999] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41827 comm=v4l2-ctl
[10960.010195] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41837 comm=bash
[10960.010641] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10960.720252] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10960.720262] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10966.040311] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41844 comm=bash
[10966.040914] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10966.725322] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10966.725332] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10982.052945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41846 comm=v4l2-ctl
[10982.098560] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41860 comm=v4l2-ctl
[10982.742978] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41879 comm=v4l2-ctl
[10982.749647] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41886 comm=v4l2-ctl
[10982.752676] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41888 comm=v4l2-ctl
[10982.758861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41898 comm=bash
[10982.759407] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10983.323500] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10983.323512] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10994.835363] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41903 comm=bash
[10994.836041] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10995.567620] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10995.567651] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11016.879196] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41905 comm=v4l2-ctl
[FAIL] CBR 11250 kbit/s measured (0 kbit/s)
--- kernel messages
[10982.742978] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41879 comm=v4l2-ctl
[10982.749647] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41886 comm=v4l2-ctl
[10982.752676] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41888 comm=v4l2-ctl
[10982.758861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41898 comm=bash
[10982.759407] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10983.323500] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10983.323512] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10994.835363] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41903 comm=bash
[10994.836041] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10995.567620] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10995.567651] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11016.879196] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41905 comm=v4l2-ctl
[WARN] kernel log: elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a

=== svideo: picture: brightness and saturation measured (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c brightness=0,contrast=0,saturation=0,hue=0
capturing 7s
  no data; once more (the source may still be starting)
[FAIL] capture: no data
--- no data: device state and the driver's last messages
stretch_sd_input: 0
video_bitrate: 11250000
video_bitrate_mode: 1 (Constant Bitrate)
Video input : 3 (S-Video: no signal)
Format Video Capture:
	Width/Height      : 720/576
	Pixel Format      : 'MPEG' (MPEG-1/2/4)
	Field             : Interlaced Top-Bottom
	Bytes per Line    : 0
	Size Image        : 65424
	Colorspace        : Rec. 709
	Transfer Function : Default (maps to Rec. 709)
	YCbCr/HSV Encoding: Default (maps to Rec. 709)
	Quantization      : Default (maps to Full Range)
	Flags             : 
[10938.728461] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10943.949579] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41811 comm=bash
[10943.951210] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10944.816405] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10944.816415] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10959.956790] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41813 comm=v4l2-ctl
[10960.002999] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41827 comm=v4l2-ctl
[10960.010195] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41837 comm=bash
[10960.010641] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10960.720252] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10960.720262] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10966.040311] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41844 comm=bash
[10966.040914] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10966.725322] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10966.725332] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10982.052945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41846 comm=v4l2-ctl
[10982.098560] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41860 comm=v4l2-ctl
[10982.742978] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41879 comm=v4l2-ctl
[10982.749647] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41886 comm=v4l2-ctl
[10982.752676] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41888 comm=v4l2-ctl
[10982.758861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41898 comm=bash
[10982.759407] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10983.323500] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10983.323512] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10994.835363] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41903 comm=bash
[10994.836041] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10995.567620] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10995.567651] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11016.879196] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41905 comm=v4l2-ctl
[11017.542917] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41927 comm=v4l2-ctl
[11017.546045] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41930 comm=v4l2-ctl
[11017.551981] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41939 comm=bash
[11017.552540] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11018.375919] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11018.375930] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11024.566049] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41945 comm=bash
[11024.567369] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11025.246281] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11025.246290] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11041.611887] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41947 comm=v4l2-ctl
picture brightness=0,contrast=0,saturation=0,hue=0: 
  picture brightness=0,contrast=0,saturation=0,hue=0: Y , saturation , hue , Y 10-90% -
[FAIL] no picture to measure
--- kernel messages
[11017.542917] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41927 comm=v4l2-ctl
[11017.546045] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41930 comm=v4l2-ctl
[11017.551981] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41939 comm=bash
[11017.552540] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11018.375919] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11018.375930] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11024.566049] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41945 comm=bash
[11024.567369] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11025.246281] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11025.246290] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11041.611887] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41947 comm=v4l2-ctl
[WARN] kernel log: elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a

=== svideo: picture: hue measured (576i)
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
capturing 4s
  no data; once more (the source may still be starting)
[FAIL] capture: no data
--- no data: device state and the driver's last messages
stretch_sd_input: 0
video_bitrate: 11250000
video_bitrate_mode: 1 (Constant Bitrate)
Video input : 3 (S-Video: no signal)
Format Video Capture:
	Width/Height      : 720/576
	Pixel Format      : 'MPEG' (MPEG-1/2/4)
	Field             : Interlaced Top-Bottom
	Bytes per Line    : 0
	Size Image        : 65424
	Colorspace        : Rec. 709
	Transfer Function : Default (maps to Rec. 709)
	YCbCr/HSV Encoding: Default (maps to Rec. 709)
	Quantization      : Default (maps to Full Range)
	Flags             : 
[10960.720262] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10966.040311] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41844 comm=bash
[10966.040914] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10966.725322] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10966.725332] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10982.052945] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41846 comm=v4l2-ctl
[10982.098560] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41860 comm=v4l2-ctl
[10982.742978] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41879 comm=v4l2-ctl
[10982.749647] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41886 comm=v4l2-ctl
[10982.752676] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41888 comm=v4l2-ctl
[10982.758861] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41898 comm=bash
[10982.759407] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10983.323500] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10983.323512] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[10994.835363] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41903 comm=bash
[10994.836041] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[10995.567620] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[10995.567651] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11016.879196] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41905 comm=v4l2-ctl
[11017.542917] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41927 comm=v4l2-ctl
[11017.546045] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41930 comm=v4l2-ctl
[11017.551981] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41939 comm=bash
[11017.552540] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11018.375919] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11018.375930] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11024.566049] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41945 comm=bash
[11024.567369] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11025.246281] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11025.246290] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11041.611887] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41947 comm=v4l2-ctl
[11042.328528] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41991 comm=v4l2-ctl
[11042.337083] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=42000 comm=bash
[11042.337515] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11042.999989] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11042.999999] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11046.343554] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=42006 comm=bash
[11046.344283] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11047.000160] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11047.000169] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11060.364531] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=42008 comm=v4l2-ctl
$ sh -c v4l2-ctl -d /dev/elgato-gchd -l | grep -E '^ *hue '
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=inactive, slider
[PASS] PAL: hue control inactive
--- kernel messages
[11042.328528] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=41991 comm=v4l2-ctl
[11042.337083] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=42000 comm=bash
[11042.337515] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11042.999989] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11042.999999] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11046.343554] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=42006 comm=bash
[11046.344283] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[11047.000160] elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a
[11047.000169] elgato_gchd 1-2:1.0: the device could not be started (-110); unplug it and plug it in again
[11060.364531] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=42008 comm=v4l2-ctl
[11060.375317] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=42017 comm=v4l2-ctl
[WARN] kernel log: elgato_gchd 1-2:1.0: state-change timeout: current=0x1f expected=0x10 state=0x001f completion=0x011a

=== svideo: bitrate: VBR, limits, per output size, change while capturing
$ v4l2-ctl -d /dev/elgato-gchd -v width=720,height=480,pixelformat=MPEG
$ v4l2-ctl -d /dev/elgato-gchd -c video_bitrate_mode=0,video_bitrate=6000000
capturing 12s
