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

## Hardware test (maintainer)

Component (the PS3 with its component cable; the suite asks which modes it
can output and runs each) and HDMI (the laptop; RGB) deep tests:

```sh
cd ~ && git -C elgato-gchd fetch origin
mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch dev component deep
bash gchd-tests/gchd-test hdmi deep
```

Each takes a while (every mode the source has, with a window to set it).
Paste the summaries (and anything awkward); the logs and `kernel.log`
are in `~/gchd-test-logs/`.

## Maintainer comments

Composite:
=== gchd-test summary
test: composite (deep)
device: USB 0fd9:005d; driver: 0.5.19
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.4 (2026-11-29)
built: 9851436 TODO: feat/stop-diag to delete
PASS | composite | capture at the source's mode (480i) | stream 720x480 60000/1001 tt
PASS | composite | capture at the source's mode (480i) | standard NTSC
PASS | composite | every source mode (480i) | stream 720x480 60000/1001 tt
PASS | composite | every source mode (480i) | 480i detected
PASS | composite | every source mode (480i) | stream 720x480 60000/1001 tt
PASS | composite | every source mode (480i) | 240p detected
PASS | composite | source mode change while capturing (480i) | followed 480i -> 240p and back while capturing (to 240p: 1, to 480i: 1)
PASS | composite | source mode change while capturing (480i) | the stream went on at 720x480
PASS | composite | output sizes 640x480 and 480x360 (480i) | stream 640x480 30000/1001 progressive
PASS | composite | output sizes 640x480 and 480x360 (480i) | stream 480x360 30000/1001 progressive
PASS | composite | stretch SD input (480i) | stretch off: 4:3 picture (display aspect about 1.33-1.37) (15:11)
PASS | composite | stretch SD input (480i) | stream 720x480 60000/1001 tt
PASS | composite | stretch SD input (480i) | stretch on: widened (display aspect about 1.78-1.82) (20:11)
PASS | composite | bitrate: CBR measured (480i) | CBR 11250 kbit/s measured (12111 kbit/s)
PASS | composite | picture: brightness and saturation measured (480i) | brightness +100: brighter (Y 52.3 -> 174.6)
PASS | composite | picture: brightness and saturation measured (480i) | brightness -100: darker (Y 52.3 -> 3.9)
PASS | composite | picture: brightness and saturation measured (480i) | saturation -100: no colour (saturation 11.5 -> 1.3)
PASS | composite | picture: hue measured (480i) | NTSC: hue control active
PASS | composite | picture: hue measured (480i) | hue +90: colours shifted (hue 144.4 -> 159.7)
PASS | composite | picture: hue measured (480i) | hue -90: colours shifted (hue 144.4 -> 126.9)
PASS | composite | TV system change 480i -> 576i while capturing | change to 576i followed
PASS | composite | TV system change 480i -> 576i while capturing | stream 720x576 50/1 tt
PASS | composite | TV system change 480i -> 576i while capturing | The window showed the new source's picture after the change (perhaps reopened)?
PASS | composite | capture at the source's mode (576i) | stream 720x576 50/1 tt
PASS | composite | capture at the source's mode (576i) | standard PAL
PASS | composite | every source mode (576i) | stream 720x576 50/1 tt
PASS | composite | every source mode (576i) | 576i detected
PASS | composite | every source mode (576i) | stream 720x576 50/1 tt
PASS | composite | every source mode (576i) | 288p detected
PASS | composite | source mode change while capturing (576i) | followed 576i -> 288p and back while capturing (to 288p: 1, to 576i: 1)
PASS | composite | source mode change while capturing (576i) | the stream went on at 720x576
PASS | composite | output sizes 640x480 and 480x360 (576i) | stream 640x480 25/1 progressive
PASS | composite | output sizes 640x480 and 480x360 (576i) | stream 480x360 25/1 progressive
PASS | composite | stretch SD input (576i) | stretch off: 4:3 picture (display aspect about 1.33-1.37) (15:11)
PASS | composite | stretch SD input (576i) | stream 720x576 50/1 tt
PASS | composite | stretch SD input (576i) | stretch on: widened (display aspect about 1.78-1.82) (20:11)
PASS | composite | bitrate: CBR measured (576i) | CBR 11250 kbit/s measured (12007 kbit/s)
PASS | composite | picture: brightness and saturation measured (576i) | brightness +100: brighter (Y 90.7 -> 208.6)
PASS | composite | picture: brightness and saturation measured (576i) | brightness -100: darker (Y 90.7 -> 16.7)
PASS | composite | picture: brightness and saturation measured (576i) | saturation -100: no colour (saturation 6.7 -> 0.8)
PASS | composite | picture: hue measured (576i) | PAL: hue control inactive
PASS | composite | bitrate: VBR, limits, per output size, change while capturing | VBR at the lowest: lower than CBR at the highest (VBR 3654, CBR 12007 kbit/s)
PASS | composite | bitrate: VBR, limits, per output size, change while capturing | above the highest: refused or limited
PASS | composite | bitrate: VBR, limits, per output size, change while capturing | below the lowest: refused or limited
PASS | composite | bitrate: VBR, limits, per output size, change while capturing | 480x360 kept its bitrate
PASS | composite | bitrate: VBR, limits, per output size, change while capturing | 720x480 kept its bitrate
PASS | composite | bitrate: VBR, limits, per output size, change while capturing | bitrate changed while capturing
PASS | composite | bitrate: VBR, limits, per output size, change while capturing | encoder restarted for it
PASS | composite | picture: contrast, saturation, change while capturing | contrast +100: wider luma spread (spread 132.7 -> 207.5)
PASS | composite | picture: contrast, saturation, change while capturing | contrast -100: narrower luma spread (spread 132.7 -> 44.1)
PASS | composite | picture: contrast, saturation, change while capturing | saturation +100: more colour (saturation 6.8 -> 12.1)
PASS | composite | picture: contrast, saturation, change while capturing | no encoder restart for a picture change
PASS | composite | picture: contrast, saturation, change while capturing | saturation -100 applied while capturing (saturation at the end 0.7)
PASS | composite | audio gain measured | gain -6 dB measured (-18.5 -> -24.4 dB)
PASS | composite | audio gain measured | gain -12 dB measured (-18.5 -> -30.4 dB)
PASS | composite | audio gain measured | gain 6 dB measured (-18.5 -> -12.3 dB)
PASS | composite | audio gain measured | gain +12 dB measured (10-14; less if the sound clips) (-18.5 -> -6.3 dB)
PASS | composite | H.264 format | H.264 format
PASS | composite | close and reopen | first capture
PASS | composite | close and reopen | second capture right after
PASS | composite | close and reopen | third capture
PASS | composite | signal lost and back while capturing | signal lost logged
PASS | composite | signal lost and back while capturing | source found again
PASS | composite | signal lost and back while capturing | The picture came back by itself after the cable was put back?
PASS | composite | USB unplugged while capturing | device back after the replug
PASS | composite | USB unplugged while capturing | device ready logged
PASS | composite | USB unplugged while capturing | input kept after the replug
PASS | composite | USB unplugged while capturing | capture after the replug
PASS | composite | settings kept after a replug and a driver reload | kept after a replug
PASS | composite | settings kept after a replug and a driver reload | kept after the driver was loaded again
PASS | composite | v4l2-compliance | v4l2-compliance: 0 failures
PASS: 71  FAIL: 0  WARN: 0  SKIP: 0

