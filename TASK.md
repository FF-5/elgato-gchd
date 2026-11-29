# TASK T-108 — Component: compliance, signal lost while capturing

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** in progress, branch `fix/component-signal` (0.5.21)
- **From:** T-102 component deep run (suite 0.4.1, 2026-11-29): 92 PASS,
  3 FAIL (Allow 50/60 fps: a test error, fixed in suite 0.4.2; the two
  below). T-102 continues on `feat/test-suite` once this is merged.
- **T-107** (stop hang): parked, see TODO "Later" (its TASK.md is in the
  history of `feat/stop-diag`).

## Why

- v4l2-compliance on component: two G/S_CTRL failures (bitrate value
  outside its range).
- The green component cable pulled while capturing: nothing detected,
  the stream went on with the last picture frozen. Maintainer: the
  picture should be black while the cable is out.

## Goal

1. v4l2-compliance on component: 0 failures.
2. A cable pulled while capturing (component; HDMI the same where the
   stream goes on): "input N: signal lost" logged, a black picture while
   it is out, the picture back by itself ("signal detected") when it is
   put back, at 60 and 50 Hz.

## Done so far

- 0.5.20: the bitrate control's range after `VIDIOC_S_DV_TIMINGS` (the
  compliance failures); the HD poll's "no signal" logged as "signal
  lost"; the polled values logged (debug).
- 0.5.21: no signal recognized by the field rate (`0x9C:66/65`); black
  picture by the colour conversion while it is gone, the capture going
  on; the picture settings back with the same mode.

## Findings

- T-108 run 1 (0.5.20, 2026-11-29): compliance 0 failures (PASS). The
  three pulls (green at 720p60, all three cables at 720p60, green at
  576p): no "signal lost", the last picture frozen (FAIL), the picture
  back by itself (PASS). The polled values: `0x9C:68/67` kept the last
  mode's value the whole time (BF58, A6B7); `0x9C:66/65` read B4A8 or
  B459 exactly while the cable was out, BA95 (720p) / BB75 (576p) with
  the signal. In the component deep run's detections 66/65 is BA95 in
  every 60 Hz mode (480i ... 1080p) and BB75 in every 50 Hz mode: the
  field rate, as on HDMI. The driver only took AD4D (the value during
  the detection) as no signal. Data flowed all the time (the front end
  keeps sending the last picture).

## Hardware test (maintainer)

