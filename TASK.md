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

gchd-test T-110 20261130-022441 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-110-20261130-022441.log
== build
$ git fetch -q origin
$ git checkout -q fix/bitrate-cur
$ git pull -q --ff-only
commit: 8844b3f Bitrate control: the value returned by VIDIOC_S_CTRL is the bitrate in use; 0.6.1
commit: 8844b3f Bitrate control: the value returned by VIDIOC_S_CTRL is the bitrate in use; 0.6.1
build rc=0 warnings=0

=== step 1: the installed driver: after a load with a 1080 source's bitrate
installed driver: 0.6.0
$ v4l2-ctl -d /dev/video0 -i 1
Video input set to 1 (Component: Camera, no signal)
PROMPT: A window 'Elgato component' shows the PS3. Set the PS3's output to 1080i and wait until the window shows it. The window closes when you press Enter.
$ v4l2-ctl -d /dev/video0 -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/video0 -c video_bitrate_mode=1,video_bitrate=30000000
$ v4l2-ctl -d /dev/video0 -C video_bitrate
video_bitrate: 30000000
$ sudo rmmod elgato_gchd
$ sudo modprobe elgato_gchd
$ v4l2-ctl -d /dev/video0 -C video_bitrate -I
video_bitrate: 30000000
Video input : 1 (Component: no signal)
		fail: v4l2-test-controls.cpp(413): returned control value out of range
		fail: v4l2-test-controls.cpp(498): s_ctrl returned invalid control contents (009909cf)
	test VIDIOC_G/S_CTRL: FAIL
		fail: v4l2-test-controls.cpp(413): returned control value out of range
		fail: v4l2-test-controls.cpp(498): s_ctrl returned invalid control contents (009909cf)
	test VIDIOC_G/S_CTRL: FAIL
Total for elgato-gchd device /dev/video0: 115, Succeeded: 113, Failed: 2, Warnings: 4
$ grep -E ^Total /tmp/t110-compliance.txt
Total for elgato-gchd device /dev/video0: 115, Succeeded: 113, Failed: 2, Warnings: 4
[FAIL] installed driver 0.6.0, 1080i bitrate remembered: v4l2-compliance 0 failures (expected /Failed: 0,/, got: Total for elgato-gchd device /dev/video0: 115, Succeeded: 113, Failed: 2, Warnings: 4)
--- dmesg step 1
[50518.283680] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50518.403956] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[50518.575868] elgato_gchd 1-2:1.0: transcoder defaults loaded
[50518.640790] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[50518.658166] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[50518.658174] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[50518.658179] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[50518.658189] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[50519.419393] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[50520.475074] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50520.490139] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50520.490337] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50520.491377] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50520.491998] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[50520.492495] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50520.576164] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50520.898307] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[50525.511874] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[50530.512811] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[50535.513336] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=34
[50540.514116] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[50545.515325] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=744 bytes=48758784 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[50550.515667] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=895 bytes=58654720 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[50552.199063] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4bd raw6867=0xa6b4
[50553.028670] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[50553.028685] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[50553.034186] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[50553.804811] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[50553.804822] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[50553.804827] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50553.804837] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50555.000740] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50555.026088] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50555.026679] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50555.027590] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50555.028168] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50555.029129] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50555.132212] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50560.040405] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=104 bytes=6815744 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[50565.071691] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=219 bytes=14352384 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[50570.104758] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=334 bytes=21889024 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[50575.136873] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=449 bytes=29425664 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[50579.715728] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[50579.715734] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[50579.715737] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50579.715741] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50580.781519] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50580.796550] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50580.796765] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50580.797969] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50580.798687] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50580.799107] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50580.919188] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50585.811392] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=3
[50586.554749] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[50586.554754] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[50586.554757] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50586.554762] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50587.615785] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50587.630806] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50587.630995] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50587.632850] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50587.633418] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50587.633768] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50587.736569] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50592.639556] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=268 bytes=17563648 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[50593.346925] usbcore: deregistering interface driver elgato_gchd
[50593.376145] elgato_gchd 1-2:1.0: hardware shutdown done (state 0x0001 before, 0x0012 now)
[50593.419262] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[50593.419284] usbcore: registered new interface driver elgato_gchd
[50597.454933] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50597.454969] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50597.454975] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50597.454996] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.454999] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50597.455012] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50597.455016] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50597.455029] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50597.455032] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50597.455045] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.455048] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50597.455062] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50597.455065] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50597.455079] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.455082] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50597.455095] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50597.455098] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50597.455111] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50597.455131] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50597.455144] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50597.455150] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50597.455164] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.455168] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50597.455181] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50597.455192] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50597.455204] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50597.455212] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50597.455226] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50597.455258] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50597.455270] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.455303] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50597.455315] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50597.455320] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50597.455332] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50597.455337] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50597.455350] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50597.455354] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50597.455366] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.455370] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50597.455382] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50597.455386] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50597.455398] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50597.455401] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50597.455413] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50597.455423] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50597.455435] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.455439] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50597.455451] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50597.455455] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50597.455466] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50597.455472] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50597.455485] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50597.457898] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50597.457912] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.460231] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50597.460250] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50597.466364] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50597.466385] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50597.468870] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50597.468883] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50597.468913] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50597.468920] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0

