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

## Hardware test (maintainer)

T-109 (the PS3 on component at 720p and 1080i; OBS):

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-109.sh > tests/T-109.sh
bash gchd-test.sh T-109 --branch feat/level31
```

Paste the summary (and the log when something fails).

## Maintainer comments

Issues:
- This test doesn't show an output window so I can't switch output modes on the PS3.
- The example help text you showed me is quite long and technical. I'm sure you can reduce it to it's essentials: "sets h264 level to 3.1 for playback on old devices". Not that exact text, but make it brief and not a technical paragraph with multiple explanations.

gchd-test T-109 20261130-010354 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-109-20261130-010354.log
== build
$ git fetch -q origin
$ git checkout -q feat/level31
$ git pull -q --ff-only
commit: b555c9c TASK/TODO: T-109 H.264 Level 3.1 and help for every setting
commit: b555c9c TASK/TODO: T-109 H.264 Level 3.1 and help for every setting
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
   - This kernel never originally had a module by this name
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
PROMPT: Connect the PS3 to component, set it to 720p. Unplug the Elgato and plug it in again; wait 5 s.
$ v4l2-ctl -d /dev/video0 -i 1
Video input set to 1 (Component: Camera, no signal)
--- dmesg step 1
[45674.221454] usbcore: deregistering interface driver elgato_gchd
[45683.486217] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[45683.486239] usbcore: registered new interface driver elgato_gchd
[45690.975708] usb 1-2: USB disconnect, device number 41
[45695.342885] usb 1-2: new high-speed USB device number 42 using xhci_hcd
[45695.753358] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[45695.753379] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[45695.753385] usb 1-2: Product: GameCapture HD
[45695.753390] usb 1-2: Manufacturer: Elgato
[45695.753394] usb 1-2: SerialNumber: 04107F1267
[45695.759438] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[45695.761190] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[45696.646714] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0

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
                  video_bitrate 0x009909cf (int)    : min=32000 max=40000000 step=1000 default=11250000 value=11250000 flags=volatile, execute-on-write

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
	Frames per second: 30.000 (30/1)
	Read buffers     : 2
[FAIL] frame rate reported with level 3.1: the source's (60) (expected /Frames per second: (60|59\.9)/, got: Streaming Parameters Video Capture: 	Capabilities     : timeperframe 	Frames per second: 30.000 (30/1) 	Read buffers     : 2)
$ v4l2-ctl -d /dev/video0 -v width=1920,height=1080,pixelformat=MPEG
$ level /tmp/t109-on.ts
31
[PASS] level 3.1 on: H.264 level 31 in the stream
$ v4l2-ctl -d /dev/video0 -c h_264_level_3_1=0
$ level /tmp/t109-off.ts
40
[PASS] level 3.1 off: H.264 level 40 in the stream
--- dmesg step 2
[45699.736101] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[45699.933587] elgato_gchd 1-2:1.0: transcoder defaults loaded
[45699.998785] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[45700.013258] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[45700.013261] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[45700.013263] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[45700.013270] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[45700.805817] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[45701.309483] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[45701.309496] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[45701.309524] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[45701.309539] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[45702.479451] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[45702.499878] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[45702.500191] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[45702.501961] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[45702.502583] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[45702.503181] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[45702.572748] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[45702.887615] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[45707.506350] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=106 bytes=6946816 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[45710.669471] elgato_gchd 1-2:1.0: gchd-diag detect component: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[45710.669476] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[45710.669478] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[45710.669482] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[45711.821869] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[45711.838941] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[45711.839170] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[45711.840563] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[45711.841158] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[45711.841670] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[45711.911692] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[45716.857927] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0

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
[45721.547931] usbcore: deregistering interface driver elgato_gchd
[45721.577105] elgato_gchd 1-2:1.0: hardware shutdown done (state 0x0001 before, 0x0012 now)
[45722.652757] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[45722.652789] usbcore: registered new interface driver elgato_gchd

=== step 4: inactive where it has no effect