T-108 again (0.5.21; the same steps):

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-108.sh > tests/T-108.sh
bash gchd-test.sh T-108 --branch fix/component-signal
```

Paste the summary (and the log if something fails).

## Maintainer comments

gchd-test T-108 20261129-214023 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-108-20261129-214023.log
== build
$ git fetch -q origin
$ git checkout -q fix/component-signal
$ git pull -q --ff-only
commit: 11b98f8 TASK: T-108 (component compliance, signal lost while capturing), run 1 transferred to Findings; comments emptied
commit: 11b98f8 TASK: T-108 (component compliance, signal lost while capturing), run 1 transferred to Findings; comments emptied
build rc=0 warnings=0

=== step 1: install
$ sudo rmmod elgato_gchd
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.5.21[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.5.21/build/elgato_gchd.ko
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

PROMPT: Connect the 60 Hz (NTSC) source to the component input and set it to 720p (or 1080i). Unplug the Elgato and plug it in again; wait 5 s.
$ v4l2-ctl -d /dev/video0 -i 1
Video input set to 1 (Component: Camera, no signal)
$ v4l2-ctl -d /dev/video0 -v width=1920,height=1080,pixelformat=MPEG
PROMPT: The window 'Elgato component' should show the source (check it does). The window closes when you press Enter.
--- dmesg step 1
[33459.301372] usbcore: deregistering interface driver elgato_gchd
[33459.334495] elgato_gchd 1-2:1.0: hardware shutdown done (state 0x0001 before, 0x0012 now)
[33468.582051] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[33468.582075] usbcore: registered new interface driver elgato_gchd
[33476.239375] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[33476.371623] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[33476.527915] elgato_gchd 1-2:1.0: transcoder defaults loaded
[33476.606977] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[33476.640924] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb74 raw6867=0xa6b7
[33476.640954] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[33476.640962] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[33476.640967] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[33477.452143] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[33478.595704] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33478.610739] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33478.610959] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33478.612103] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33478.612742] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[33478.613377] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33478.696630] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33478.985639] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[33483.633875] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[33488.633891] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33493.636839] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33498.637360] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[33502.475635] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[33503.241824] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[33503.242226] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[33503.677100] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=742 bytes=48627712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=31
[33504.148555] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59
[33504.148560] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[33504.148564] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33504.148575] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[33505.290053] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33505.312993] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33505.313314] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33505.314365] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33505.314931] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[33505.315476] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33505.385669] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33510.330479] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[33515.335199] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[33520.342139] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[33525.348089] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=9

=== step 2: v4l2-compliance on component
$ sh -c v4l2-compliance -d /dev/video0 > /tmp/gchd-compliance.txt 2>&1
v4l2-compliance 1.26.1, 64 bits, 64-bit time_t

Compliance test for elgato-gchd device /dev/video0:

Driver Info:
	Driver name      : elgato-gchd
	Card type        : Elgato Game Capture HD
	Bus info         : usb-0000:00:0c.0-2
	Driver version   : 6.8.12
	Capabilities     : 0x85200001
		Video Capture
		Read/Write
		Streaming
		Extended Pix Format
		Device Capabilities
	Device Caps      : 0x05200001
		Video Capture
		Read/Write
		Streaming
		Extended Pix Format

Required ioctls:
	test VIDIOC_QUERYCAP: OK
	test invalid ioctls: OK

Allow for multiple opens:
	test second /dev/video0 open: OK
	test VIDIOC_QUERYCAP: OK
	test VIDIOC_G/S_PRIORITY: OK
	test for unlimited opens: OK

Debug ioctls:
	test VIDIOC_DBG_G/S_REGISTER: OK (Not Supported)
	test VIDIOC_LOG_STATUS: OK (Not Supported)

Input ioctls:
	test VIDIOC_G/S_TUNER/ENUM_FREQ_BANDS: OK (Not Supported)
	test VIDIOC_G/S_FREQUENCY: OK (Not Supported)
	test VIDIOC_S_HW_FREQ_SEEK: OK (Not Supported)
	test VIDIOC_ENUMAUDIO: OK (Not Supported)
	test VIDIOC_G/S/ENUMINPUT: OK
	test VIDIOC_G/S_AUDIO: OK (Not Supported)
	Inputs: 4 Audio Inputs: 0 Tuners: 0

Output ioctls:
	test VIDIOC_G/S_MODULATOR: OK (Not Supported)
	test VIDIOC_G/S_FREQUENCY: OK (Not Supported)
	test VIDIOC_ENUMAUDOUT: OK (Not Supported)
	test VIDIOC_G/S/ENUMOUTPUT: OK (Not Supported)
	test VIDIOC_G/S_AUDOUT: OK (Not Supported)
	Outputs: 0 Audio Outputs: 0 Modulators: 0

Input/Output configuration ioctls:
	test VIDIOC_ENUM/G/S/QUERY_STD: OK
	test VIDIOC_ENUM/G/S/QUERY_DV_TIMINGS: OK
	test VIDIOC_DV_TIMINGS_CAP: OK
	test VIDIOC_G/S_EDID: OK (Not Supported)

Control ioctls (Input 0):
	test VIDIOC_QUERY_EXT_CTRL/QUERYMENU: OK
	test VIDIOC_QUERYCTRL: OK
	test VIDIOC_G/S_CTRL: OK
	test VIDIOC_G/S/TRY_EXT_CTRLS: OK
	test VIDIOC_(UN)SUBSCRIBE_EVENT/DQEVENT: OK
	test VIDIOC_G/S_JPEGCOMP: OK (Not Supported)
	Standard Controls: 10 Private Controls: 4

Format ioctls (Input 0):
	test VIDIOC_ENUM_FMT/FRAMESIZES/FRAMEINTERVALS: OK
	test VIDIOC_G/S_PARM: OK
	test VIDIOC_G_FBUF: OK (Not Supported)
	test VIDIOC_G_FMT: OK
	test VIDIOC_TRY_FMT: OK
	test VIDIOC_S_FMT: OK
	test VIDIOC_G_SLICED_VBI_CAP: OK (Not Supported)
	test Cropping: OK (Not Supported)
	test Composing: OK (Not Supported)
	test Scaling: OK (Not Supported)

Codec ioctls (Input 0):
	test VIDIOC_(TRY_)ENCODER_CMD: OK (Not Supported)
	test VIDIOC_G_ENC_INDEX: OK (Not Supported)
	test VIDIOC_(TRY_)DECODER_CMD: OK (Not Supported)

Buffer ioctls (Input 0):
		warn: v4l2-test-buffers.cpp(693): VIDIOC_CREATE_BUFS not supported
	test VIDIOC_REQBUFS/CREATE_BUFS/QUERYBUF: OK
	test CREATE_BUFS maximum buffers: OK
	test VIDIOC_EXPBUF: OK (Not Supported)
	test Requests: OK (Not Supported)

Control ioctls (Input 1):
	test VIDIOC_QUERY_EXT_CTRL/QUERYMENU: OK
	test VIDIOC_QUERYCTRL: OK
	test VIDIOC_G/S_CTRL: OK
	test VIDIOC_G/S/TRY_EXT_CTRLS: OK
	test VIDIOC_(UN)SUBSCRIBE_EVENT/DQEVENT: OK
	test VIDIOC_G/S_JPEGCOMP: OK (Not Supported)
	Standard Controls: 10 Private Controls: 4

Format ioctls (Input 1):
	test VIDIOC_ENUM_FMT/FRAMESIZES/FRAMEINTERVALS: OK
	test VIDIOC_G/S_PARM: OK
	test VIDIOC_G_FBUF: OK (Not Supported)
	test VIDIOC_G_FMT: OK
	test VIDIOC_TRY_FMT: OK
	test VIDIOC_S_FMT: OK
	test VIDIOC_G_SLICED_VBI_CAP: OK (Not Supported)
	test Cropping: OK (Not Supported)
	test Composing: OK (Not Supported)
	test Scaling: OK (Not Supported)

Codec ioctls (Input 1):
	test VIDIOC_(TRY_)ENCODER_CMD: OK (Not Supported)
	test VIDIOC_G_ENC_INDEX: OK (Not Supported)
	test VIDIOC_(TRY_)DECODER_CMD: OK (Not Supported)

Buffer ioctls (Input 1):
		warn: v4l2-test-buffers.cpp(693): VIDIOC_CREATE_BUFS not supported
	test VIDIOC_REQBUFS/CREATE_BUFS/QUERYBUF: OK
	test CREATE_BUFS maximum buffers: OK
	test VIDIOC_EXPBUF: OK (Not Supported)
	test Requests: OK (Not Supported)

Control ioctls (Input 2):
	test VIDIOC_QUERY_EXT_CTRL/QUERYMENU: OK
	test VIDIOC_QUERYCTRL: OK
	test VIDIOC_G/S_CTRL: OK
	test VIDIOC_G/S/TRY_EXT_CTRLS: OK
	test VIDIOC_(UN)SUBSCRIBE_EVENT/DQEVENT: OK
	test VIDIOC_G/S_JPEGCOMP: OK (Not Supported)
	Standard Controls: 10 Private Controls: 4

Format ioctls (Input 2):
	test VIDIOC_ENUM_FMT/FRAMESIZES/FRAMEINTERVALS: OK
	test VIDIOC_G/S_PARM: OK
	test VIDIOC_G_FBUF: OK (Not Supported)
	test VIDIOC_G_FMT: OK
	test VIDIOC_TRY_FMT: OK
	test VIDIOC_S_FMT: OK
	test VIDIOC_G_SLICED_VBI_CAP: OK (Not Supported)
	test Cropping: OK (Not Supported)
	test Composing: OK (Not Supported)
	test Scaling: OK (Not Supported)

Codec ioctls (Input 2):
	test VIDIOC_(TRY_)ENCODER_CMD: OK (Not Supported)
	test VIDIOC_G_ENC_INDEX: OK (Not Supported)
	test VIDIOC_(TRY_)DECODER_CMD: OK (Not Supported)

Buffer ioctls (Input 2):
		warn: v4l2-test-buffers.cpp(693): VIDIOC_CREATE_BUFS not supported
	test VIDIOC_REQBUFS/CREATE_BUFS/QUERYBUF: OK
	test CREATE_BUFS maximum buffers: OK
	test VIDIOC_EXPBUF: OK (Not Supported)
	test Requests: OK (Not Supported)

Control ioctls (Input 3):
	test VIDIOC_QUERY_EXT_CTRL/QUERYMENU: OK
	test VIDIOC_QUERYCTRL: OK
	test VIDIOC_G/S_CTRL: OK
	test VIDIOC_G/S/TRY_EXT_CTRLS: OK
	test VIDIOC_(UN)SUBSCRIBE_EVENT/DQEVENT: OK
	test VIDIOC_G/S_JPEGCOMP: OK (Not Supported)
	Standard Controls: 10 Private Controls: 4

Format ioctls (Input 3):
	test VIDIOC_ENUM_FMT/FRAMESIZES/FRAMEINTERVALS: OK
	test VIDIOC_G/S_PARM: OK
	test VIDIOC_G_FBUF: OK (Not Supported)
	test VIDIOC_G_FMT: OK
	test VIDIOC_TRY_FMT: OK
	test VIDIOC_S_FMT: OK
	test VIDIOC_G_SLICED_VBI_CAP: OK (Not Supported)
	test Cropping: OK (Not Supported)
	test Composing: OK (Not Supported)
	test Scaling: OK (Not Supported)

Codec ioctls (Input 3):
	test VIDIOC_(TRY_)ENCODER_CMD: OK (Not Supported)
	test VIDIOC_G_ENC_INDEX: OK (Not Supported)
	test VIDIOC_(TRY_)DECODER_CMD: OK (Not Supported)

Buffer ioctls (Input 3):
		warn: v4l2-test-buffers.cpp(693): VIDIOC_CREATE_BUFS not supported
	test VIDIOC_REQBUFS/CREATE_BUFS/QUERYBUF: OK
	test CREATE_BUFS maximum buffers: OK
	test VIDIOC_EXPBUF: OK (Not Supported)
	test Requests: OK (Not Supported)

Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
$ grep -E ^Total /tmp/gchd-compliance.txt
Total for elgato-gchd device /dev/video0: 115, Succeeded: 115, Failed: 0, Warnings: 4
[PASS] v4l2-compliance: 0 failures
--- dmesg step 2
[33529.109339] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=1 streaming=0
[33529.110369] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[33529.110381] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[33529.111787] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33529.111802] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[33529.112661] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[33529.112667] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[33529.113460] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[33529.113484] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=1 streaming=0
[33529.234226] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[33529.292535] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33529.292693] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=1 streaming=0
[33529.302660] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[33529.302664] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[33529.302667] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33529.302669] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[33530.435641] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33530.455148] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33530.455371] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33530.457089] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33530.457643] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[33530.458297] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33530.527701] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33532.212835] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[33532.212871] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[33532.214778] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33532.214795] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[33532.215487] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[33532.215506] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[33532.216052] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[33532.216086] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[33532.216574] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[33532.216591] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[33532.217119] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33532.217135] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[33532.217537] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[33532.217553] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[33532.217961] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[33532.217983] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[33532.218281] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[33532.218321] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[33532.218849] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33532.218893] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[33532.219315] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[33532.219328] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[33532.219706] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[33532.219717] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[33532.219971] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[33532.219975] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[33532.220648] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33532.220666] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[33532.221123] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[33532.221138] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[33532.221660] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[33532.221676] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[33532.222066] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[33532.222098] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[33532.222466] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33532.222477] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[33532.222805] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[33532.222815] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[33532.223327] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[33532.223343] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[33532.223794] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[33532.225874] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[33532.241611] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba95 samples6463=1 avg6463=0xb041 rgb=0
[33532.241891] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33532.243533] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[33532.251381] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb2b2 raw6867=0xb2b2
[33532.251629] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[33532.252898] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[33532.634430] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[33532.636956] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=1 streaming=0
[33532.670114] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[33532.827648] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[33532.848955] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[33532.849039] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=1 streaming=0
[33532.849050] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=1 streaming=0

=== step 3: green cable pulled while capturing (60 Hz)
PROMPT: The window 'Elgato component' shows the 60 Hz source. Pull the green (Y) component cable, wait 5 s, put it back, and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd
[33533.010632] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=90099 comm=read_thread
[33533.025794] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59
[33533.025800] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[33533.025803] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33533.025805] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[33533.025922] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[33534.179711] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33534.194831] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33534.195090] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[33534.195228] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33534.196383] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33534.197016] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[33534.197622] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33534.197787] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[33534.198127] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[33534.200810] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[33534.201522] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.201807] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.202097] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.202416] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.202708] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.203022] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.203351] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.203688] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.204027] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.204308] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.204587] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.204888] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.205190] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.205485] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.205771] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.206097] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.233063] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33534.267066] elgato_gchd 1-2:1.0: START poll=200 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[33534.267489] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33534.586490] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[33534.605621] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[33534.625765] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[33534.645150] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[33534.663753] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[33539.212051] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33543.434360] elgato_gchd 1-2:1.0: component poll: raw6665=0xb493 raw6867=0xbf59
[33544.208485] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33544.220935] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33549.224411] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[33554.229406] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33554.835250] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[33554.835261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33559.236398] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[33564.242208] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=3
[PASS] signal lost logged
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[33533.010632] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=90099 comm=read_thread [33533.025794] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59 [33533.025800] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [33533.025803] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [33533.025805] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [33533.025922] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [33534.179711] elgato_gchd 1-2:1.0: capture setup: input configuration completed [33534.194831] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [33534.195090] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [33534.195228] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [33534.196383] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [33534.197016] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [33534.197622] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e [33534.197787] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [33534.198127] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [33534.200810] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [33534.201522] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.201807] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.202097] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.202416] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.202708] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.203022] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.203351] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.203688] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.204027] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.204308] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.204587] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.204888] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.205190] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.205485] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.205771] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.206097] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.233063] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33534.267066] elgato_gchd 1-2:1.0: START poll=200 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [33534.267489] elgato_gchd 1-2:1.0: gchd-diag START transition completed [33534.586490] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [33534.605621] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [33534.625765] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [33534.645150] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [33534.663753] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [33539.212051] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [33543.434360] elgato_gchd 1-2:1.0: component poll: raw6665=0xb493 raw6867=0xbf59 [33544.208485] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back [33544.220935] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [33549.224411] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5 [33554.229406] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [33554.835250] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [33554.835261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [33559.236398] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6 [33564.242208] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=3 
[PASS] source found again after the loss
--- polled timing values while capturing
[33533.025803] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33543.434360] elgato_gchd 1-2:1.0: component poll: raw6665=0xb493 raw6867=0xbf59
[33544.208485] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33554.835250] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[33554.835261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[FAIL] While the cable was out, the window showed a black picture (not the last picture frozen)? -- Only briefly before the picture came back there was a brief black picture.
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 3
[33533.025794] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59
[33533.025800] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[33533.025803] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33533.025805] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[33534.179711] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33534.194831] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33534.195228] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33534.196383] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33534.197016] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[33534.197622] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33534.267489] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33539.212051] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33543.434360] elgato_gchd 1-2:1.0: component poll: raw6665=0xb493 raw6867=0xbf59
[33544.208485] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33544.220935] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33549.224411] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[33554.229406] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33554.835250] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[33554.835261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33559.236398] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[33564.242208] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=3
[WARN] dmesg: elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back

=== step 4: all three video cables pulled while capturing (60 Hz)
PROMPT: The window 'Elgato component' shows the 60 Hz source. Pull all three video cables (green, blue, red; leave the audio), wait 5 s, put it back, and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd
[33602.644754] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=90193 comm=read_thread
[33602.655776] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[33602.655780] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[33602.655782] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33602.655784] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[33602.655894] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[33603.745076] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33603.760442] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33603.760584] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[33603.760957] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33603.762246] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33603.763029] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[33603.763999] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33603.764157] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[33603.764408] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[33603.766528] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[33603.767465] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.767838] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.768197] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.768558] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.768940] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.769455] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.769862] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.770243] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.770627] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.771073] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.771449] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.771834] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.772226] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.772604] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.773043] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.773459] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.800769] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.827679] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33603.832657] elgato_gchd 1-2:1.0: START poll=219 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[33603.833084] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33604.153324] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[33604.172865] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[33604.191724] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[33604.211928] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[33604.230557] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[33608.778687] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33613.783930] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33616.716643] elgato_gchd 1-2:1.0: component poll: raw6665=0xb483 raw6867=0xbf59
[33617.484220] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33618.790639] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[33623.796553] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33628.803522] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[33633.809859] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[33635.275541] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[33635.275548] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33638.816235] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[33643.822451] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2069 bytes=135593984 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[PASS] signal lost logged
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[33602.644754] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=90193 comm=read_thread [33602.655776] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58 [33602.655780] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [33602.655782] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [33602.655784] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [33602.655894] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [33603.745076] elgato_gchd 1-2:1.0: capture setup: input configuration completed [33603.760442] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [33603.760584] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [33603.760957] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [33603.762246] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [33603.763029] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [33603.763999] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e [33603.764157] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [33603.764408] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [33603.766528] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [33603.767465] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.767838] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.768197] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.768558] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.768940] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.769455] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.769862] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.770243] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.770627] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.771073] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.771449] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.771834] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.772226] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.772604] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.773043] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.773459] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.800769] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.827679] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33603.832657] elgato_gchd 1-2:1.0: START poll=219 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [33603.833084] elgato_gchd 1-2:1.0: gchd-diag START transition completed [33604.153324] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [33604.172865] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [33604.191724] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [33604.211928] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [33604.230557] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [33608.778687] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [33613.783930] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [33616.716643] elgato_gchd 1-2:1.0: component poll: raw6665=0xb483 raw6867=0xbf59 [33617.484220] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back [33618.790639] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5 [33623.796553] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [33628.803522] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6 [33633.809859] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6 [33635.275541] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [33635.275548] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [33638.816235] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5 [33643.822451] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2069 bytes=135593984 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5 
[PASS] source found again after the loss
--- polled timing values while capturing
[33602.655782] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33616.716643] elgato_gchd 1-2:1.0: component poll: raw6665=0xb483 raw6867=0xbf59
[33617.484220] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33635.275541] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[33635.275548] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[FAIL] While the cable was out, the window showed a black picture (not the last picture frozen)? -- Same as before, only briefly before the picture came back.
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 4
[33602.655776] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[33602.655780] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[33602.655782] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33602.655784] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[33603.745076] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33603.760442] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33603.760957] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33603.762246] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33603.763029] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[33603.763999] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33603.833084] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33608.778687] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33613.783930] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33616.716643] elgato_gchd 1-2:1.0: component poll: raw6665=0xb483 raw6867=0xbf59
[33617.484220] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33618.790639] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[33623.796553] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[33628.803522] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[33633.809859] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[33635.275541] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[33635.275548] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[33638.816235] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[33643.822451] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2069 bytes=135593984 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[WARN] dmesg: elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back

=== step 5: green cable pulled while capturing (50 Hz)
PROMPT: Connect the 50 Hz (PAL) source to the component input, set it to 576p, and wait until the window 'Elgato component' shows it. The window closes when you press Enter.
PROMPT: The window 'Elgato component' shows the 50 Hz source. Pull the green (Y) component cable, wait 5 s, put it back, and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd
[33733.490415] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=90343 comm=read_thread
[33733.504908] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb75 raw6867=0xa6b7
[33733.504913] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[33733.504915] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[33733.504917] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[33733.505044] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[33734.614622] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33734.630845] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33734.630979] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[33734.631089] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33734.632298] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33734.632825] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[33734.634039] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33734.634179] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[33734.634483] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[33734.636858] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[33734.637681] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.638023] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.638358] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.638685] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.639409] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.639732] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.640051] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.640365] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.640853] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.641192] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.641490] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.641832] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.642149] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.642453] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.642925] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.643259] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.672006] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.707816] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[33734.716396] elgato_gchd 1-2:1.0: START poll=227 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[33734.717054] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33735.043793] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[33735.077878] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[33735.110758] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[33735.145311] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[33735.178645] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[33739.651046] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[33743.120863] elgato_gchd 1-2:1.0: component poll: raw6665=0xb49d raw6867=0xa6b7
[33743.952622] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33744.650714] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33749.650897] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33754.442545] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[33754.442557] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[33754.681939] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=594 bytes=38928384 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33759.683238] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=745 bytes=48824320 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33764.684722] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=896 bytes=58720256 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[PASS] signal lost logged
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[33733.490415] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=90343 comm=read_thread [33733.504908] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb75 raw6867=0xa6b7 [33733.504913] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 [33733.504915] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 [33733.504917] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 [33733.505044] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [33734.614622] elgato_gchd 1-2:1.0: capture setup: input configuration completed [33734.630845] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [33734.630979] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [33734.631089] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [33734.632298] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [33734.632825] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 [33734.634039] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e [33734.634179] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [33734.634483] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [33734.636858] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [33734.637681] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.638023] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.638358] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.638685] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.639409] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.639732] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.640051] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.640365] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.640853] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.641192] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.641490] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.641832] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.642149] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.642453] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.642925] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.643259] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.672006] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.707816] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [33734.716396] elgato_gchd 1-2:1.0: START poll=227 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [33734.717054] elgato_gchd 1-2:1.0: gchd-diag START transition completed [33735.043793] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [33735.077878] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [33735.110758] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [33735.145311] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [33735.178645] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [33739.651046] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36 [33743.120863] elgato_gchd 1-2:1.0: component poll: raw6665=0xb49d raw6867=0xa6b7 [33743.952622] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back [33744.650714] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35 [33749.650897] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35 [33754.442545] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7 [33754.442557] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 [33754.681939] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=594 bytes=38928384 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35 [33759.683238] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=745 bytes=48824320 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35 [33764.684722] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=896 bytes=58720256 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35 
[PASS] source found again after the loss
--- polled timing values while capturing
[33733.504915] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[33743.120863] elgato_gchd 1-2:1.0: component poll: raw6665=0xb49d raw6867=0xa6b7
[33743.952622] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33754.442545] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[33754.442557] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[FAIL] While the cable was out, the window showed a black picture (not the last picture frozen)? -- Same behavior as before.
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 5
[33733.504908] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb75 raw6867=0xa6b7
[33733.504913] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[33733.504915] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[33733.504917] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[33734.614622] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[33734.630845] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[33734.631089] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[33734.632298] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[33734.632825] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[33734.634039] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0x031e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0x031e hw_state=0x031e hw_enable=0x020e
[33734.717054] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[33739.651046] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[33743.120863] elgato_gchd 1-2:1.0: component poll: raw6665=0xb49d raw6867=0xa6b7
[33743.952622] elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
[33744.650714] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33749.650897] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33754.442545] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[33754.442557] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[33754.681939] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=594 bytes=38928384 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33759.683238] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=745 bytes=48824320 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[33764.684722] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=896 bytes=58720256 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[WARN] dmesg: elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back

=== summary (T-108, 11b98f8 TASK: T-108 (component compliance, signal lost while capturing), run 1 transferred to Findings; comments emptied)
PASS | step 2 v4l2-compliance on component | v4l2-compliance: 0 failures
PASS | step 3 green cable pulled while capturing (60 Hz) | signal lost logged
PASS | step 3 green cable pulled while capturing (60 Hz) | source found again after the loss
FAIL | step 3 green cable pulled while capturing (60 Hz) | While the cable was out, the window showed a black picture (not the last picture frozen)? -- Only briefly before the picture came back there was a brief black picture.
PASS | step 3 green cable pulled while capturing (60 Hz) | The picture came back by itself after the cable was put back?
WARN | step 3 green cable pulled while capturing (60 Hz) | dmesg: elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
PASS | step 4 all three video cables pulled while capturing (60 Hz) | signal lost logged
PASS | step 4 all three video cables pulled while capturing (60 Hz) | source found again after the loss
FAIL | step 4 all three video cables pulled while capturing (60 Hz) | While the cable was out, the window showed a black picture (not the last picture frozen)? -- Same as before, only briefly before the picture came back.
PASS | step 4 all three video cables pulled while capturing (60 Hz) | The picture came back by itself after the cable was put back?
WARN | step 4 all three video cables pulled while capturing (60 Hz) | dmesg: elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
PASS | step 5 green cable pulled while capturing (50 Hz) | signal lost logged
PASS | step 5 green cable pulled while capturing (50 Hz) | source found again after the loss
FAIL | step 5 green cable pulled while capturing (50 Hz) | While the cable was out, the window showed a black picture (not the last picture frozen)? -- Same behavior as before.
PASS | step 5 green cable pulled while capturing (50 Hz) | The picture came back by itself after the cable was put back?
WARN | step 5 green cable pulled while capturing (50 Hz) | dmesg: elgato_gchd 1-2:1.0: input 1: signal lost; black picture until it is back