=== step 2: install the fix
$ sudo rmmod elgato_gchd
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
   - This kernel never originally had a module by this name
 - Installation
   - Installing to /lib/modules/6.8.0-146-generic/updates/dkms/
depmod...
[32mInstalled with DKMS (rebuilt automatically after kernel updates).[0m
[32mudev rules installed (settings are remembered; device name /dev/elgato-gchd).[0m
[32mProfile command installed: gchd-profile (named sets of all settings).[0m
[32mDriver loaded. Plug in the Game Capture HD; it appears as a /dev/video device.[0m
Watch: v4l2-ctl -d /dev/elgato-gchd -v pixelformat=MPEG && ffplay -f mpegts /dev/elgato-gchd

$ ver
0.6.1
[PASS] driver 0.6.1
PROMPT: Unplug the Elgato and plug it in again; wait 5 s.
$ v4l2-ctl -d /dev/video0 -i 1
Video input set to 1 (Component: Camera, no signal)
--- dmesg step 2
[50597.524850] usbcore: deregistering interface driver elgato_gchd
[50606.674479] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[50606.674505] usbcore: registered new interface driver elgato_gchd
[50621.040878] usb 1-2: USB disconnect, device number 46
[50626.340756] usb 1-2: new high-speed USB device number 47 using xhci_hcd
[50626.730912] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[50626.730933] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[50626.730940] usb 1-2: Product: GameCapture HD
[50626.730945] usb 1-2: Manufacturer: Elgato
[50626.730948] usb 1-2: SerialNumber: 04107F1267
[50626.736442] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[50626.738790] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[50628.771391] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0

=== step 3: the fix: after a load with a 1080 source's bitrate
PROMPT: A window 'Elgato component' shows the PS3. Set the PS3's output to 1080i and wait until the window shows it. The window closes when you press Enter.
$ v4l2-ctl -d /dev/video0 -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/video0 -c video_bitrate_mode=1,video_bitrate=30000000
$ v4l2-ctl -d /dev/video0 -C video_bitrate
video_bitrate: 30000000
$ sudo rmmod elgato_gchd
$ sudo modprobe elgato_gchd
$ v4l2-ctl -d /dev/video0 -C video_bitrate -I
video_bitrate: 30000000
Video input : 1 (Component: no signal)
Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
$ grep -E ^Total /tmp/t110-compliance.txt
Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
[PASS] 0.6.1, 1080i bitrate remembered: v4l2-compliance 0 failures
--- dmesg step 3
[50628.921508] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[50629.208330] elgato_gchd 1-2:1.0: transcoder defaults loaded
[50629.266024] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[50629.279782] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[50629.279785] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[50629.279787] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50629.279791] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50630.025660] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[50630.452074] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[50630.452083] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[50630.452087] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50630.452094] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50631.463700] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50631.479665] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50631.479876] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50631.480782] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50631.481248] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50631.481793] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50631.602211] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50631.873735] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[50636.512075] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=104 bytes=6815744 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=22
[50644.111667] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[50644.111674] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[50644.111677] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50644.111682] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50645.176951] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50645.192418] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50645.193051] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50645.194191] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50645.194825] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50645.195293] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50645.314970] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50650.205483] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=2
[50650.985950] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[50650.985956] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[50650.985958] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50650.985962] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50652.015745] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50652.031628] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50652.031829] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50652.033149] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50652.033735] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50652.034142] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[50652.137482] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50657.040758] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=268 bytes=17563648 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[50657.906924] usbcore: deregistering interface driver elgato_gchd
[50657.935195] elgato_gchd 1-2:1.0: hardware shutdown done (state 0x0001 before, 0x0012 now)
[50657.967505] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[50657.967525] usbcore: registered new interface driver elgato_gchd
[50662.000218] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50662.000260] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50662.000266] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50662.000277] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.000280] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50662.000290] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50662.000293] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50662.000303] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50662.000306] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50662.000316] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.000318] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50662.000384] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50662.000388] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50662.000397] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.000400] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50662.000409] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50662.000412] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50662.000424] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50662.000433] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50662.000442] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50662.000447] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50662.000456] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.000460] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50662.000469] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50662.000476] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50662.000485] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50662.000492] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50662.000501] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50662.000529] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50662.000539] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.000567] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50662.000578] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50662.000582] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50662.000613] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50662.000617] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50662.000626] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50662.000629] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50662.000638] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.000640] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50662.000649] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50662.000652] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50662.000660] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50662.000663] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50662.000672] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50662.000682] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50662.000691] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.000694] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50662.000703] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50662.000707] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50662.000716] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50662.000720] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50662.000729] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50662.002375] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50662.002385] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.003491] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50662.003502] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50662.007077] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50662.007087] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50662.008803] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50662.008812] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50662.008842] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50662.008847] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0

