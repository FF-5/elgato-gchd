# TASK T-108 — Component: compliance, signal lost while capturing

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** in progress, branch `fix/component-signal` (0.5.23)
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
2. A cable pulled while capturing (component): "input N: signal lost"
   logged, the input reporting no signal while it is out, a black
   picture in OBS (a plain viewer keeps its last picture: no data
   comes), the picture back by itself ("signal detected") when it is
   put back, at 60 and 50 Hz.

## Done so far

- 0.5.20: the bitrate control's range after `VIDIOC_S_DV_TIMINGS` (the
  compliance failures); the HD poll's "no signal" logged as "signal
  lost"; the polled values logged (debug).
- 0.5.21: no signal recognized by the field rate (`0x9C:66/65`); black
  picture by the colour conversion while it is gone, the capture going
  on; the picture settings back with the same mode.
- 0.5.22: the black colour conversion removed (no effect, see run 2);
  detection, log lines and `V4L2_CID_DV_RX_POWER_PRESENT` 0 kept.
- 0.5.23 (from R18): no signal from the signal flags `0x9C:2B/2A` (not
  F8/FA) as the Windows software; then stop and detect again (start when
  the source is back), the input reporting no signal meanwhile, so the
  OBS source shows its black picture.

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

- T-108 run 2 (0.5.21, 2026-11-29): compliance 0 failures; all three
  pulls: "input 1: signal lost; black picture until it is back" 1.5 s
  after the pull, "signal detected" at the first poll after the cable
  was back (PASS). The picture stayed frozen the whole time (10 s at
  720p60), only a brief black picture just before it came back (FAIL).
  So the colour conversion acts on the new frames from the source only;
  the device repeats its stored last picture after it, and the first
  frames after the cable was back went through the black matrix until
  the poll restored it. The black has to come from a later stage (the
  device's own "no signal" output or the encoder): not in any recording.
  The dmesg WARN lines were the runner flagging "signal lost" (expected
  here; fixed in the test file).

- R18 (maintainer, 2026-11-29, 720p60, green cable pulled three times):
  the Windows preview shows the software's own "no signal" screen, never
  the last picture. Windows polls `0x9C:2B/2A` (F8/FA with a source,
  B2/B2 from the pull; F8/FA in every mode of every other component
  recording), at the first B2 writes the back-end neutral block, stops
  (STOP, NULL), and at F8/FA configures and starts again (about 1.6 s
  later). `66/65` and `68/67` do not change in its poll. Analysis on
  `traces` (component analysis, signal lost while capturing).

## Hardware test (maintainer)

T-108, third run (0.5.23): each pull in two prompts (out, back), the
input's no-signal status checked while out; at the end one pull with OBS
(its Elgato source on component, 576p) to look at the black picture:

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-108.sh > tests/T-108.sh
bash gchd-test.sh T-108 --branch fix/component-signal
```

The test's own window keeps its last picture while the cable is out
(no data comes; a plain viewer cannot show anything else). Paste the
summary (and the log if something fails).

## Maintainer comments

gchd-test T-108 20261129-222944 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-108-20261129-222944.log
== build
$ git fetch -q origin
$ git checkout -q fix/component-signal
$ git pull -q --ff-only
commit: 448f2a4 TASK: R18 to Findings (Windows: signal flags 2B/2A, stop, own no-signal screen); T-108 third run
commit: 448f2a4 TASK: R18 to Findings (Windows: signal flags 2B/2A, stop, own no-signal screen); T-108 third run
build rc=0 warnings=0

=== step 1: install
$ sudo rmmod elgato_gchd
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.5.23[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.5.23/build/elgato_gchd.ko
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
[36424.574923] usbcore: deregistering interface driver elgato_gchd
[36433.760881] usbcore: registered new interface driver elgato_gchd
[36440.723554] usb 1-2: new high-speed USB device number 32 using xhci_hcd
[36441.123915] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[36441.123936] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[36441.123943] usb 1-2: Product: GameCapture HD
[36441.123948] usb 1-2: Manufacturer: Elgato
[36441.123951] usb 1-2: SerialNumber: 04107F1267
[36441.130109] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[36441.133524] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[36448.319247] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[36448.459468] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[36448.571856] elgato_gchd 1-2:1.0: transcoder defaults loaded
[36448.640480] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[36448.655940] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba9a raw6867=0xbf58
[36448.655943] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36448.655946] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36448.655948] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36449.442480] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[36449.899813] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59
[36449.899829] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36449.899837] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36449.899843] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36450.972802] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36450.988293] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36450.988516] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36450.989394] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36450.990074] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36450.990549] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36451.060766] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36451.352633] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf59
[36455.988538] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=241 bytes=15794176 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=3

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
[36461.959063] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=1 streaming=0
[36461.960261] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[36461.960275] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[36461.961108] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36461.961116] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[36461.961583] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[36461.961603] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[36462.064679] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[36462.117453] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[36462.117476] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=1 streaming=0
[36462.117890] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36462.117900] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=1 streaming=0
[36462.118197] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[36462.118254] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[36462.133920] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba95 samples6463=1 avg6463=0xb041 rgb=0
[36462.134232] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36462.134356] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[36462.143458] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb2b2 raw6867=0xb2b2
[36462.143655] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[36462.143665] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[36462.143868] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[36462.143881] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[36462.144235] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[36462.144286] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[36462.160200] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba95 samples6463=1 avg6463=0xb041 rgb=0
[36462.160430] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36462.160446] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[36462.160680] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[36462.160700] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[36462.160925] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[36462.160933] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[36462.161282] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[36462.161310] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[36462.161530] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36462.161571] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[36462.161888] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[36462.161905] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[36462.162242] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[36462.162297] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[36462.328325] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[36462.328718] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[36462.343369] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba95 samples6463=1 avg6463=0xb041 rgb=0
[36462.343656] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36462.343680] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[36462.344194] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[36462.344207] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[36462.344565] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[36462.344580] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[36462.344903] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[36462.345130] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[36462.361354] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba95 samples6463=1 avg6463=0xb041 rgb=0
[36462.361569] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36462.361588] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[36462.362035] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[36462.362046] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[36462.362877] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[36462.362914] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[36462.384557] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[36462.526945] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[36462.528894] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[36462.542099] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba95 samples6463=1 avg6463=0xb041 rgb=0
[36462.542323] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36462.544475] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[36462.552249] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb2b2 raw6867=0xb2b2
[36462.552484] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[36462.554300] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[36462.881263] elgato_gchd 1-2:1.0: back-end status 0xf2 while polling; retrigger
[36462.945628] elgato_gchd 1-2:1.0: gchd-diag detect composite: raw_status=0xe6 masked_mode=0x6
[36462.947625] elgato_gchd 1-2:1.0: analog format status 0xee not locked yet
[36462.947823] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[36462.949943] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=1 streaming=0
[36463.051845] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[36463.101748] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[36463.101827] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=1 streaming=0
[36463.101834] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=1 streaming=0
[36463.112874] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59
[36463.112878] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36463.112881] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36463.112882] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36464.229658] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36464.248290] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36464.248535] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36464.250178] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36464.251038] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36464.252292] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36464.321387] elgato_gchd 1-2:1.0: gchd-diag START transition completed

=== step 3: green cable pulled while capturing (60 Hz)
PROMPT: The window 'Elgato component' shows the 60 Hz source. Pull the green (Y) component cable now and leave it out (the window keeps its last picture).
$ sh -c sudo dmesg | grep elgato_gchd
[36466.184858] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93170 comm=read_thread
[36466.199628] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[36466.199634] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36466.199637] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36466.199640] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36466.199768] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[36467.324648] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36467.343838] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36467.343964] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[36467.344090] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36467.346069] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36467.346584] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36467.347211] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36467.347362] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[36467.347691] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36467.349898] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36467.351404] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.352493] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.353009] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.353640] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.354141] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.354627] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.355554] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.356294] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.356847] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.357411] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.358197] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.358664] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.359142] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.359614] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.360307] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.360773] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.392592] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36467.416130] elgato_gchd 1-2:1.0: START poll=164 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36467.416858] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36467.735084] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[36467.755019] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[36467.775184] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[36467.794658] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[36467.813065] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[36472.360982] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[36473.558224] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb490 raw6867=0xbf59
[36474.386907] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36474.387579] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
[36474.387857] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36474.394128] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36474.969608] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
[36474.970245] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36475.137858] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb490 raw6867=0xbf59
[36475.137864] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36475.137867] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36475.137870] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36477.720611] elgato_gchd 1-2:1.0: back-end status 0x62 after 159 polls
[36478.739853] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2
[36478.829939] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36478.846009] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36478.846131] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[36478.846237] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36478.847866] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36478.848678] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36478.849445] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36478.849587] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[36478.849852] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36478.850351] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.851228] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.851626] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.852013] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36478.853143] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.853548] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.853955] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.854851] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.855217] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.855595] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.855936] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.856477] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.856858] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.857265] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.857721] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.858155] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.858565] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.858909] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.859421] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.859777] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.887276] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.916912] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36478.918269] elgato_gchd 1-2:1.0: START poll=204 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36478.918694] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36479.211688] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[36479.237090] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[36479.256243] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[36479.276521] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[36479.295786] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[36479.315083] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[36483.862670] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36488.867992] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36493.874913] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36494.168611] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4a8 raw6867=0xbf59
[36494.993507] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36494.993739] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
[36494.993989] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36495.006426] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36495.598079] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
[36495.599032] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36495.763741] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59
[36495.763748] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36495.763751] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36495.763753] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36498.215436] elgato_gchd 1-2:1.0: back-end status 0x62 after 191 polls
[36499.237933] elgato_gchd 1-2:1.0: back-end status 0x62 after 128 polls
[36499.237953] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36499.802442] elgato_gchd 1-2:1.0: back-end status 0x62 after 67 polls
[PASS] signal lost logged
$ v4l2-ctl -d /dev/video0 --list-inputs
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
	Status      : 0x00000000 (ok)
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
[FAIL] input reports no signal (expected /no signal/, got: ioctl: VIDIOC_ENUMINPUT 	Input       : 0 	Name        : HDMI 	Type        : 0x00000002 (Camera) 	Audioset    : 0x00000000 	Tuner       : 0x00000000 	Standard   )
PROMPT: Put the cable back and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[36466.184858] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93170 comm=read_thread [36466.199628] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58 [36466.199634] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36466.199637] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36466.199640] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36466.199768] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36467.324648] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36467.343838] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36467.343964] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36467.344090] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36467.346069] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36467.346584] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36467.347211] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36467.347362] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36467.347691] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36467.349898] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36467.351404] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.352493] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.353009] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.353640] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.354141] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.354627] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.355554] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.356294] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.356847] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.357411] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.358197] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.358664] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.359142] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.359614] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.360307] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.360773] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.392592] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36467.416130] elgato_gchd 1-2:1.0: START poll=164 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36467.416858] elgato_gchd 1-2:1.0: gchd-diag START transition completed [36467.735084] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [36467.755019] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [36467.775184] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [36467.794658] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [36467.813065] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [36472.360982] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [36473.558224] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb490 raw6867=0xbf59 [36474.386907] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again [36474.387579] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 [36474.387857] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36474.394128] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011 [36474.969608] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 [36474.970245] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36475.137858] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb490 raw6867=0xbf59 [36475.137864] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36475.137867] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36475.137870] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36477.720611] elgato_gchd 1-2:1.0: back-end status 0x62 after 159 polls [36478.739853] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2 [36478.829939] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36478.846009] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36478.846131] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36478.846237] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36478.847866] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36478.848678] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36478.849445] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36478.849587] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36478.849852] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36478.850351] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.851228] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.851626] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.852013] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36478.853143] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.853548] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.853955] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.854851] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.855217] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.855595] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.855936] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.856477] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.856858] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.857265] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.857721] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.858155] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.858565] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.858909] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.859421] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.859777] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.887276] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.916912] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36478.918269] elgato_gchd 1-2:1.0: START poll=204 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36478.918694] elgato_gchd 1-2:1.0: gchd-diag START transition completed [36479.211688] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58 [36479.237090] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [36479.256243] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [36479.276521] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [36479.295786] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [36479.315083] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [36483.862670] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36488.867992] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36493.874913] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36494.168611] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4a8 raw6867=0xbf59 [36494.993507] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again [36494.993739] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 [36494.993989] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36495.006426] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011 [36495.598079] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 [36495.599032] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36495.763741] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59 [36495.763748] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36495.763751] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36495.763753] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36498.215436] elgato_gchd 1-2:1.0: back-end status 0x62 after 191 polls [36499.237933] elgato_gchd 1-2:1.0: back-end status 0x62 after 128 polls [36499.237953] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36499.802442] elgato_gchd 1-2:1.0: back-end status 0x62 after 67 polls [36501.327808] elgato_gchd 1-2:1.0: back-end status 0x62 after 195 polls [36501.330976] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93208 comm=v4l2-ctl [36502.356475] elgato_gchd 1-2:1.0: back-end status 0x62 after 143 polls [36502.356481] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36502.358167] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36502.373826] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36502.373944] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36502.374300] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36502.375604] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36502.376402] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36502.376910] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36502.377229] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36502.377655] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36502.378196] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.378507] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.378812] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.379366] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.379666] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36502.380603] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.380906] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.381412] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.381698] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.382138] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.382451] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.382766] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.383383] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.383682] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.383968] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.384316] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.384624] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.384903] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.385206] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.385499] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.385778] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.418293] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.451609] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.488866] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.524130] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.558009] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.592598] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.628824] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.661876] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.693476] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.727886] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.757420] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.791664] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.822151] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.856925] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.889648] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.921557] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.950839] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36502.981148] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36503.014272] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36503.043351] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36503.043746] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36503.043750] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36503.074921] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36504.159421] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59 [36504.159434] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36504.159440] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36504.159445] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36506.618941] elgato_gchd 1-2:1.0: back-end status 0x62 after 213 polls [36507.640410] elgato_gchd 1-2:1.0: back-end status 0x62 after 143 polls [36507.640416] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36508.201973] elgato_gchd 1-2:1.0: back-end status 0x62 after 67 polls [36509.726320] elgato_gchd 1-2:1.0: back-end status 0x62 after 216 polls [36510.747992] elgato_gchd 1-2:1.0: back-end status 0x62 after 138 polls [36510.747999] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36510.749780] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36510.766853] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36510.767412] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36510.767869] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36510.769782] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36510.770389] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36510.771087] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36510.771244] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36510.771565] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36510.772265] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.772574] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.772885] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.773438] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.773739] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.774100] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.774444] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.774759] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.775146] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.775465] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.775752] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.776250] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.776559] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.776856] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.777313] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.777604] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.803449] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.833046] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.862231] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.891527] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.926217] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.959623] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36510.991715] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.021670] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.059599] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.091914] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.122932] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.160801] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.197677] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.232471] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.261947] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.290958] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.326624] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.363521] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.397494] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36511.429459] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36511.429824] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36511.429828] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36511.461168] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36512.551241] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59 [36512.551258] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36512.551266] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36512.551272] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36514.995880] elgato_gchd 1-2:1.0: back-end status 0x62 after 171 polls [36516.018335] elgato_gchd 1-2:1.0: back-end status 0x62 after 148 polls [36516.018343] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36516.582117] elgato_gchd 1-2:1.0: back-end status 0x62 after 66 polls [36518.114225] elgato_gchd 1-2:1.0: back-end status 0x62 after 209 polls [36519.134887] elgato_gchd 1-2:1.0: back-end status 0x62 after 112 polls [36519.134892] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36519.136196] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36519.152208] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36519.152326] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36519.152431] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36519.154755] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36519.155297] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36519.156110] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36519.156298] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36519.156681] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36519.157223] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.157558] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.157834] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.158111] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.158432] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.158730] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.159009] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.159301] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.159580] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.159863] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.160187] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.160503] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.160809] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.161120] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.161439] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.161733] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.186266] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.219343] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.253112] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.284817] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.324372] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.364490] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.396904] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.431390] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.463344] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.493736] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.522962] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.552518] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.581995] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.610543] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.639674] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.668281] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.699981] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.730229] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.759567] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36519.787511] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36519.787885] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36519.787888] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36519.817002] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36520.839869] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59 [36520.839874] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36520.839877] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36520.839879] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36523.266620] elgato_gchd 1-2:1.0: back-end status 0x62 after 175 polls [36523.348559] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36523.363921] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36523.364186] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36523.364303] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0002 [36523.365916] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36523.366622] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36523.367284] elgato_gchd 1-2:1.0: START before SCMD: state=0x0002 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36523.367412] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36523.367824] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36523.368677] elgato_gchd 1-2:1.0: gchd-diag START transition completed [36523.584125] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [36523.602232] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [36523.622336] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [36523.641584] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [36523.656903] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59 [36523.660920] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [36528.381474] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=251 bytes=16449536 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36533.387531] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=512 bytes=33554432 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36538.393596] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=773 bytes=50659328 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36543.399984] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1034 bytes=67764224 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36548.405770] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1295 bytes=84869120 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36553.414550] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1556 bytes=101974016 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36558.418100] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1817 bytes=119078912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36563.424323] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2078 bytes=136183808 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 [36568.434297] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2339 bytes=153288704 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
--- signal flags and timing values while capturing
[36466.199637] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36473.558224] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb490 raw6867=0xbf59
[36474.386907] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36475.137867] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36479.211688] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[36494.168611] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4a8 raw6867=0xbf59
[36494.993507] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36495.763751] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36504.159440] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36512.551266] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36520.839877] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36523.656903] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 3
[36466.199628] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[36466.199634] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36466.199637] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36466.199640] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36467.324648] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36467.343838] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36467.344090] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36467.346069] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36467.346584] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36467.347211] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36467.416858] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36472.360982] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[36473.558224] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb490 raw6867=0xbf59
[36474.386907] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36474.394128] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36475.137858] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb490 raw6867=0xbf59
[36475.137864] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36475.137867] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36475.137870] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36477.720611] elgato_gchd 1-2:1.0: back-end status 0x62 after 159 polls
[36478.739853] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2
[36478.829939] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36478.846009] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36478.846237] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36478.847866] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36478.848678] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36478.849445] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36478.918694] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36479.211688] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[36483.862670] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36488.867992] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36493.874913] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36494.168611] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4a8 raw6867=0xbf59
[36494.993507] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36495.006426] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36495.763741] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59
[36495.763748] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36495.763751] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36495.763753] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36498.215436] elgato_gchd 1-2:1.0: back-end status 0x62 after 191 polls
[36499.237933] elgato_gchd 1-2:1.0: back-end status 0x62 after 128 polls
[36499.237953] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36499.802442] elgato_gchd 1-2:1.0: back-end status 0x62 after 67 polls
[36501.327808] elgato_gchd 1-2:1.0: back-end status 0x62 after 195 polls
[36502.356475] elgato_gchd 1-2:1.0: back-end status 0x62 after 143 polls
[36502.356481] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36502.358167] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36502.373826] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36502.374300] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36502.375604] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36502.376402] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36502.376910] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36503.043351] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36503.043746] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36503.043750] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36504.159421] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59
[36504.159434] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36504.159440] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36504.159445] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36506.618941] elgato_gchd 1-2:1.0: back-end status 0x62 after 213 polls
[36507.640410] elgato_gchd 1-2:1.0: back-end status 0x62 after 143 polls
[36507.640416] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36508.201973] elgato_gchd 1-2:1.0: back-end status 0x62 after 67 polls
[36509.726320] elgato_gchd 1-2:1.0: back-end status 0x62 after 216 polls
[36510.747992] elgato_gchd 1-2:1.0: back-end status 0x62 after 138 polls
[36510.747999] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36510.749780] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36510.766853] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36510.767869] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36510.769782] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36510.770389] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36510.771087] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36511.429459] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36511.429824] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36511.429828] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36512.551241] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59
[36512.551258] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36512.551266] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36512.551272] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36514.995880] elgato_gchd 1-2:1.0: back-end status 0x62 after 171 polls
[36516.018335] elgato_gchd 1-2:1.0: back-end status 0x62 after 148 polls
[36516.018343] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36516.582117] elgato_gchd 1-2:1.0: back-end status 0x62 after 66 polls
[36518.114225] elgato_gchd 1-2:1.0: back-end status 0x62 after 209 polls
[36519.134887] elgato_gchd 1-2:1.0: back-end status 0x62 after 112 polls
[36519.134892] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36519.136196] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36519.152208] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36519.152431] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36519.154755] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36519.155297] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36519.156110] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36519.787511] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36519.787885] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36519.787888] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36520.839869] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4a8 raw6867=0xbf59
[36520.839874] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36520.839877] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36520.839879] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36523.266620] elgato_gchd 1-2:1.0: back-end status 0x62 after 175 polls
[36523.348559] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36523.363921] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36523.364303] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0002
[36523.365916] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36523.366622] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36523.367284] elgato_gchd 1-2:1.0: START before SCMD: state=0x0002 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36523.368677] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36523.656903] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba9a raw6867=0xbf59
[36528.381474] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=251 bytes=16449536 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36533.387531] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=512 bytes=33554432 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36538.393596] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=773 bytes=50659328 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36543.399984] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1034 bytes=67764224 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36548.405770] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1295 bytes=84869120 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36553.414550] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1556 bytes=101974016 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36558.418100] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1817 bytes=119078912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36563.424323] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2078 bytes=136183808 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36568.434297] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2339 bytes=153288704 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[WARN] dmesg: elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a

=== step 4: all three video cables pulled while capturing (60 Hz)
PROMPT: The window 'Elgato component' shows the 60 Hz source. Pull all three video cables (green, blue, red; leave the audio) now and leave it out (the window keeps its last picture).
$ sh -c sudo dmesg | grep elgato_gchd
[36656.609666] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93286 comm=read_thread
[36656.623435] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[36656.623440] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36656.623443] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36656.623446] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36656.623579] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[36657.815272] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36657.831258] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36657.831369] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[36657.831470] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36657.833555] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36657.834244] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36657.834988] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36657.835145] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[36657.835427] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36657.837297] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36657.838205] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.838567] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.838955] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.839327] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.839699] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.840258] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.840710] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.841109] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.841499] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.841870] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.842273] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.842673] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.843048] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.843439] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.843825] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.844253] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.871491] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.902884] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36657.903528] elgato_gchd 1-2:1.0: START poll=202 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36657.904057] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36658.222746] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[36658.242068] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[36658.262139] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[36658.281986] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[36658.300310] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[36662.848195] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[36667.854056] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[36669.083148] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4ad raw6867=0xbf58
[36669.911119] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36669.911428] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
[36669.911770] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36669.925443] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36670.492445] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
[36670.492992] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36670.746879] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36670.746885] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36670.746888] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36670.746890] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36673.281849] elgato_gchd 1-2:1.0: back-end status 0x62 after 221 polls
[36674.302150] elgato_gchd 1-2:1.0: back-end status 0x62 after 118 polls
[36674.302155] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36674.866196] elgato_gchd 1-2:1.0: back-end status 0x62 after 72 polls
[36676.392321] elgato_gchd 1-2:1.0: back-end status 0x62 after 165 polls
[36677.414142] elgato_gchd 1-2:1.0: back-end status 0x62 after 103 polls
[36677.414153] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36677.415737] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36677.437009] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36677.437148] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[36677.437345] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36677.438633] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36677.439144] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36677.439765] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36677.439904] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[36677.440278] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36677.441051] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.441488] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.441877] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.442256] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.442642] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.443022] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36677.443923] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.444345] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.445035] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.445399] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.445794] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.446161] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.446532] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.446928] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.447316] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.447766] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.448188] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.448778] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.449371] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.449904] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.450399] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.450817] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.483053] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.514207] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.550532] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.581949] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.617547] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.648517] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.680302] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.716316] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.748039] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.783826] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.821115] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.853684] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.885065] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.917104] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.949357] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36677.981734] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36678.012490] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36678.043846] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36678.077389] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36678.108537] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36678.108925] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36678.108930] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36678.141599] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection
[36679.213235] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36679.213252] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36679.213261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36679.213268] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[PASS] signal lost logged
$ v4l2-ctl -d /dev/video0 --list-inputs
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
	Status      : 0x00000000 (ok)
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
[FAIL] input reports no signal (expected /no signal/, got: ioctl: VIDIOC_ENUMINPUT 	Input       : 0 	Name        : HDMI 	Type        : 0x00000002 (Camera) 	Audioset    : 0x00000000 	Tuner       : 0x00000000 	Standard   )
PROMPT: Put the cable back and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[36656.609666] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93286 comm=read_thread [36656.623435] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58 [36656.623440] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36656.623443] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36656.623446] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36656.623579] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36657.815272] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36657.831258] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36657.831369] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36657.831470] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36657.833555] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36657.834244] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36657.834988] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36657.835145] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36657.835427] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36657.837297] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36657.838205] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.838567] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.838955] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.839327] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.839699] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.840258] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.840710] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.841109] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.841499] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.841870] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.842273] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.842673] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.843048] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.843439] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.843825] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.844253] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.871491] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.902884] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36657.903528] elgato_gchd 1-2:1.0: START poll=202 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36657.904057] elgato_gchd 1-2:1.0: gchd-diag START transition completed [36658.222746] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [36658.242068] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [36658.262139] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [36658.281986] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [36658.300310] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [36662.848195] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [36667.854056] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [36669.083148] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4ad raw6867=0xbf58 [36669.911119] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again [36669.911428] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 [36669.911770] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36669.925443] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011 [36670.492445] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 [36670.492992] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36670.746879] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58 [36670.746885] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36670.746888] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36670.746890] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36673.281849] elgato_gchd 1-2:1.0: back-end status 0x62 after 221 polls [36674.302150] elgato_gchd 1-2:1.0: back-end status 0x62 after 118 polls [36674.302155] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36674.866196] elgato_gchd 1-2:1.0: back-end status 0x62 after 72 polls [36676.392321] elgato_gchd 1-2:1.0: back-end status 0x62 after 165 polls [36677.414142] elgato_gchd 1-2:1.0: back-end status 0x62 after 103 polls [36677.414153] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36677.415737] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36677.437009] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36677.437148] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36677.437345] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36677.438633] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36677.439144] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36677.439765] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36677.439904] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36677.440278] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36677.441051] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.441488] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.441877] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.442256] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.442642] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.443022] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36677.443923] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.444345] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.445035] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.445399] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.445794] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.446161] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.446532] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.446928] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.447316] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.447766] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.448188] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.448778] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.449371] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.449904] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.450399] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.450817] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.483053] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.514207] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.550532] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.581949] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.617547] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.648517] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.680302] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.716316] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.748039] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.783826] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.821115] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.853684] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.885065] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.917104] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.949357] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36677.981734] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36678.012490] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36678.043846] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36678.077389] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36678.108537] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36678.108925] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36678.108930] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36678.141599] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36679.213235] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58 [36679.213252] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36679.213261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36679.213268] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36681.575500] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93323 comm=v4l2-ctl [36681.689494] elgato_gchd 1-2:1.0: back-end status 0x62 after 215 polls [36682.710463] elgato_gchd 1-2:1.0: back-end status 0x62 after 145 polls [36682.710469] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36683.269662] elgato_gchd 1-2:1.0: back-end status 0x62 after 68 polls [36684.789953] elgato_gchd 1-2:1.0: back-end status 0x62 after 211 polls [36685.807922] elgato_gchd 1-2:1.0: back-end status 0x62 after 129 polls [36685.807976] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36685.810339] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36685.832528] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36685.832661] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36685.832927] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36685.834205] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36685.834828] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36685.835276] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36685.835487] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36685.835729] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36685.836126] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.836453] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.836771] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.837076] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.837360] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.837669] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.837998] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.838309] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.838600] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.838894] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.839196] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.839485] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.839757] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.840031] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.840334] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.840654] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.864876] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.894046] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.922984] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.951607] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36685.980993] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.009624] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.038570] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.067711] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.096941] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.125376] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.153629] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.181805] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.210188] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.239385] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.270586] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.300846] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.333864] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.366547] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.401723] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36686.430499] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36686.430879] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36686.430884] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36686.458609] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36687.521906] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58 [36687.521928] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36687.521937] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36687.521944] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36689.929973] elgato_gchd 1-2:1.0: back-end status 0x62 after 222 polls [36690.950950] elgato_gchd 1-2:1.0: back-end status 0x62 after 114 polls [36690.950965] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36691.522975] elgato_gchd 1-2:1.0: back-end status 0x62 after 61 polls [36693.047077] elgato_gchd 1-2:1.0: back-end status 0x62 after 211 polls [36694.069012] elgato_gchd 1-2:1.0: back-end status 0x62 after 133 polls [36694.069019] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36694.070361] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36694.085367] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36694.085499] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36694.085605] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36694.086873] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36694.087707] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36694.088313] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36694.088425] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36694.088785] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36694.089214] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.089490] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.089767] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.090060] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.090341] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.090655] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.090972] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.091270] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.091573] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.091877] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.092183] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.092494] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.092795] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.093118] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.093393] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.093675] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.117959] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.146088] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.173556] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.204394] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.234857] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.263372] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.291469] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.324541] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.353732] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.382415] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.410452] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.438532] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.467105] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.495581] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.523614] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.551444] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.579780] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.608384] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.638063] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36694.665969] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36694.666334] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36694.666337] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36694.697638] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36695.784451] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58 [36695.784475] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36695.784483] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36695.784489] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36698.278303] elgato_gchd 1-2:1.0: back-end status 0x62 after 207 polls [36699.301723] elgato_gchd 1-2:1.0: back-end status 0x62 after 149 polls [36699.301729] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36699.865664] elgato_gchd 1-2:1.0: back-end status 0x62 after 73 polls [36701.388045] elgato_gchd 1-2:1.0: back-end status 0x62 after 216 polls [36702.411797] elgato_gchd 1-2:1.0: back-end status 0x62 after 105 polls [36702.411810] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36702.417380] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36702.436644] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36702.436759] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36702.436876] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36702.438959] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36702.439611] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36702.440359] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36702.440487] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36702.440764] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36702.441190] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.441491] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.441798] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.442114] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.442417] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.442712] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.443022] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.443334] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.443654] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.444303] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.444833] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.445188] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.445529] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.445886] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.446241] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.446585] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.474326] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.504291] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.536553] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.566652] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.596745] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.626376] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.659902] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.694984] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.727965] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.758057] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.795651] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.827550] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.859330] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.889034] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.918451] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.948906] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36702.979458] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36703.010189] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36703.038368] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36703.065891] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36703.066271] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36703.066274] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36703.093401] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36704.151811] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58 [36704.151824] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36704.151831] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36704.151836] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36706.642507] elgato_gchd 1-2:1.0: back-end status 0x62 after 169 polls [36707.663176] elgato_gchd 1-2:1.0: back-end status 0x62 after 126 polls [36707.663190] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36708.221885] elgato_gchd 1-2:1.0: back-end status 0x62 after 70 polls [36709.747870] elgato_gchd 1-2:1.0: back-end status 0x62 after 186 polls [36710.765923] elgato_gchd 1-2:1.0: back-end status 0x62 after 141 polls [36710.765929] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36710.767497] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36710.790248] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36710.790456] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36710.790591] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36710.792373] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36710.793070] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36710.793722] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36710.793872] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36710.794198] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36710.795027] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.795504] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.795931] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.796312] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.796797] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.797168] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.797512] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.797847] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.798161] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.798454] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.799191] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.799523] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.799831] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.800164] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.800459] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.800758] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.829346] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.868725] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.906244] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.940476] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36710.973302] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.004619] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.042206] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.076916] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.110060] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.140600] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.169827] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.198973] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.228957] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.258949] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.287255] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.318775] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.350975] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.384057] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.414058] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36711.443868] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36711.444261] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36711.444266] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36711.473229] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36712.532639] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58 [36712.532646] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36712.532649] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36712.532651] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36714.978731] elgato_gchd 1-2:1.0: back-end status 0x62 after 214 polls [36716.002604] elgato_gchd 1-2:1.0: back-end status 0x62 after 141 polls [36716.002612] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36716.562103] elgato_gchd 1-2:1.0: back-end status 0x62 after 63 polls [36718.087743] elgato_gchd 1-2:1.0: back-end status 0x62 after 210 polls [36719.109784] elgato_gchd 1-2:1.0: back-end status 0x62 after 129 polls [36719.109790] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36719.111437] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36719.128469] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36719.128584] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36719.128686] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36719.130588] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36719.131204] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36719.131976] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36719.132222] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36719.132770] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36719.133872] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.134270] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.134589] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.135138] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.135625] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.136046] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.136484] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.136854] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.137289] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.137662] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.138065] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.138469] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.138827] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.139243] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.139627] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.139997] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.166842] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.195998] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.229289] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.261799] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.295674] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.330944] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.362115] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.392543] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.424478] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.457340] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.489114] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.520115] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.559913] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.600244] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.635615] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.670803] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.704790] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.738442] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.768395] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36719.800625] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36719.801068] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36719.801072] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36719.833414] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36720.933796] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58 [36720.933817] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36720.933829] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36720.933839] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36723.450978] elgato_gchd 1-2:1.0: back-end status 0x62 after 182 polls [36724.470992] elgato_gchd 1-2:1.0: back-end status 0x62 after 139 polls [36724.471000] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36725.031391] elgato_gchd 1-2:1.0: back-end status 0x62 after 72 polls [36726.554398] elgato_gchd 1-2:1.0: back-end status 0x62 after 194 polls [36727.595388] elgato_gchd 1-2:1.0: back-end status 0x62 after 112 polls [36727.595400] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36727.599669] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36727.620089] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36727.620216] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36727.620327] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36727.621751] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36727.622639] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36727.623894] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36727.624038] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36727.624364] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36727.624822] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.625148] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.625471] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.625801] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.626134] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.626470] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.626782] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.627098] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.627417] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.627786] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.628126] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.628467] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.628793] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.629121] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.629425] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.629744] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.660188] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.690224] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.723192] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.755950] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.785394] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.818191] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.853466] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.883506] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.913335] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.944346] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36727.974553] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.005626] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.037671] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.069603] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.100159] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.130137] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.161563] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.191234] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.220488] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36728.250274] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36728.250673] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36728.250677] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36728.279767] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36729.367359] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58 [36729.367374] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [36729.367381] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [36729.367385] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [36731.864155] elgato_gchd 1-2:1.0: back-end status 0x62 after 184 polls [36732.910507] elgato_gchd 1-2:1.0: back-end status 0x62 after 106 polls [36732.910526] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36733.480975] elgato_gchd 1-2:1.0: back-end status 0x62 after 71 polls [36734.546192] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36734.564958] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36734.565091] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36734.565192] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0002 [36734.566916] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36734.567422] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [36734.568047] elgato_gchd 1-2:1.0: START before SCMD: state=0x0002 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36734.568205] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36734.568521] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36734.569772] elgato_gchd 1-2:1.0: gchd-diag START transition completed [36734.817978] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [36734.838314] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [36734.853900] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58 [36734.856103] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [36734.875742] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [36734.894986] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [36739.577757] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=249 bytes=16318464 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
--- signal flags and timing values while capturing
[36656.623443] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36669.083148] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4ad raw6867=0xbf58
[36669.911119] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36670.746888] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36679.213261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36687.521937] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36695.784483] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36704.151831] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36712.532649] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36720.933829] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36729.367381] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36734.853900] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 4
[36656.623435] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[36656.623440] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36656.623443] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36656.623446] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36657.815272] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36657.831258] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36657.831470] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36657.833555] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36657.834244] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36657.834988] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36657.904057] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36662.848195] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[36667.854056] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[36669.083148] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4ad raw6867=0xbf58
[36669.911119] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36669.925443] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36670.746879] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36670.746885] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36670.746888] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36670.746890] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36673.281849] elgato_gchd 1-2:1.0: back-end status 0x62 after 221 polls
[36674.302150] elgato_gchd 1-2:1.0: back-end status 0x62 after 118 polls
[36674.302155] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36674.866196] elgato_gchd 1-2:1.0: back-end status 0x62 after 72 polls
[36676.392321] elgato_gchd 1-2:1.0: back-end status 0x62 after 165 polls
[36677.414142] elgato_gchd 1-2:1.0: back-end status 0x62 after 103 polls
[36677.414153] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36677.415737] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36677.437009] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36677.437345] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36677.438633] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36677.439144] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36677.439765] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36678.108537] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36678.108925] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36678.108930] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36679.213235] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36679.213252] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36679.213261] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36679.213268] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36681.689494] elgato_gchd 1-2:1.0: back-end status 0x62 after 215 polls
[36682.710463] elgato_gchd 1-2:1.0: back-end status 0x62 after 145 polls
[36682.710469] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36683.269662] elgato_gchd 1-2:1.0: back-end status 0x62 after 68 polls
[36684.789953] elgato_gchd 1-2:1.0: back-end status 0x62 after 211 polls
[36685.807922] elgato_gchd 1-2:1.0: back-end status 0x62 after 129 polls
[36685.807976] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36685.810339] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36685.832528] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36685.832927] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36685.834205] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36685.834828] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36685.835276] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36686.430499] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36686.430879] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36686.430884] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36687.521906] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36687.521928] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36687.521937] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36687.521944] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36689.929973] elgato_gchd 1-2:1.0: back-end status 0x62 after 222 polls
[36690.950950] elgato_gchd 1-2:1.0: back-end status 0x62 after 114 polls
[36690.950965] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36691.522975] elgato_gchd 1-2:1.0: back-end status 0x62 after 61 polls
[36693.047077] elgato_gchd 1-2:1.0: back-end status 0x62 after 211 polls
[36694.069012] elgato_gchd 1-2:1.0: back-end status 0x62 after 133 polls
[36694.069019] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36694.070361] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36694.085367] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36694.085605] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36694.086873] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36694.087707] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36694.088313] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36694.665969] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36694.666334] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36694.666337] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36695.784451] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36695.784475] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36695.784483] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36695.784489] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36698.278303] elgato_gchd 1-2:1.0: back-end status 0x62 after 207 polls
[36699.301723] elgato_gchd 1-2:1.0: back-end status 0x62 after 149 polls
[36699.301729] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36699.865664] elgato_gchd 1-2:1.0: back-end status 0x62 after 73 polls
[36701.388045] elgato_gchd 1-2:1.0: back-end status 0x62 after 216 polls
[36702.411797] elgato_gchd 1-2:1.0: back-end status 0x62 after 105 polls
[36702.411810] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36702.417380] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36702.436644] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36702.436876] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36702.438959] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36702.439611] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36702.440359] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36703.065891] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36703.066271] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36703.066274] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36704.151811] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36704.151824] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36704.151831] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36704.151836] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36706.642507] elgato_gchd 1-2:1.0: back-end status 0x62 after 169 polls
[36707.663176] elgato_gchd 1-2:1.0: back-end status 0x62 after 126 polls
[36707.663190] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36708.221885] elgato_gchd 1-2:1.0: back-end status 0x62 after 70 polls
[36709.747870] elgato_gchd 1-2:1.0: back-end status 0x62 after 186 polls
[36710.765923] elgato_gchd 1-2:1.0: back-end status 0x62 after 141 polls
[36710.765929] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36710.767497] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36710.790248] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36710.790591] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36710.792373] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36710.793070] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36710.793722] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36711.443868] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36711.444261] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36711.444266] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36712.532639] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36712.532646] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36712.532649] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36712.532651] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36714.978731] elgato_gchd 1-2:1.0: back-end status 0x62 after 214 polls
[36716.002604] elgato_gchd 1-2:1.0: back-end status 0x62 after 141 polls
[36716.002612] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36716.562103] elgato_gchd 1-2:1.0: back-end status 0x62 after 63 polls
[36718.087743] elgato_gchd 1-2:1.0: back-end status 0x62 after 210 polls
[36719.109784] elgato_gchd 1-2:1.0: back-end status 0x62 after 129 polls
[36719.109790] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36719.111437] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36719.128469] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36719.128686] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36719.130588] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36719.131204] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36719.131976] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36719.800625] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36719.801068] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36719.801072] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36720.933796] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36720.933817] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36720.933829] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36720.933839] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36723.450978] elgato_gchd 1-2:1.0: back-end status 0x62 after 182 polls
[36724.470992] elgato_gchd 1-2:1.0: back-end status 0x62 after 139 polls
[36724.471000] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36725.031391] elgato_gchd 1-2:1.0: back-end status 0x62 after 72 polls
[36726.554398] elgato_gchd 1-2:1.0: back-end status 0x62 after 194 polls
[36727.595388] elgato_gchd 1-2:1.0: back-end status 0x62 after 112 polls
[36727.595400] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36727.599669] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36727.620089] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36727.620327] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36727.621751] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36727.622639] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36727.623894] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36728.250274] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36728.250673] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36728.250677] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36729.367359] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4ad raw6867=0xbf58
[36729.367374] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[36729.367381] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[36729.367385] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[36731.864155] elgato_gchd 1-2:1.0: back-end status 0x62 after 184 polls
[36732.910507] elgato_gchd 1-2:1.0: back-end status 0x62 after 106 polls
[36732.910526] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36733.480975] elgato_gchd 1-2:1.0: back-end status 0x62 after 71 polls
[36734.546192] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36734.564958] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36734.565192] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0002
[36734.566916] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36734.567422] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[36734.568047] elgato_gchd 1-2:1.0: START before SCMD: state=0x0002 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36734.569772] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36734.853900] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xba95 raw6867=0xbf58
[36739.577757] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=249 bytes=16318464 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[WARN] dmesg: elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a

=== step 5: green cable pulled while capturing (50 Hz)
PROMPT: Connect the 50 Hz (PAL) source to the component input, set it to 576p, and wait until the window 'Elgato component' shows it. The window closes when you press Enter.
PROMPT: The window 'Elgato component' shows the 50 Hz source. Pull the green (Y) component cable now and leave it out (the window keeps its last picture).
$ sh -c sudo dmesg | grep elgato_gchd
[36806.695763] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93454 comm=read_thread
[36806.706100] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb75 raw6867=0xa6b4
[36806.706104] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36806.706106] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36806.706108] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36806.706220] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[36807.756364] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36807.772622] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36807.772743] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[36807.772849] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36807.774499] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36807.775398] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[36807.776132] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36807.776388] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[36807.776894] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36807.778722] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36807.779463] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.779764] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.780123] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.780441] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.780748] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.781042] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.781354] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.782136] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.782524] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.782837] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.783155] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.783459] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.783779] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.784097] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.784397] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.784695] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.813034] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.843070] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[36807.858185] elgato_gchd 1-2:1.0: START poll=248 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[36807.858610] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36808.184357] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[36808.219492] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[36808.252392] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[36808.287133] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[36808.319856] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[36812.793672] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[36814.796317] elgato_gchd 1-2:1.0: component poll: 2B=ba 2A=f2 raw6665=0xb4be raw6867=0xa6b7
[36815.632222] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4be raw6867=0xa6b7
[36815.632237] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36815.633664] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04
[36815.634233] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36815.640703] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36816.221625] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01
[36816.222142] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[36816.499030] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4be raw6867=0xa6b7
[36816.499038] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36816.499042] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36816.499044] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36819.051394] elgato_gchd 1-2:1.0: back-end status 0x62 after 210 polls
[36820.071185] elgato_gchd 1-2:1.0: back-end status 0x62 after 139 polls
[36820.071192] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36820.631097] elgato_gchd 1-2:1.0: back-end status 0x62 after 72 polls
[PASS] signal lost logged
$ v4l2-ctl -d /dev/video0 --list-inputs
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
	Status      : 0x00000000 (ok)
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
[FAIL] input reports no signal (expected /no signal/, got: ioctl: VIDIOC_ENUMINPUT 	Input       : 0 	Name        : HDMI 	Type        : 0x00000002 (Camera) 	Audioset    : 0x00000000 	Tuner       : 0x00000000 	Standard   )
PROMPT: Put the cable back and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[36806.695763] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93454 comm=read_thread [36806.706100] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb75 raw6867=0xa6b4 [36806.706104] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 [36806.706106] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 [36806.706108] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 [36806.706220] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36807.756364] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36807.772622] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36807.772743] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36807.772849] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36807.774499] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36807.775398] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 [36807.776132] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36807.776388] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36807.776894] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36807.778722] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36807.779463] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.779764] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.780123] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.780441] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.780748] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.781042] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.781354] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.782136] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.782524] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.782837] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.783155] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.783459] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.783779] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.784097] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.784397] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.784695] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.813034] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.843070] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36807.858185] elgato_gchd 1-2:1.0: START poll=248 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36807.858610] elgato_gchd 1-2:1.0: gchd-diag START transition completed [36808.184357] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [36808.219492] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [36808.252392] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [36808.287133] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [36808.319856] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [36812.793672] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36 [36814.796317] elgato_gchd 1-2:1.0: component poll: 2B=ba 2A=f2 raw6665=0xb4be raw6867=0xa6b7 [36815.632222] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4be raw6867=0xa6b7 [36815.632237] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again [36815.633664] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 04 [36815.634233] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36815.640703] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011 [36816.221625] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 01 [36816.222142] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36816.499030] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4be raw6867=0xa6b7 [36816.499038] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 [36816.499042] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 [36816.499044] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 [36819.051394] elgato_gchd 1-2:1.0: back-end status 0x62 after 210 polls [36820.071185] elgato_gchd 1-2:1.0: back-end status 0x62 after 139 polls [36820.071192] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36820.631097] elgato_gchd 1-2:1.0: back-end status 0x62 after 72 polls [36821.962656] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=93490 comm=v4l2-ctl [36822.149231] elgato_gchd 1-2:1.0: back-end status 0x62 after 191 polls [36823.166658] elgato_gchd 1-2:1.0: back-end status 0x62 after 142 polls [36823.166665] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36823.168434] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36823.184145] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36823.184261] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36823.184359] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36823.185514] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36823.186246] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 [36823.186846] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36823.187182] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36823.187456] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36823.187874] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.188179] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.188480] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.188765] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.189200] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.189485] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.189778] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.190085] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [36823.190886] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.191207] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.191512] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.192020] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.192318] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.192604] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.192920] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.193222] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.193547] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.193950] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.194270] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.194578] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.194902] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.195208] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.195512] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.195943] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.221292] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.250445] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.279739] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.309246] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.348204] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.378181] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.407999] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.437749] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.469341] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.497834] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.528007] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.558475] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.587164] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.615335] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.643704] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.671842] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.700440] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.729297] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.763437] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36823.794408] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36823.794788] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36823.794792] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36823.826374] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36824.946975] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4be raw6867=0xa6b7 [36824.946985] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 [36824.946991] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 [36824.946995] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 [36827.458055] elgato_gchd 1-2:1.0: back-end status 0x62 after 202 polls [36828.481100] elgato_gchd 1-2:1.0: back-end status 0x62 after 134 polls [36828.481107] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36829.044359] elgato_gchd 1-2:1.0: back-end status 0x62 after 77 polls [36830.565155] elgato_gchd 1-2:1.0: back-end status 0x62 after 217 polls [36831.584101] elgato_gchd 1-2:1.0: back-end status 0x62 after 147 polls [36831.584107] elgato_gchd 1-2:1.0: back-end not settled: status 0x62 [36831.585722] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36831.601489] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36831.601616] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36831.601738] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [36831.603321] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36831.604233] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 [36831.604797] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36831.605023] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36831.605355] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36831.605813] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.606283] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.606572] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.606988] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.607292] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.607597] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.608072] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.608378] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.608669] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.609134] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.609419] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.609702] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.610299] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.610601] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.611086] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.611453] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.637445] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.666536] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.697387] elgato_gchd 1-2:1.0: START poll=300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.726384] elgato_gchd 1-2:1.0: START poll=400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.756674] elgato_gchd 1-2:1.0: START poll=500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.786149] elgato_gchd 1-2:1.0: START poll=600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.815015] elgato_gchd 1-2:1.0: START poll=700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.844854] elgato_gchd 1-2:1.0: START poll=800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.874285] elgato_gchd 1-2:1.0: START poll=900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.903496] elgato_gchd 1-2:1.0: START poll=1000 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.933056] elgato_gchd 1-2:1.0: START poll=1100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.962102] elgato_gchd 1-2:1.0: START poll=1200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36831.990534] elgato_gchd 1-2:1.0: START poll=1300 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36832.019509] elgato_gchd 1-2:1.0: START poll=1400 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36832.049605] elgato_gchd 1-2:1.0: START poll=1500 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36832.079273] elgato_gchd 1-2:1.0: START poll=1600 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36832.110586] elgato_gchd 1-2:1.0: START poll=1700 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36832.141919] elgato_gchd 1-2:1.0: START poll=1800 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36832.172005] elgato_gchd 1-2:1.0: START poll=1900 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [36832.203695] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a [36832.204255] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36832.204259] elgato_gchd 1-2:1.0: capture start transition failed: -110 [36832.234205] elgato_gchd 1-2:1.0: capture start failed: -110; stopped, retrying detection [36833.322859] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4be raw6867=0xa6b7 [36833.322876] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 [36833.322885] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 [36833.322891] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 [36835.763729] elgato_gchd 1-2:1.0: back-end status 0x62 after 217 polls [36836.423792] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2 [36836.501125] elgato_gchd 1-2:1.0: capture setup: input configuration completed [36836.517416] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [36836.517539] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [36836.517640] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0002 [36836.518823] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [36836.519455] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 [36836.519929] elgato_gchd 1-2:1.0: START before SCMD: state=0x0002 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [36836.520052] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [36836.520282] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [36836.521096] elgato_gchd 1-2:1.0: gchd-diag START transition completed [36836.737132] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [36836.772203] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [36836.796263] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4 [36836.805507] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [36836.839280] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [36836.873934] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [36841.543614] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=146 bytes=9568256 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0 
[PASS] source found again after the loss
--- signal flags and timing values while capturing
[36806.706106] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36814.796317] elgato_gchd 1-2:1.0: component poll: 2B=ba 2A=f2 raw6665=0xb4be raw6867=0xa6b7
[36815.632222] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4be raw6867=0xa6b7
[36815.632237] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36816.499042] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36824.946991] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36833.322885] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36836.796263] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 5
[36806.706100] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb75 raw6867=0xa6b4
[36806.706104] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36806.706106] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36806.706108] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36807.756364] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36807.772622] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36807.772849] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36807.774499] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36807.775398] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[36807.776132] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36807.858610] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36812.793672] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[36814.796317] elgato_gchd 1-2:1.0: component poll: 2B=ba 2A=f2 raw6665=0xb4be raw6867=0xa6b7
[36815.632222] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4be raw6867=0xa6b7
[36815.632237] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36815.640703] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36816.499030] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4be raw6867=0xa6b7
[36816.499038] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36816.499042] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36816.499044] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36819.051394] elgato_gchd 1-2:1.0: back-end status 0x62 after 210 polls
[36820.071185] elgato_gchd 1-2:1.0: back-end status 0x62 after 139 polls
[36820.071192] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36820.631097] elgato_gchd 1-2:1.0: back-end status 0x62 after 72 polls
[36822.149231] elgato_gchd 1-2:1.0: back-end status 0x62 after 191 polls
[36823.166658] elgato_gchd 1-2:1.0: back-end status 0x62 after 142 polls
[36823.166665] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36823.168434] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36823.184145] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36823.184359] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36823.185514] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36823.186246] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[36823.186846] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36823.794408] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36823.794788] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36823.794792] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36824.946975] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4be raw6867=0xa6b7
[36824.946985] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36824.946991] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36824.946995] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36827.458055] elgato_gchd 1-2:1.0: back-end status 0x62 after 202 polls
[36828.481100] elgato_gchd 1-2:1.0: back-end status 0x62 after 134 polls
[36828.481107] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36829.044359] elgato_gchd 1-2:1.0: back-end status 0x62 after 77 polls
[36830.565155] elgato_gchd 1-2:1.0: back-end status 0x62 after 217 polls
[36831.584101] elgato_gchd 1-2:1.0: back-end status 0x62 after 147 polls
[36831.584107] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36831.585722] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36831.601489] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36831.601738] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36831.603321] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36831.604233] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[36831.604797] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36832.203695] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36832.204255] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36832.204259] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36833.322859] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4be raw6867=0xa6b7
[36833.322876] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36833.322885] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36833.322891] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36835.763729] elgato_gchd 1-2:1.0: back-end status 0x62 after 217 polls
[36836.423792] elgato_gchd 1-2:1.0: back-end not settled: status 0xf2
[36836.501125] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36836.517416] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36836.517640] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0002
[36836.518823] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36836.519455] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[36836.519929] elgato_gchd 1-2:1.0: START before SCMD: state=0x0002 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36836.521096] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36836.796263] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b4
[36841.543614] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=146 bytes=9568256 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[WARN] dmesg: elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a

=== step 6: green cable pulled while capturing in OBS (50 Hz)
PROMPT: Open OBS with an 'Elgato Game Capture HD' source on Component showing the 576p picture (this test's window is closed now).
PROMPT: Pull the green (Y) cable, wait 5 s and look at OBS, put the cable back and wait until the picture is back.
[FAIL] While the cable was out, OBS showed a black picture (not the last picture frozen)?
[PASS] The picture came back by itself in OBS?
PROMPT: Close OBS.
--- dmesg step 6
[36862.428606] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb75 raw6867=0xa6b4
[36862.428614] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36862.428618] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36862.428621] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36863.659213] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36863.682355] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36863.682728] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36863.685125] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36863.685934] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[36863.686548] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36863.771852] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36868.703638] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36873.702881] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36878.705544] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36883.705995] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36888.706492] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=744 bytes=48758784 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36891.345345] elgato_gchd 1-2:1.0: component poll: 2B=b2 2A=b2 raw6665=0xb4aa raw6867=0xa6b4
[36892.176397] elgato_gchd 1-2:1.0: input 1: signal lost; detecting again
[36892.183417] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[36892.833257] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4aa raw6867=0xa6b4
[36892.833271] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36892.833276] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36892.833279] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36895.446528] elgato_gchd 1-2:1.0: back-end status 0x62 after 192 polls
[36896.481710] elgato_gchd 1-2:1.0: back-end status 0x62 after 129 polls
[36896.481729] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36897.067711] elgato_gchd 1-2:1.0: back-end status 0x62 after 69 polls
[36898.592308] elgato_gchd 1-2:1.0: back-end status 0x62 after 196 polls
[36899.622690] elgato_gchd 1-2:1.0: back-end status 0x62 after 136 polls
[36899.622697] elgato_gchd 1-2:1.0: back-end not settled: status 0x62
[36899.624391] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36899.649973] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36899.650295] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[36899.651705] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36899.652388] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[36899.653155] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36900.654506] elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
[36900.654963] elgato_gchd 1-2:1.0: START failed: ret=-110 state=0x0001 (r=0) enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36900.654967] elgato_gchd 1-2:1.0: capture start transition failed: -110
[36901.963855] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb4aa raw6867=0xa6b4
[36901.963863] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[36901.963866] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[36901.963869] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[36903.954444] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[36903.978791] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[36903.979071] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0002
[36903.981790] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[36903.982342] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[36903.982921] elgato_gchd 1-2:1.0: START before SCMD: state=0x0002 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[36903.984456] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[36904.258098] elgato_gchd 1-2:1.0: component poll: 2B=f8 2A=fa raw6665=0xbb75 raw6867=0xa6b7
[36908.984328] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=147 bytes=9633792 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36913.985083] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=298 bytes=19529728 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[36918.986733] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=449 bytes=29425664 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[WARN] dmesg: elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a

=== summary (T-108, 448f2a4 TASK: R18 to Findings (Windows: signal flags 2B/2A, stop, own no-signal screen); T-108 third run)
PASS | step 2 v4l2-compliance on component | v4l2-compliance: 0 failures
PASS | step 3 green cable pulled while capturing (60 Hz) | signal lost logged
FAIL | step 3 green cable pulled while capturing (60 Hz) | input reports no signal (expected /no signal/, got: ioctl: VIDIOC_ENUMINPUT 	Input       : 0 	Name        : HDMI 	Type        : 0x00000002 (Camera) 	Audioset    : 0x00000000 	Tuner       : 0x00000000 	Standard   )
PASS | step 3 green cable pulled while capturing (60 Hz) | source found again after the loss
PASS | step 3 green cable pulled while capturing (60 Hz) | The picture came back by itself after the cable was put back?
WARN | step 3 green cable pulled while capturing (60 Hz) | dmesg: elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
PASS | step 4 all three video cables pulled while capturing (60 Hz) | signal lost logged
FAIL | step 4 all three video cables pulled while capturing (60 Hz) | input reports no signal (expected /no signal/, got: ioctl: VIDIOC_ENUMINPUT 	Input       : 0 	Name        : HDMI 	Type        : 0x00000002 (Camera) 	Audioset    : 0x00000000 	Tuner       : 0x00000000 	Standard   )
PASS | step 4 all three video cables pulled while capturing (60 Hz) | source found again after the loss
PASS | step 4 all three video cables pulled while capturing (60 Hz) | The picture came back by itself after the cable was put back?
WARN | step 4 all three video cables pulled while capturing (60 Hz) | dmesg: elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
PASS | step 5 green cable pulled while capturing (50 Hz) | signal lost logged
FAIL | step 5 green cable pulled while capturing (50 Hz) | input reports no signal (expected /no signal/, got: ioctl: VIDIOC_ENUMINPUT 	Input       : 0 	Name        : HDMI 	Type        : 0x00000002 (Camera) 	Audioset    : 0x00000000 	Tuner       : 0x00000000 	Standard   )
PASS | step 5 green cable pulled while capturing (50 Hz) | source found again after the loss
PASS | step 5 green cable pulled while capturing (50 Hz) | The picture came back by itself after the cable was put back?
WARN | step 5 green cable pulled while capturing (50 Hz) | dmesg: elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
FAIL | step 6 green cable pulled while capturing in OBS (50 Hz) | While the cable was out, OBS showed a black picture (not the last picture frozen)?
PASS | step 6 green cable pulled while capturing in OBS (50 Hz) | The picture came back by itself in OBS?
WARN | step 6 green cable pulled while capturing in OBS (50 Hz) | dmesg: elgato_gchd 1-2:1.0: state-change timeout: current=0x01 expected=0x02 state=0x0001 completion=0x011a
