# TASK T-109 — "H.264 Level 3.1" instead of "Allow 50/60 fps"; help for every setting

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** in progress, branch `feat/level31` (0.6.0)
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
   (level 3.1, colour range, stretch).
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

## Hardware test (maintainer)

T-109 again (second run: windows to set the PS3, the short help texts):

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-109.sh > tests/T-109.sh
bash gchd-test.sh T-109 --branch feat/level31
```

Paste the summary (and the log when something fails).

## Maintainer comments

I've been wanting to make this comment for a while and I thought I could wait until the documentation task, but no. I have a problem with the English you use. Why do you default with me to en-GB? I work exclusively with en-US. I need all text in the driver (source) and programs, in all documentation, and in all our communication to be en-US.

gchd-test T-109 20261130-011100 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-109-20261130-011100.log
== build
$ git fetch -q origin
$ git checkout -q feat/level31
$ git pull -q --ff-only
commit: fe84e4c TASK: T-109 run 1 to Findings (test error at the frame rate; window and short help texts done); comments emptied
commit: fe84e4c TASK: T-109 run 1 to Findings (test error at the frame rate; window and short help texts done); comments emptied
build rc=0 warnings=0

=== step 1: install (driver, settings programs, OBS plugin)
$ sudo rmmod elgato_gchd
$ bash /home/ff5/elgato-gchd/install-driver.sh --all --yes --in-terminal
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

[1m==> Settings programs[0m
[32mSettings installed: 'Elgato Game Capture HD' in the system settings menu (Preferences > Hardware; gchd-settings-gui); text menu: gchd-settings[0m

[1m==> OBS plugin[0m
[32mOBS plugin installed in /home/ff5/.config/obs-studio/plugins/obs-elgato-gchd. Restart OBS and add the source 'Elgato Game Capture HD'.[0m

$ cat /sys/module/elgato_gchd/version
0.6.0
[PASS] driver 0.6.0
PROMPT: Connect the PS3 to component. Unplug the Elgato and plug it in again; wait 5 s.
$ v4l2-ctl -d /dev/video0 -i 1
Video input set to 1 (Component: Camera, no signal)
$ v4l2-ctl -d /dev/video0 -v width=1920,height=1080,pixelformat=MPEG
PROMPT: A window 'Elgato component' shows the PS3. Set the PS3's output to 720p and wait until the window shows it (close the window if it freezes; it reopens). The window closes when you press Enter.
$ v4l2-ctl -d /dev/video0 --get-dv-timings
DV timings:
	Active width: 1280
	Active height: 720
	Total width: 1650
	Total height: 750
	Frame format: progressive
	Polarities: +vsync +hsync
	Pixelclock: 74250000 Hz (60.00 frames per second)
	Horizontal frontporch: 110
	Horizontal sync: 40
	Horizontal backporch: 220
	Vertical frontporch: 5
	Vertical sync: 5
	Vertical backporch: 20
	Standards: CTA-861
	CTA-861 VIC: 4
	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC
[PASS] source detected: 720 lines
--- dmesg step 1
[46096.986063] usbcore: deregistering interface driver elgato_gchd
[46108.229656] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[46108.229679] usbcore: registered new interface driver elgato_gchd
[46175.514303] usb 1-2: USB disconnect, device number 42
[46180.949456] usb 1-2: new high-speed USB device number 43 using xhci_hcd
[46181.333909] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[46181.333925] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[46181.333929] usb 1-2: Product: GameCapture HD
[46181.333933] usb 1-2: Manufacturer: Elgato
[46181.333936] usb 1-2: SerialNumber: 04107F1267
[46181.340538] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[46181.345002] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[46183.786086] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[46183.911373] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[46184.534363] elgato_gchd 1-2:1.0: state 0x11 reached without completion flag (completion=0x0008); accepted
[46184.609318] elgato_gchd 1-2:1.0: transcoder defaults loaded
[46184.667451] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[46184.682277] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46184.682281] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46184.682284] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46184.682292] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46185.434742] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[46185.864023] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46185.864038] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46185.864045] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46185.864056] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46186.871913] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46186.887176] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46186.887397] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46186.888704] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46186.889399] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46186.889840] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[46186.960110] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46187.240215] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46191.907905] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[46195.924976] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46195.924985] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46195.924990] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46195.925052] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46196.992602] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46197.014416] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46197.014765] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46197.016119] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46197.017555] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46197.018447] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[46197.087047] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46202.033599] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0

=== step 2: the control
$ v4l2-ctl -d /dev/video0 -l

User Controls

                     brightness 0x00980900 (int)    : min=-100 max=100 step=1 default=0 value=0 flags=slider
                       contrast 0x00980901 (int)    : min=-100 max=100 step=1 default=0 value=0 flags=slider
                     saturation 0x00980902 (int)    : min=-100 max=100 step=1 default=0 value=0 flags=slider
                            hue 0x00980903 (int)    : min=-180 max=180 step=1 default=0 value=0 flags=slider
               stretch_sd_input 0x009819f1 (bool)   : default=0 value=0
               hdmi_color_range 0x009819f3 (menu)   : min=0 max=1 default=0 value=0 (Standard)
           analog_audio_gain_db 0x009819f4 (int)    : min=-12 max=12 step=1 default=0 value=0
                h_264_level_3_1 0x009819f5 (bool)   : default=0 value=0

Codec Controls

             video_bitrate_mode 0x009909ce (menu)   : min=0 max=1 default=1 value=1 (Constant Bitrate) flags=update
                  video_bitrate 0x009909cf (int)    : min=10000000 max=26250000 step=1000 default=26250000 value=26250000 flags=volatile, execute-on-write

Digital Video Controls

                  power_present 0x00a00964 (bitmask): max=0x00000001 default=0x00000000 value=0 flags=read-only, volatile
[PASS] control h_264_level_3_1 (bool, default 0)
$ sh -c v4l2-ctl -d /dev/video0 -l | grep -c allow_50_60_fps
0
[PASS] no allow_50_60_fps any more
$ l31_state
active
[PASS] active with 720p
$ v4l2-ctl -d /dev/video0 -c h_264_level_3_1=1
$ v4l2-ctl -d /dev/video0 --get-parm
Streaming Parameters Video Capture:
	Capabilities     : timeperframe
	Frames per second: 60.000 (60/1)
	Read buffers     : 2
[PASS] frame rate reported with level 3.1: the source's (60)
$ v4l2-ctl -d /dev/video0 -v width=1920,height=1080,pixelformat=MPEG
$ level /tmp/t109-on.ts
31
[PASS] level 3.1 on: H.264 level 31 in the stream
$ v4l2-ctl -d /dev/video0 -c h_264_level_3_1=0
$ level /tmp/t109-off.ts
40
[PASS] level 3.1 off: H.264 level 40 in the stream
--- dmesg step 2
[46206.762393] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46206.762399] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46206.762401] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46206.762406] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46207.930247] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46207.945382] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46207.945579] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46207.946506] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46207.946989] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46207.947546] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[46208.018360] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46212.951618] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46217.631166] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46217.631172] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46217.631174] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46217.631179] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46218.930257] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46218.945502] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46218.945705] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46218.947018] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46218.947990] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46218.948481] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[46219.018175] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46223.963347] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0

=== step 3: settings files and profiles of 0.5 (Allow 50/60 fps, inverse)
$ sudo cp -a /etc/modprobe.d/elgato-gchd-settings.conf /tmp/gchd-settings.conf.bak
$ sudo sh -c sed -i 's/ level31=[0-9]*//; s/$/ allow_5060=0/' /etc/modprobe.d/elgato-gchd-settings.conf
$ cat /etc/modprobe.d/elgato-gchd-settings.conf
options elgato_gchd input=1 output=0 format=1 out_bitrate_mode=0,1,1,1,1,1 out_bitrate_cbr=0,11250,15000,26250,11250,11250 out_bitrate_vbr=8000,6000,8000,10000,0,0 stretch=0 hd_output=0 hdmi_range=0 picture=0,0,0,0 audio_gain=0 std_composite=2 std_svideo=2 allow_5060=0
$ v4l2-ctl -d /dev/video0 -i 1
Video input set to 1 (Component: Camera, no signal)
$ l31
1
[PASS] allow_5060=0 of a 0.5 settings file loads as level 3.1 on
$ v4l2-ctl -d /dev/video0 -c h_264_level_3_1=0
$ cat /etc/modprobe.d/elgato-gchd-settings.conf
options elgato_gchd input=1 output=0 format=1 out_bitrate_mode=0,1,1,1,1,1 out_bitrate_cbr=0,11250,15000,26250,11250,11250 out_bitrate_vbr=8000,6000,8000,10000,0,0 stretch=0 hd_output=0 level31=0 hdmi_range=0 picture=0,0,0,0 audio_gain=0 std_composite=2 std_svideo=2
[PASS] the settings file now has level31=0
$ gchd-profile -d /dev/video0 load T-109 old
$ l31
1
[PASS] a 0.5 profile with allow_50_60_fps=0 loads as level 3.1 on
$ gchd-profile -d /dev/video0 save T-109 new --replace
$ cat /home/ff5/.config/elgato-gchd/profiles/T-109 new.conf
# elgato-gchd profile 1
input=1
output=0
video_bitrate_mode=1
video_bitrate=11250000
stretch_sd_input=0
h_264_level_3_1=1
hdmi_color_range=0
brightness=0
contrast=0
saturation=0
hue=0
analog_audio_gain_db=0
[PASS] a new profile holds h_264_level_3_1=1
$ v4l2-ctl -d /dev/video0 -c h_264_level_3_1=0
--- dmesg step 3
[46228.446136] usbcore: deregistering interface driver elgato_gchd
[46228.476469] elgato_gchd 1-2:1.0: hardware shutdown done (state 0x0001 before, 0x0012 now)
[46229.522179] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[46229.522223] usbcore: registered new interface driver elgato_gchd

=== step 4: inactive where it has no effect
PROMPT: A window 'Elgato component' shows the PS3. Set the PS3's output to 1080i and wait until the window shows it (close the window if it freezes; it reopens). The window closes when you press Enter.
$ v4l2-ctl -d /dev/video0 --get-dv-timings
DV timings:
	Active width: 1920
	Active height: 1080
	Total width: 2200
	Total height: 1125
	Frame format: interlaced
	Polarities: +vsync +hsync
	Pixelclock: 74250000 Hz (60.00 fields per second)
	Horizontal frontporch: 88
	Horizontal sync: 44
	Horizontal backporch: 148
	Field 1:
	Vertical frontporch: 2
	Vertical sync: 5
	Vertical backporch: 15
	Field 2:
	Vertical frontporch: 2
	Vertical sync: 5
	Vertical backporch: 16
	Standards: CTA-861
	CTA-861 VIC: 5
	Flags: framerate can be reduced by 1/1.001, half-line, CE-video, has CTA-861 VIC
[PASS] source detected: 1080 lines
$ l31_state
inactive
[PASS] inactive with 1080i
PROMPT: A window 'Elgato component' shows the PS3. Set the PS3's output to 720p and wait until the window shows it (close the window if it freezes; it reopens). The window closes when you press Enter.
$ v4l2-ctl -d /dev/video0 --get-dv-timings
DV timings:
	Active width: 1280
	Active height: 720
	Total width: 1650
	Total height: 750
	Frame format: progressive
	Polarities: +vsync +hsync
	Pixelclock: 74250000 Hz (60.00 frames per second)
	Horizontal frontporch: 110
	Horizontal sync: 40
	Horizontal backporch: 220
	Vertical frontporch: 5
	Vertical sync: 5
	Vertical backporch: 20
	Standards: CTA-861
	CTA-861 VIC: 4
	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC
[PASS] source detected: 720 lines
$ l31_state
active
[PASS] active again with 720p
--- dmesg step 4
[46236.869134] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[46237.058957] elgato_gchd 1-2:1.0: transcoder defaults loaded
[46237.125695] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[46237.140634] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46237.140639] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46237.140642] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46237.140649] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46237.919303] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[46239.007162] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46239.024100] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46239.024355] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46239.025651] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46239.026299] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46239.026738] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46239.096718] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46239.387086] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46244.042293] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[46249.047795] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[46254.053689] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[46259.060484] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[46262.278728] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4ab raw6867=0xbf59
[46263.111447] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[46263.111458] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[46263.126428] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[46264.269649] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[46264.269657] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46264.269661] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46264.269671] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46265.419136] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46265.439283] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46265.439498] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46265.440826] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46265.441527] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46265.441966] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46265.562019] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46270.452300] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46275.475558] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=218 bytes=14286848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46280.497685] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=333 bytes=21823488 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46287.353373] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[46287.353379] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46287.353382] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46287.353388] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46288.480137] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46288.500427] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46288.500640] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46288.501597] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46288.502076] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46288.502552] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46288.606466] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46293.503488] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46298.410746] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[46298.410751] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46298.410755] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46298.410760] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46299.550296] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46299.565908] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46299.566221] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46299.568110] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46299.568642] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46299.569098] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46299.688535] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46304.584737] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=20
[46309.602423] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=218 bytes=14286848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=47
[46314.630469] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=333 bytes=21823488 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=46
[46319.652863] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=448 bytes=29360128 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=46
[46324.676741] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=563 bytes=36896768 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=46
[46329.699002] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=678 bytes=44433408 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=48
[46334.722538] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=793 bytes=51970048 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=47
[46338.568520] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46339.403865] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[46339.439727] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[46339.745265] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=908 bytes=59506688 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=46
[46340.429212] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46340.429219] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46340.429222] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46340.429228] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46341.579844] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46341.598832] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46341.599064] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46341.600391] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46341.600992] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46341.601836] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46341.671750] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46346.616362] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46351.622444] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46357.998360] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46357.998367] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46357.998370] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46357.998376] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46359.083959] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46359.105287] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46359.105611] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46359.107454] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46359.108007] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46359.108844] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46359.177954] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46364.124459] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0

=== step 5: settings window
PROMPT: Open the settings window (System > Preferences > Hardware > Elgato Game Capture HD, or run gchd-settings-gui). Input: Component, the PS3 at 720p.
[PASS] Every setting's name has a small help icon, and resting the mouse on it shows a help text? -- I don't think the help icon looks nice with all of them unaligned with each other. I think the floating help is enough. Maybe if it can be done not only over the name but over the element the user interacts with (slider, drop-down menu, etc).
[PASS] The help texts are short and clear ('H.264 Level 3.1': playable on older devices)?
PROMPT: Switch 'H.264 Level 3.1' on in the window.
$ l31
1
[PASS] the window switched the control on
PROMPT: A window 'Elgato component' shows the PS3. Set the PS3's output to 1080i and wait until the window shows it (close the window if it freezes; it reopens). The window closes when you press Enter.
$ v4l2-ctl -d /dev/video0 --get-dv-timings
DV timings:
	Active width: 1920
	Active height: 1080
	Total width: 2200
	Total height: 1125
	Frame format: interlaced
	Polarities: +vsync +hsync
	Pixelclock: 74250000 Hz (60.00 fields per second)
	Horizontal frontporch: 88
	Horizontal sync: 44
	Horizontal backporch: 148
	Field 1:
	Vertical frontporch: 2
	Vertical sync: 5
	Vertical backporch: 15
	Field 2:
	Vertical frontporch: 2
	Vertical sync: 5
	Vertical backporch: 16
	Standards: CTA-861
	CTA-861 VIC: 5
	Flags: framerate can be reduced by 1/1.001, half-line, CE-video, has CTA-861 VIC
[PASS] source detected: 1080 lines
PROMPT: Look at the settings window (it updates within 2 s).
[PASS] 'H.264 Level 3.1' is hidden in the window with 1080i?
PROMPT: A window 'Elgato component' shows the PS3. Set the PS3's output to 720p and wait until the window shows it (close the window if it freezes; it reopens). The window closes when you press Enter.
$ v4l2-ctl -d /dev/video0 --get-dv-timings
DV timings:
	Active width: 1280
	Active height: 720
	Total width: 1650
	Total height: 750
	Frame format: progressive
	Polarities: +vsync +hsync
	Pixelclock: 74250000 Hz (60.00 frames per second)
	Horizontal frontporch: 110
	Horizontal sync: 40
	Horizontal backporch: 220
	Vertical frontporch: 5
	Vertical sync: 5
	Vertical backporch: 20
	Standards: CTA-861
	CTA-861 VIC: 4
	Flags: framerate can be reduced by 1/1.001, CE-video, has CTA-861 VIC
[PASS] source detected: 720 lines
PROMPT: Switch 'H.264 Level 3.1' off in the window and close it.
$ l31
0
[PASS] the window switched the control off
--- dmesg step 5
[46501.620552] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46501.620560] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46501.620565] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46501.620572] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46502.714936] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46502.731073] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46502.731430] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46502.732904] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46502.733914] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46502.734618] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46502.803751] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46509.020525] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46509.020533] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46509.020538] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46509.020544] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46510.171498] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46510.189963] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46510.190319] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46510.191676] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46510.192346] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46510.192814] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46510.262443] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46513.534985] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46513.534992] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46513.534997] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46513.535003] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46514.651692] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46514.666912] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46514.667222] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46514.669262] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46514.669883] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46514.670366] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46514.739505] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46522.454377] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46522.454386] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46522.454397] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46522.454406] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46523.518990] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46523.534364] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46523.534564] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46523.535880] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46523.536465] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46523.536944] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46523.607327] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46525.314631] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46525.314653] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46525.314663] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46525.314677] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46526.335967] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46526.351438] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46526.351659] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46526.352955] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46526.353617] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46526.354029] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46526.424055] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46528.114842] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46528.114852] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46528.114857] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46528.114865] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46529.147361] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46529.173279] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46529.173517] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46529.174934] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46529.175482] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46529.175952] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46529.245790] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46532.501375] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46532.501387] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46532.501393] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46532.501402] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46533.683695] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46533.703412] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46533.703780] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46533.705073] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46533.705905] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46533.706490] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46533.776007] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46535.457180] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46535.457186] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46535.457189] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46535.457194] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46536.440305] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46536.455317] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46536.455514] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46536.457662] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46536.458315] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46536.458737] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46536.527878] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46538.189522] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46538.189527] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46538.189529] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46538.189534] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46539.176432] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46539.191194] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46539.191378] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46539.193976] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46539.195125] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46539.195505] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46539.263631] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46541.037298] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46541.037305] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46541.037309] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46541.037315] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46542.189113] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46542.207996] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46542.208278] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46542.209259] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46542.209788] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46542.210395] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46542.280643] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46543.976331] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46543.976341] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46543.976346] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46543.976354] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46545.069748] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46545.086026] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46545.086281] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46545.087484] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46545.088842] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46545.089533] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46545.159035] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46548.482542] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46548.482548] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46548.482551] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46548.482558] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46549.591054] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46549.606045] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46549.606254] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46549.607643] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46549.608687] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46549.609149] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46549.678955] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46552.904226] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46552.904234] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46552.904237] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46552.904242] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46553.935919] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46553.951821] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46553.952041] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46553.953292] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46553.953969] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46553.954408] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46554.024731] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46567.849053] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46567.849066] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46567.849078] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46567.849087] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46568.901065] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46568.917024] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46568.917393] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46568.918612] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46568.919365] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46568.919830] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46568.989873] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46572.210146] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46572.210154] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46572.210159] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46572.210165] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46573.268592] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46573.283757] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46573.283957] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46573.285385] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46573.286080] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46573.286614] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46573.356291] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46576.670344] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[46576.670356] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46576.670362] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46576.670371] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46577.649636] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46577.664729] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46577.664954] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46577.666793] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46577.667324] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46577.667716] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46577.737285] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46584.067434] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46584.067455] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46584.067461] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46584.067469] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46585.208539] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46585.224601] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46585.224812] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46585.226454] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46585.226992] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46585.227541] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46585.297142] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46587.005382] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46587.005388] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46587.005391] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46587.005397] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46588.064727] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46588.079469] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46588.079668] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46588.081688] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46588.082269] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46588.082685] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46588.135249] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46589.834334] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46589.834342] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46589.834346] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46589.834352] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46590.977316] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46590.993041] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46590.993243] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46590.995444] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46590.996142] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46590.996998] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46591.065525] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46592.777242] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46592.777252] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46592.777257] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46592.777265] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46593.879776] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46593.901364] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46593.901731] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46593.903309] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46593.904096] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46593.904626] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46593.974092] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46597.199757] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46597.199765] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46597.199768] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46597.199774] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46598.219102] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46598.234651] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46598.234846] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46598.236088] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46598.236768] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46598.237168] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46598.307491] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46601.538451] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46601.538472] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46601.538483] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46601.538499] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46602.665173] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46602.681701] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46602.681920] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46602.683343] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46602.683845] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46602.684423] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46602.754351] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46611.990408] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46611.990416] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46611.990420] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46611.990427] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46613.024029] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46613.041103] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46613.041451] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46613.043310] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46613.044168] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46613.045126] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46613.113553] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46617.865841] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46617.865847] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46617.865850] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46617.865855] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46618.983664] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46619.005815] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46619.006203] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46619.007446] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46619.008426] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46619.009100] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46619.078688] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46622.383023] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46622.383031] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46622.383035] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46622.383040] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46623.545225] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46623.562123] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46623.562383] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46623.563683] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46623.564281] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46623.565277] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46623.634658] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46625.335280] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46625.335285] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46625.335288] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46625.335292] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46626.455150] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46626.475544] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46626.475759] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46626.476887] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46626.477857] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46626.478445] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46626.548094] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46628.425697] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[46628.425702] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46628.425704] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46628.425708] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46629.529552] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46629.545305] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46629.545686] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46629.546718] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46629.547500] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46629.547939] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46629.618087] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46631.344845] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46631.344853] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46631.344857] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46631.344863] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46632.471058] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46632.490993] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46632.491288] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46632.492556] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46632.493399] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46632.494070] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46632.563772] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46634.480857] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46634.480864] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46634.480868] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46634.480873] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46635.584861] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46635.599891] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46635.600106] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46635.601236] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46635.601942] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46635.602424] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46635.672526] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46638.990020] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46638.990026] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46638.990029] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46638.990033] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46640.153563] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46640.169010] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46640.169314] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46640.170646] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46640.171249] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46640.171909] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46640.241862] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46641.954869] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46641.954875] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46641.954879] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46641.954885] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46643.088539] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46643.103782] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46643.104031] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46643.105239] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46643.105946] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46643.106367] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46643.176242] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46647.612373] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46647.612379] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46647.612382] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46647.612388] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46648.670536] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46648.686589] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46648.686807] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46648.688500] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46648.689042] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46648.689540] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46648.759300] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46651.979904] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46651.979922] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46651.979932] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46651.979947] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46653.116326] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46653.133114] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46653.133332] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46653.134344] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46653.134880] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46653.135367] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46653.205536] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46657.921601] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46657.921607] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46657.921611] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46657.921616] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46658.917590] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46658.933743] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46658.933932] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46658.935170] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46658.935863] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46658.936428] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46659.006234] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46665.652680] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46665.652684] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46665.652686] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46665.652692] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46666.677711] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46666.692861] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46666.693116] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46666.694044] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46666.694551] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46666.695042] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46666.765522] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46671.703052] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=25
[46676.720670] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=221 bytes=14483456 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[46681.744019] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=336 bytes=22020096 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
[46686.762816] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=451 bytes=29556736 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[46691.783015] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=566 bytes=37093376 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=44
[46696.804471] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=681 bytes=44630016 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[46701.509631] elgato_gchd 1-2:1.0: component poll: 2B=ba 2A=f2 raw6665=0xb4a3 raw6867=0xbf59
[46701.825862] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=796 bytes=52166656 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[46702.286715] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[46702.286723] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[46702.306467] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[46706.696694] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xa03c
[46706.696699] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46706.696702] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46706.696707] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46707.776658] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46707.792143] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46707.792377] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46707.793885] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46707.794794] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46707.795381] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46707.914694] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46712.809218] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46717.841586] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xa03c
[46717.841593] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46717.841597] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46717.841602] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46718.910255] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46718.926798] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46718.927035] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46718.928669] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46718.929474] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46718.929905] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46719.049282] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46720.940136] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03c
[46720.940142] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46720.940145] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46720.940149] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46721.974748] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46721.989559] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46721.989818] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46721.991123] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46721.992015] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46721.992658] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46722.095434] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46726.991915] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46733.004196] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[46733.004210] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46733.004217] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46733.004226] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46734.093921] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46734.110471] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46734.110722] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46734.111603] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46734.112117] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46734.112646] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46734.233359] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46739.154315] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xa03c
[46739.154323] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46739.154328] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46739.154334] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46740.318537] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46740.334644] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46740.334973] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46740.335971] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46740.336761] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46740.337317] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46740.440830] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46742.888279] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xa03d
[46742.888284] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[46742.888286] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46742.888290] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46744.048137] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46744.063744] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46744.063955] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46744.065357] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46744.065851] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[46744.066291] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46744.186327] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46749.081439] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=22
[46754.101883] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=218 bytes=14286848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[46759.125913] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=333 bytes=21823488 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=45
[46759.372266] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4a0 raw6867=0xa03d
[46760.202570] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46760.202580] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[46760.217339] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[46761.225023] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf58
[46761.225029] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46761.225033] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46761.225040] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46762.357838] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46762.385067] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46762.387795] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46762.389367] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46762.390387] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46762.391245] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46762.457694] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46767.391644] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46772.411390] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=221 bytes=14483456 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46777.433547] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=336 bytes=22020096 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46782.454449] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=451 bytes=29556736 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46784.961382] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46784.961389] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46784.961392] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46784.961398] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46786.059982] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46786.078810] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46786.079074] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46786.080256] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46786.080819] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46786.081691] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46786.151429] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46787.978831] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46787.978848] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46787.978878] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46787.979003] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46789.072781] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46789.090079] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46789.090293] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46789.091698] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46789.092320] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46789.093304] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46789.162574] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46794.095179] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46799.971549] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf58
[46799.971558] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46799.971563] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46799.971570] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46801.119655] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46801.135751] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46801.136081] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46801.137255] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46801.137737] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46801.138301] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46801.208478] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46805.942572] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46805.942582] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46805.942588] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46805.942597] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46807.064332] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46807.082685] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46807.082906] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46807.083751] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46807.084346] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46807.084805] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46807.155161] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46808.817486] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46808.817495] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46808.817499] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46808.817505] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46809.887089] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46809.914232] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46809.914679] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46809.916789] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46809.917693] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46809.918971] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46809.986890] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46813.240371] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46813.240383] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46813.240389] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46813.240398] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46814.378509] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46814.393866] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46814.394098] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46814.395140] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46814.395806] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46814.396221] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46814.449813] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46816.156082] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46816.156095] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46816.156099] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46816.156105] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0

=== step 6: text menu
PROMPT: In a terminal run gchd-settings. Open 'H.264 Level 3.1', read the text, choose Off, then Quit.
[PASS] The text menu shows 'H.264 Level 3.1' with a help text in its menu?
--- dmesg step 6
[46817.305673] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46817.322853] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46817.323188] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46817.324383] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46817.324940] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46817.325401] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46817.395488] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46823.703049] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46823.703059] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46823.703066] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46823.703076] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46824.838205] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46824.853969] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46824.854166] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46824.855587] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46824.856318] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46824.856770] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46824.926837] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46836.666370] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46836.666375] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46836.666377] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46836.666381] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46837.770753] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46837.785821] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46837.786043] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46837.787856] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46837.788665] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46837.789072] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46837.858410] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46865.779375] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[46865.779381] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46865.779383] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46865.779388] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46866.957021] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46866.975597] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46866.976142] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46866.977488] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46866.978067] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46866.978793] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46867.048280] elgato_gchd 1-2:1.0: gchd-diag START transition completed

=== step 7: OBS
PROMPT: Open OBS, open the properties of the Elgato Game Capture HD source (component, 720p).
[PASS] Every property has OBS's help icon and resting the mouse on it shows a help text, 'H.264 Level 3.1' too?
PROMPT: Switch 'H.264 Level 3.1' on in the properties, wait 2 s.
$ l31
1
[PASS] OBS switched the control on
PROMPT: Set the PS3 to 1080i and wait until OBS's preview shows it; close and open the properties again.
[PASS] 'H.264 Level 3.1' is hidden in the properties with 1080i?
PROMPT: Set the PS3 back to 720p and wait until OBS's preview shows it; switch 'H.264 Level 3.1' off in the properties, close OBS.
$ l31
0
[PASS] OBS switched the control off
--- dmesg step 7
[46888.973796] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[46888.973804] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[46888.973807] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[46888.973814] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[46890.173524] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[46890.199080] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46890.199446] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46890.200409] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46890.201057] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46890.201553] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46890.275908] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46895.214894] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46900.221967] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46905.228164] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46910.232653] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46915.239127] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46920.245455] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46925.251694] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46930.258261] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2069 bytes=135593984 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46935.265828] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2330 bytes=152698880 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46940.271222] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2591 bytes=169803776 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46945.276546] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2852 bytes=186908672 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46945.811994] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[46946.560911] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46946.561276] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46946.564317] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46946.564876] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46946.565392] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46946.633835] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46946.633838] elgato_gchd 1-2:1.0: component output now 0
[46951.567528] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46956.587166] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=221 bytes=14483456 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46961.609139] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=336 bytes=22020096 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46961.810265] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[46962.529827] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46962.530092] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46962.533632] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46962.534242] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46962.534795] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46962.586302] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46962.586306] elgato_gchd 1-2:1.0: component output now 0
[46967.554674] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=141 bytes=9240576 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46968.951487] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[46969.817221] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46969.817540] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46969.818872] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46969.819398] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46969.820014] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46969.890373] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46969.890378] elgato_gchd 1-2:1.0: component output now 0
[46974.822082] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46975.989352] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[46976.854351] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46976.854677] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46976.856214] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46976.857080] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46976.858127] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46976.927716] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46976.927719] elgato_gchd 1-2:1.0: component output now 0
[46981.939782] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=32 bytes=2097152 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46982.825249] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[46984.341640] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46984.342006] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46984.344088] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46984.345942] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46984.346427] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46984.415433] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46984.415437] elgato_gchd 1-2:1.0: component output now 0
[46987.455254] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[46988.455800] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[46988.456302] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[46988.457600] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[46988.458219] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[46988.461224] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[46988.528477] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[46988.528479] elgato_gchd 1-2:1.0: component output now 0
[46993.461192] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[46998.481483] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=221 bytes=14483456 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47003.503750] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=336 bytes=22020096 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47007.308477] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xa03f
[47008.133292] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[47008.175158] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[47008.539795] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=449 bytes=29425664 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47008.789095] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xa03d
[47008.789103] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1920x1080 fps=60/1 interlaced=1 signal_present=1
[47008.789106] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1920x1080 fps=60/1 interlaced=1
[47008.789114] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1920x1080 fps=60/1 interlaced=1
[47010.019352] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[47010.046772] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[47010.047117] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[47010.048977] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[47010.049531] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1920x1080 fps=60/1 interlaced=1
[47010.050142] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[47010.169507] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[47015.063154] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=103 bytes=6750208 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47020.084741] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=218 bytes=14286848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47025.107920] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=333 bytes=21823488 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47030.131798] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=448 bytes=29360128 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47035.153156] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=563 bytes=36896768 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47040.173131] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=678 bytes=44433408 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47041.426031] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[47042.247130] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[47042.271038] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[47043.114845] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[47043.114857] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[47043.114860] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[47043.114868] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[47044.255637] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[47044.280304] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[47044.280705] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[47044.283560] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[47044.284191] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[47044.284860] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[47044.353177] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[47049.286616] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47051.403985] elgato_gchd 1-2:1.0: encoder restart: output 0 -> 0, settings changed
[47052.165410] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[47052.165769] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[47052.168133] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[47052.172011] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[47052.172745] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[47052.239113] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[47052.239118] elgato_gchd 1-2:1.0: component output now 0
[47057.181025] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[47062.206154] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=493 bytes=32309248 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=22

=== summary (T-109, fe84e4c TASK: T-109 run 1 to Findings (test error at the frame rate; window and short help texts done); comments emptied)
PASS | step 1 install (driver, settings programs, OBS plugin) | driver 0.6.0
PASS | step 1 install (driver, settings programs, OBS plugin) | source detected: 720 lines
PASS | step 2 the control | control h_264_level_3_1 (bool, default 0)
PASS | step 2 the control | no allow_50_60_fps any more
PASS | step 2 the control | active with 720p
PASS | step 2 the control | frame rate reported with level 3.1: the source's (60)
PASS | step 2 the control | level 3.1 on: H.264 level 31 in the stream
PASS | step 2 the control | level 3.1 off: H.264 level 40 in the stream
PASS | step 3 settings files and profiles of 0.5 (Allow 50/60 fps, inverse) | allow_5060=0 of a 0.5 settings file loads as level 3.1 on
PASS | step 3 settings files and profiles of 0.5 (Allow 50/60 fps, inverse) | the settings file now has level31=0
PASS | step 3 settings files and profiles of 0.5 (Allow 50/60 fps, inverse) | a 0.5 profile with allow_50_60_fps=0 loads as level 3.1 on
PASS | step 3 settings files and profiles of 0.5 (Allow 50/60 fps, inverse) | a new profile holds h_264_level_3_1=1
PASS | step 4 inactive where it has no effect | source detected: 1080 lines
PASS | step 4 inactive where it has no effect | inactive with 1080i
PASS | step 4 inactive where it has no effect | source detected: 720 lines
PASS | step 4 inactive where it has no effect | active again with 720p
PASS | step 5 settings window | Every setting's name has a small help icon, and resting the mouse on it shows a help text? -- I don't think the help icon looks nice with all of them unaligned with each other. I think the floating help is enough. Maybe if it can be done not only over the name but over the element the user interacts with (slider, drop-down menu, etc).
PASS | step 5 settings window | The help texts are short and clear ('H.264 Level 3.1': playable on older devices)?
PASS | step 5 settings window | the window switched the control on
PASS | step 5 settings window | source detected: 1080 lines
PASS | step 5 settings window | 'H.264 Level 3.1' is hidden in the window with 1080i?
PASS | step 5 settings window | source detected: 720 lines
PASS | step 5 settings window | the window switched the control off
PASS | step 6 text menu | The text menu shows 'H.264 Level 3.1' with a help text in its menu?
PASS | step 7 OBS | Every property has OBS's help icon and resting the mouse on it shows a help text, 'H.264 Level 3.1' too?
PASS | step 7 OBS | OBS switched the control on
PASS | step 7 OBS | 'H.264 Level 3.1' is hidden in the properties with 1080i?
PASS | step 7 OBS | OBS switched the control off