=== step 4: the fix: after a load with a 720p source's bitrate
$ v4l2-ctl -d /dev/video0 -i 1
Video input set to 1 (Component: Camera, no signal)
PROMPT: A window 'Elgato component' shows the PS3. Set the PS3's output to 720p and wait until the window shows it. The window closes when you press Enter.
$ v4l2-ctl -d /dev/video0 -v width=1920,height=1080,pixelformat=MPEG
$ v4l2-ctl -d /dev/video0 -c video_bitrate_mode=1,video_bitrate=26250000
$ v4l2-ctl -d /dev/video0 -C video_bitrate
video_bitrate: 26250000
$ sudo rmmod elgato_gchd
$ sudo modprobe elgato_gchd
$ v4l2-ctl -d /dev/video0 -C video_bitrate -I
video_bitrate: 11250000
Video input : 1 (Component: no signal)
Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
$ grep -E ^Total /tmp/t110-compliance.txt
Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
[PASS] 0.6.1, 720p bitrate remembered: v4l2-compliance 0 failures
--- dmesg step 4
[50662.048639] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50662.183272] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[50662.278003] elgato_gchd 1-2:1.0: transcoder defaults loaded
[50662.341722] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[50662.357827] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[50662.357834] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[50662.357837] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50662.357844] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50663.165211] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[50664.402363] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50664.418457] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50664.418711] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50664.419658] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50664.420209] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[50664.420820] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[50664.541020] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50664.832905] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[50669.449785] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=104 bytes=6815744 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=23
[50674.482006] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=219 bytes=14352384 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[50679.515021] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=334 bytes=21889024 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
[50684.546781] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=449 bytes=29425664 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
[50689.575282] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=564 bytes=36962304 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
[50694.608862] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=679 bytes=44498944 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=46
[50699.642526] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=794 bytes=52035584 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
[50704.674745] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=909 bytes=59572224 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
[50707.520092] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[50708.288199] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[50708.306297] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[50709.133359] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[50709.133369] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[50709.133372] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[50709.133380] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[50710.255785] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50710.274521] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50710.274773] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50710.276218] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50710.277087] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[50710.277532] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[50710.347328] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50715.292309] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[50720.297188] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[50727.330297] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[50727.330308] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[50727.330311] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[50727.330316] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[50728.420692] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50728.436449] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50728.436875] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50728.438168] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50728.438930] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[50728.439784] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[50728.509086] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50733.454688] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=7
[50734.094228] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[50734.094233] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[50734.094236] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[50734.094241] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[50735.186204] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[50735.202519] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[50735.202874] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[50735.204147] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[50735.205139] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[50735.205735] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[50735.274983] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[50740.221207] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=7
[50740.802472] usbcore: deregistering interface driver elgato_gchd
[50740.830192] elgato_gchd 1-2:1.0: hardware shutdown done (state 0x0001 before, 0x0012 now)
[50740.858511] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[50740.858782] usbcore: registered new interface driver elgato_gchd
[50744.893345] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50744.893395] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.893406] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.893425] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.893430] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.893448] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.893452] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.893469] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.893474] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50744.893490] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.893495] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50744.893511] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.893516] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.893532] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.893537] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.893607] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.893616] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.893635] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.893648] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.893666] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.893673] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.893690] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.893696] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.893713] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.893724] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.893740] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.893751] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.893768] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.893808] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.893826] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.893867] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.893884] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.893890] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.893907] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.893913] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.893930] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.893934] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.893951] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.893968] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.893989] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.893994] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.894011] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.894021] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.894036] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.894059] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.894077] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.894084] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.894099] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.894104] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.894119] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.894127] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.894142] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.900930] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.900939] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.904168] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.904185] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.906875] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.906892] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.909689] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50744.909707] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.909741] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50744.909749] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0