S-Video:
=== gchd-test summary
test: svideo (deep)
device: USB 0fd9:005d; driver: 0.5.19
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.4 (2026-11-29)
built: 9851436 TODO: feat/stop-diag to delete
PASS | svideo | capture at the source's mode (480i) | stream 720x480 60000/1001 tt
PASS | svideo | capture at the source's mode (480i) | standard NTSC
PASS | svideo | every source mode (480i) | stream 720x480 60000/1001 tt
PASS | svideo | every source mode (480i) | 480i detected
PASS | svideo | every source mode (480i) | stream 720x480 60000/1001 tt
PASS | svideo | every source mode (480i) | 240p detected
PASS | svideo | source mode change while capturing (480i) | followed 480i -> 240p and back while capturing (to 240p: 1, to 480i: 1)
PASS | svideo | source mode change while capturing (480i) | the stream went on at 720x480
PASS | svideo | output sizes 640x480 and 480x360 (480i) | stream 640x480 30000/1001 progressive
PASS | svideo | output sizes 640x480 and 480x360 (480i) | stream 480x360 30000/1001 progressive
PASS | svideo | stretch SD input (480i) | stretch off: 4:3 picture (display aspect about 1.33-1.37) (15:11)
PASS | svideo | stretch SD input (480i) | stream 720x480 60000/1001 tt
PASS | svideo | stretch SD input (480i) | stretch on: widened (display aspect about 1.78-1.82) (20:11)
PASS | svideo | bitrate: CBR measured (480i) | CBR 11250 kbit/s measured (12060 kbit/s)
PASS | svideo | picture: brightness and saturation measured (480i) | brightness +100: brighter (Y 51.8 -> 173.8)
PASS | svideo | picture: brightness and saturation measured (480i) | brightness -100: darker (Y 51.8 -> 4.0)
PASS | svideo | picture: brightness and saturation measured (480i) | saturation -100: no colour (saturation 11.7 -> 1.3)
PASS | svideo | picture: hue measured (480i) | NTSC: hue control active
PASS | svideo | picture: hue measured (480i) | hue +90: colours shifted (hue 144.9 -> 160.0)
PASS | svideo | picture: hue measured (480i) | hue -90: colours shifted (hue 144.9 -> 127.6)
PASS | svideo | TV system change 480i -> 576i while capturing | change to 576i followed
PASS | svideo | TV system change 480i -> 576i while capturing | stream 720x576 50/1 tt
PASS | svideo | TV system change 480i -> 576i while capturing | The window showed the new source's picture after the change (perhaps reopened)?
PASS | svideo | capture at the source's mode (576i) | stream 720x576 50/1 tt
PASS | svideo | capture at the source's mode (576i) | standard PAL
PASS | svideo | every source mode (576i) | stream 720x576 50/1 tt
PASS | svideo | every source mode (576i) | 576i detected
PASS | svideo | every source mode (576i) | stream 720x576 50/1 tt
PASS | svideo | every source mode (576i) | 288p detected
PASS | svideo | source mode change while capturing (576i) | followed 576i -> 288p and back while capturing (to 288p: 1, to 576i: 1)
PASS | svideo | source mode change while capturing (576i) | the stream went on at 720x576
PASS | svideo | output sizes 640x480 and 480x360 (576i) | stream 640x480 25/1 progressive
PASS | svideo | output sizes 640x480 and 480x360 (576i) | stream 480x360 25/1 progressive
PASS | svideo | stretch SD input (576i) | stretch off: 4:3 picture (display aspect about 1.33-1.37) (15:11)
PASS | svideo | stretch SD input (576i) | stream 720x576 50/1 tt
PASS | svideo | stretch SD input (576i) | stretch on: widened (display aspect about 1.78-1.82) (20:11)
PASS | svideo | bitrate: CBR measured (576i) | CBR 11250 kbit/s measured (11968 kbit/s)
PASS | svideo | picture: brightness and saturation measured (576i) | brightness +100: brighter (Y 90.4 -> 208.4)
PASS | svideo | picture: brightness and saturation measured (576i) | brightness -100: darker (Y 90.4 -> 16.5)
PASS | svideo | picture: brightness and saturation measured (576i) | saturation -100: no colour (saturation 7.0 -> 0.8)
PASS | svideo | picture: hue measured (576i) | PAL: hue control inactive
PASS | svideo | bitrate: VBR, limits, per output size, change while capturing | VBR at the lowest: lower than CBR at the highest (VBR 3394, CBR 11968 kbit/s)
PASS | svideo | bitrate: VBR, limits, per output size, change while capturing | above the highest: refused or limited
PASS | svideo | bitrate: VBR, limits, per output size, change while capturing | below the lowest: refused or limited
PASS | svideo | bitrate: VBR, limits, per output size, change while capturing | 480x360 kept its bitrate
PASS | svideo | bitrate: VBR, limits, per output size, change while capturing | 720x480 kept its bitrate
PASS | svideo | bitrate: VBR, limits, per output size, change while capturing | bitrate changed while capturing
PASS | svideo | bitrate: VBR, limits, per output size, change while capturing | encoder restarted for it
PASS | svideo | picture: contrast, saturation, change while capturing | contrast +100: wider luma spread (spread 132.1 -> 209)
PASS | svideo | picture: contrast, saturation, change while capturing | contrast -100: narrower luma spread (spread 132.1 -> 44.9)
PASS | svideo | picture: contrast, saturation, change while capturing | saturation +100: more colour (saturation 6.9 -> 12.2)
PASS | svideo | picture: contrast, saturation, change while capturing | no encoder restart for a picture change
PASS | svideo | picture: contrast, saturation, change while capturing | saturation -100 applied while capturing (saturation at the end 0.8)
PASS | svideo | audio gain measured | gain -6 dB measured (-18.3 -> -24.3 dB)
PASS | svideo | audio gain measured | gain -12 dB measured (-18.3 -> -30.3 dB)
PASS | svideo | audio gain measured | gain 6 dB measured (-18.3 -> -12.3 dB)
PASS | svideo | audio gain measured | gain +12 dB measured (10-14; less if the sound clips) (-18.3 -> -6.3 dB)
PASS | svideo | H.264 format | H.264 format
PASS | svideo | close and reopen | first capture
PASS | svideo | close and reopen | second capture right after
PASS | svideo | close and reopen | third capture
PASS | svideo | signal lost and back while capturing | signal lost logged
PASS | svideo | signal lost and back while capturing | source found again
PASS | svideo | signal lost and back while capturing | The picture came back by itself after the cable was put back?
PASS | svideo | USB unplugged while capturing | device back after the replug
PASS | svideo | USB unplugged while capturing | device ready logged
PASS | svideo | USB unplugged while capturing | input kept after the replug
PASS | svideo | USB unplugged while capturing | capture after the replug
PASS | svideo | settings kept after a replug and a driver reload | kept after a replug
PASS | svideo | settings kept after a replug and a driver reload | kept after the driver was loaded again
PASS | svideo | v4l2-compliance | v4l2-compliance: 0 failures
PASS: 71  FAIL: 0  WARN: 0  SKIP: 0

Component:
=== gchd-test summary
test: component (deep)
device: USB 0fd9:005d; driver: 0.5.19
system: Linux Mint 22.1, kernel 6.8.0-146-generic x86_64
suite: 0.4 (2026-11-29)
built: 9851436 TODO: feat/stop-diag to delete
PASS | component | capture at the source size, DV timings (480i) | stream 720x480 (60000/1001|30000/1001) tt
PASS | component | capture at the source size, DV timings (480i) | DV timings: 480 lines, interlaced
PASS | component | output sizes (480i) | 640x480 offered
PASS | component | output sizes (480i) | stream 640x480 (30/1|30000/1001|25/1) progressive
PASS | component | output sizes (480i) | 480x360 offered
PASS | component | output sizes (480i) | stream 480x360 (30/1|30000/1001|25/1) progressive
SKIP | component | Allow 50/60 fps (480i) | Allow 50/60 fps: not for 480i
PASS | component | bitrate: CBR measured (480i) | CBR 11250 kbit/s measured (11959 kbit/s)
WARN | component | bitrate: CBR measured (480i) | test stopped by the tester
PASS: 7  FAIL: 0  WARN: 1  SKIP: 1