=== step 5: the fix: without a reload
$ v4l2-ctl -d /dev/video0 -i 1
Video input set to 1 (Component: Camera, no signal)
Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
$ grep -E ^Total /tmp/t110-compliance.txt
Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
[PASS] 0.6.1, no reload: v4l2-compliance 0 failures
--- dmesg step 5
[50744.961575] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50744.965128] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50744.965173] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.965182] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.965204] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.965209] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.965224] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.965229] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.965244] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.965249] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50744.965270] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.965274] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=0 streaming=0
[50744.965288] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.965293] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.965307] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.965311] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.965323] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.965327] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.965339] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.965351] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.965363] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.965370] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.965383] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.965388] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.965400] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.965409] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.965422] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.965430] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.965443] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.965480] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.965486] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.965507] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.965514] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.965517] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.965523] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.965526] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.965533] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.965535] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.965542] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.965544] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.965550] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.965552] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.966132] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.966167] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.966178] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.966210] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.966218] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.966247] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.966255] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.966282] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.966289] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.966339] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=0 streaming=0
[50744.966347] elgato_gchd 1-2:1.0: input selected: input=0; detection deferred until device open
[50744.968366] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=0 streaming=0
[50744.968377] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.970442] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=0 streaming=0
[50744.970457] elgato_gchd 1-2:1.0: input selected: input=2; detection deferred until device open
[50744.972400] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=0 streaming=0
[50744.972413] elgato_gchd 1-2:1.0: input selected: input=3; detection deferred until device open
[50744.974718] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=0 streaming=0
[50744.974728] elgato_gchd 1-2:1.0: input selected: input=1; detection deferred until device open
[50744.974752] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[50744.974757] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0

=== summary (T-110, 8844b3f Bitrate control: the value returned by VIDIOC_S_CTRL is the bitrate in use; 0.6.1)
FAIL | step 1 the installed driver: after a load with a 1080 source's bitrate | installed driver 0.6.0, 1080i bitrate remembered: v4l2-compliance 0 failures (expected /Failed: 0,/, got: Total for elgato-gchd device /dev/video0: 115, Succeeded: 113, Failed: 2, Warnings: 4)
PASS | step 2 install the fix | driver 0.6.1
PASS | step 3 the fix: after a load with a 1080 source's bitrate | 0.6.1, 1080i bitrate remembered: v4l2-compliance 0 failures
PASS | step 4 the fix: after a load with a 720p source's bitrate | 0.6.1, 720p bitrate remembered: v4l2-compliance 0 failures
PASS | step 5 the fix: without a reload | 0.6.1, no reload: v4l2-compliance 0 failures
