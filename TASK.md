# TASK T-107 — The device hangs at a stream stop

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** parked (maintainer 2026-11-29); diagnostics merged into `dev` as 0.5.19
- **Type:** driver (stage 5)
- **Branch:** `feat/stop-diag` (from `dev` 0.5.18)
- **TODO items:** T-107

## Why

Three times in the suite's deep runs (2026-11-28) the device stopped
answering when a stream was stopped, each time with a PAL source:

1. composite 576i, after the CBR capture: the shutdown after the last
   close failed at IDLE (-5, state 0xffff) (driver 0.5.16);
2. composite 576i, audio gain case: the same (0.5.17);
3. S-video 576i (0.5.18, the device kept running, T-106): the stream stop
   itself (STATE_CHANGE NULL) never completed (-110) when the viewer
   closed, 34 s after a 288p -> 576i change during which the decoder had
   no lock for 30 s ("signal lost" 10785 s, reconfigured 10815 s).

Each time the device's processor was left in state 0x1f afterwards: the
USB reset (T-104) re-registers it but it cannot be started; only a
replug (power cycle) recovers it. 60 plain captures in a row with the
same PAL source passed (T-106), so plain stops are not enough to cause
it. The maintainer has not used the device much with PAL under Windows
(no comparison).

## Goal

1. Find the condition that makes a stop hang (reproduce it).
2. Avoid it, or recover from it without a replug if the device allows it.

## Done so far

- The stop's state-change wait logs where it ended on a timeout
  (`stream state change A -> B not completed: state=.. completion=..`).
  Build without warnings.

## Findings

- Parked (maintainer, 2026-11-29): not reproducible in about 430 stops
  over three targeted runs (plain, without signal, mode changes, random
  settings, a 90-minute soak); the fourth run (TV system change while
  capturing) not run. To be looked at again if it recurs, after the work
  before the master merge. The diagnostics (the state a stream state
  change stopped at) are merged; the suite's `kernel.log` keeps the whole
  kernel log of a run. If it recurs: that file and the suite's log, and
  the minutes since the start of the run.

- T-107 third run (bd08914): no hang in a 90-minute soak, 200 rounds with
  random settings, 20 of them 3-minute captures. Session length is not
  the cause; about 430 stops without a hang so far. Not yet tested alone:
  the TV system change while capturing (NTSC source swapped for the PAL
  one) that starts the PAL half of every deep run. Fourth run: three
  cycles of NTSC -> PAL while capturing, 40 PAL rounds, PAL -> NTSC.

- T-107 second run (9054b8c): no hang in 150 automatic rounds with a PAL
  source and random output size (also 480x360, the scaled output),
  bitrate mode and value, stretch and picture settings, a third of them
  changing the bitrate or saturation while capturing. With the first run
  about 230 stops without a hang. The settings alone do not cause it.
  Common to the three hangs: late in long deep runs (40-60 minutes of
  use; the PAL half always comes second). Third run: a 90-minute soak
  (rounds as before, every 10th a 3-minute capture, minutes logged).

- T-107 first run (83a3214): no hang. PAL: 30 plain captures, 5 stops
  after 30 s without signal, 5 stops after 576i/288p changes; NTSC: 3 + 3
  of those and 30 plain captures: every stop completed (about 80). None
  of these conditions alone causes it. The three hangs came in the
  suite's deep runs after cases this test did not use: output sizes
  (480x360 and 640x480, the scaled output), bitrate mode and value
  changes (also while capturing), stretch, picture settings (also while
  capturing). Second run: 150 automatic rounds with random settings of
  those, PAL.

## Hardware test (maintainer)

Fourth run of `tools/tests/T-107.sh`: three cycles of an NTSC capture,
the change to the PAL source while capturing (the window shows it), 40
automatic PAL rounds with random settings (every 10th a 1-minute
capture), and the change back to NTSC while capturing. About 10 minutes
per cycle.

```sh
cd ~ && git -C elgato-gchd fetch origin
git -C elgato-gchd show origin/tools:tools/gchd-test.sh > gchd-test.sh
mkdir -p tests && git -C elgato-gchd show origin/tools:tools/tests/T-107.sh > tests/T-107.sh
bash gchd-test.sh T-107 --branch feat/stop-diag
```

Needs an NTSC and a PAL source for composite (swapped three times each way).

## Maintainer comments

gchd-test T-108 20261129-212703 host 6.8.0-146-generic
log: /home/ff5/gchd-test-logs/T-108-20261129-212703.log
== build
$ git fetch -q origin
$ git checkout -q fix/component-signal
$ git pull -q --ff-only
commit: e51e639 HDMI/component: bitrate range after S_DV_TIMINGS, signal lost logged by the poll; 0.5.20
commit: e51e639 HDMI/component: bitrate range after S_DV_TIMINGS, signal lost logged by the poll; 0.5.20
build rc=0 warnings=0

=== step 1: install
$ sudo rmmod elgato_gchd
$ bash /home/ff5/elgato-gchd/install-driver.sh --core --yes --in-terminal
[1mElgato Game Capture HD driver 0.5.20[0m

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
Signing module /var/lib/dkms/elgato-gchd/0.5.20/build/elgato_gchd.ko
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
[32663.166579] usbcore: deregistering interface driver elgato_gchd
[32672.326031] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[32672.326432] usbcore: registered new interface driver elgato_gchd
[32677.570977] usb 1-2: USB disconnect, device number 30
[32683.877803] usb 1-2: new high-speed USB device number 31 using xhci_hcd
[32684.262630] usb 1-2: New USB device found, idVendor=0fd9, idProduct=005d, bcdDevice= 2.00
[32684.262650] usb 1-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[32684.262656] usb 1-2: Product: GameCapture HD
[32684.262661] usb 1-2: Manufacturer: Elgato
[32684.262665] usb 1-2: SerialNumber: 04107F1267
[32684.270064] elgato_gchd 1-2:1.0: GCHD lifecycle: USB probe; registering V4L2 only
[32684.273866] elgato_gchd 1-2:1.0: Elgato Game Capture HD ready as /dev/video0
[32690.893510] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=0 streaming=0
[32691.020631] elgato_gchd 1-2:1.0: GCHD lifecycle: starting hardware boot/init from V4L2 STREAMON
[32691.258762] elgato_gchd 1-2:1.0: transcoder defaults loaded
[32691.335567] elgato_gchd 1-2:1.0: device idle, processor state 0x27f97b
[32691.352771] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb75 raw6867=0xa6b7
[32691.352778] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[32691.352781] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[32691.352783] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[32692.127534] elgato_gchd 1-2:1.0: capture setup: encoder start completed
[32693.234146] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[32693.249769] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[32693.249973] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[32693.251190] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[32693.251828] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[32693.252261] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[32693.336083] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[32693.640560] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32694.428354] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32695.283268] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32696.103154] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32697.672810] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32698.270709] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[32698.440840] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32699.208062] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32699.979445] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32701.578687] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32702.346216] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32703.118216] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32703.270468] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[32703.884826] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32706.257643] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32707.092109] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32707.915217] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32708.271673] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[32708.682660] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32709.456974] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32711.115720] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32711.880414] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32712.653313] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32713.272901] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[32715.023210] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32716.621659] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32717.391760] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32718.272570] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=744 bytes=48758784 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[32719.756636] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32720.522567] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb11 raw6867=0xa6b7
[32721.291821] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32722.061022] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32722.061030] elgato_gchd 1-2:1.0: component source mode changed while capturing; detecting again
[32722.084098] elgato_gchd 1-2:1.0: signal present: input=1; first video TS packet on PID 0x1011
[32723.183781] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[32723.183787] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[32723.183789] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[32723.183791] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[32724.361394] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[32724.382004] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[32724.382413] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[32724.383732] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[32724.384414] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[32724.385152] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011a (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[32724.454636] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[32724.753461] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32725.578422] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32726.353360] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32727.178935] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32729.399763] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[32729.548254] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf5e
[32730.320460] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32731.982505] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32733.581436] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32734.360131] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32734.407250] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[32735.185661] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32739.411694] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0
[32740.047596] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32740.876856] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32741.645811] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32742.413884] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32744.417662] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=0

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
[32748.883864] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=1 streaming=0
[32748.885401] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[32748.885415] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[32748.886656] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32748.886681] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[32748.887659] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[32748.887678] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[32748.888655] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[32748.888703] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=1 streaming=0
[32748.997226] elgato_gchd 1-2:1.0: back-end status 0xe2 while polling; retrigger
[32749.050828] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32749.050843] elgato_gchd 1-2:1.0: input switch requested: old=1 new=0 hw_initialized=1 streaming=0
[32749.051068] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[32749.051072] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[32749.051291] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32749.051297] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[32749.051565] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[32749.051568] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[32749.051845] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[32749.051855] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[32749.052073] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[32749.052079] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[32749.052321] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32749.052327] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[32749.052553] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[32749.052560] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[32749.052831] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[32749.052839] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[32749.053075] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[32749.053100] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[32749.053335] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32749.053358] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[32749.053627] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[32749.053634] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[32749.054160] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[32749.054169] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[32749.054448] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[32749.054453] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[32749.054687] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32749.054690] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[32749.054916] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[32749.054919] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[32749.055140] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[32749.055143] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[32749.055464] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[32749.055480] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[32749.055838] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32749.055841] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[32749.056472] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[32749.056479] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[32749.056847] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[32749.056853] elgato_gchd 1-2:1.0: input switch requested: old=3 new=0 hw_initialized=1 streaming=0
[32749.057083] elgato_gchd 1-2:1.0: input selected: input=0; detection scheduled
[32749.058518] elgato_gchd 1-2:1.0: input switch requested: old=0 new=1 hw_initialized=1 streaming=0
[32749.072534] elgato_gchd 1-2:1.0: gchd-diag detect HDMI: samples6665=1 avg6665=0xba95 samples6463=1 avg6463=0xb041 rgb=0
[32749.072835] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32749.074401] elgato_gchd 1-2:1.0: input switch requested: old=1 new=2 hw_initialized=1 streaming=0
[32749.084056] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xb2b2 raw6867=0xb2b2
[32749.084510] elgato_gchd 1-2:1.0: input selected: input=2; detection scheduled
[32749.086951] elgato_gchd 1-2:1.0: input switch requested: old=2 new=3 hw_initialized=1 streaming=0
[32749.459055] elgato_gchd 1-2:1.0: input selected: input=3; detection scheduled
[32749.461076] elgato_gchd 1-2:1.0: input switch requested: old=3 new=1 hw_initialized=1 streaming=0
[32749.596503] elgato_gchd 1-2:1.0: input selected: input=1; detection scheduled
[32749.596561] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=1 streaming=0
[32749.596567] elgato_gchd 1-2:1.0: input switch requested: old=1 new=1 hw_initialized=1 streaming=0

=== step 3: green cable pulled while capturing (60 Hz)
PROMPT: The window 'Elgato component' shows the 60 Hz source. Pull the green (Y) component cable, wait 5 s, put it back, and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd
[32749.763805] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87803 comm=read_thread
[32749.776030] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[32749.776034] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[32749.776037] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[32749.776038] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[32749.776168] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[32750.936116] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[32750.957555] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[32750.957789] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[32750.957913] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[32750.959534] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[32750.960421] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[32750.961274] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[32750.961422] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[32750.961740] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[32750.963790] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[32750.964625] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.964986] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.965289] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.965616] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.965959] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.966272] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.966612] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.966990] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.967385] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.967772] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.968092] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.968430] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.968750] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.969063] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.969784] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.970118] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32750.997644] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32751.028251] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32751.029740] elgato_gchd 1-2:1.0: START poll=205 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[32751.030173] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[32751.295809] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32751.349349] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[32751.368974] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[32751.387901] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[32751.408354] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[32751.427563] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[32752.112664] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32754.516771] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32755.975526] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32756.173100] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32756.940928] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32758.473974] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32759.244384] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32760.015006] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32760.845696] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32760.980324] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32761.615181] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32762.443926] elgato_gchd 1-2:1.0: component poll: raw6665=0xb4a8 raw6867=0xbf58
[32765.987685] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32770.994122] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32776.002025] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[32777.748916] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32779.402128] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32781.008059] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32782.609371] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32785.808185] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32786.014037] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[32786.639989] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32787.468817] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32788.239969] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[FAIL] signal lost logged (expected /input 1: signal lost/, got: [32749.763805] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87803 comm=read_thread [32749.776030] elgato_gchd 1-2:1.0: gchd-diag detect compo)
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[32749.763805] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87803 comm=read_thread [32749.776030] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58 [32749.776034] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [32749.776037] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [32749.776038] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [32749.776168] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [32750.936116] elgato_gchd 1-2:1.0: capture setup: input configuration completed [32750.957555] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [32750.957789] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [32750.957913] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [32750.959534] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [32750.960421] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [32750.961274] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [32750.961422] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [32750.961740] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [32750.963790] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [32750.964625] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.964986] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.965289] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.965616] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.965959] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.966272] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.966612] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.966990] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.967385] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.967772] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.968092] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.968430] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.968750] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.969063] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.969784] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.970118] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32750.997644] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32751.028251] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32751.029740] elgato_gchd 1-2:1.0: START poll=205 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [32751.030173] elgato_gchd 1-2:1.0: gchd-diag START transition completed [32751.295809] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32751.349349] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [32751.368974] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [32751.387901] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [32751.408354] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [32751.427563] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [32752.112664] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32754.516771] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32755.975526] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [32756.173100] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32756.940928] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32758.473974] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32759.244384] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e [32760.015006] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32760.845696] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32760.980324] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [32761.615181] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58 [32762.443926] elgato_gchd 1-2:1.0: component poll: raw6665=0xb4a8 raw6867=0xbf58 [32765.987685] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [32770.994122] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [32776.002025] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6 [32777.748916] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32779.402128] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32781.008059] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [32782.609371] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32785.808185] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32786.014037] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5 [32786.639989] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32787.468817] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32788.239969] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 
[FAIL] source found again after the loss (expected /signal lost.*signal detected: input=1/, got: [32749.763805] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87803 comm=read_thread [32749.776030] elgato_gchd 1-2:1.0: gchd-diag detect compo)
--- polled timing values while capturing
[32749.776037] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[32751.295809] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32752.112664] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32754.516771] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32756.173100] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32756.940928] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32758.473974] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32759.244384] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32760.015006] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32760.845696] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32761.615181] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32762.443926] elgato_gchd 1-2:1.0: component poll: raw6665=0xb4a8 raw6867=0xbf58
[32777.748916] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32779.402128] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32782.609371] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32785.808185] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32786.639989] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32787.468817] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32788.239969] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[FAIL] While the cable was out, the window showed a black picture (not the last picture frozen)?
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 3
[32749.776030] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf58
[32749.776034] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[32749.776037] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[32749.776038] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[32750.936116] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[32750.957555] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[32750.957913] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[32750.959534] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[32750.960421] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[32750.961274] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[32751.030173] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[32751.295809] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32752.112664] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32754.516771] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32755.975526] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32756.173100] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32756.940928] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32758.473974] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32759.244384] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32760.015006] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32760.845696] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32760.980324] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32761.615181] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32762.443926] elgato_gchd 1-2:1.0: component poll: raw6665=0xb4a8 raw6867=0xbf58
[32765.987685] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32770.994122] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32776.002025] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[32777.748916] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32779.402128] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32781.008059] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32782.609371] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32785.808185] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32786.014037] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[32786.639989] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32787.468817] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32788.239969] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32791.053212] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2065 bytes=135331840 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=25

=== step 4: all three video cables pulled while capturing (60 Hz)
PROMPT: The window 'Elgato component' shows the 60 Hz source. Pull all three video cables (green, blue, red; leave the audio), wait 5 s, put it back, and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd
[32807.074010] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87904 comm=read_thread
[32807.086109] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59
[32807.086122] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[32807.086125] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[32807.086128] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[32807.086503] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[32808.158666] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[32808.173684] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[32808.173801] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[32808.173894] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[32808.175473] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[32808.176163] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[32808.176699] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[32808.176817] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[32808.177002] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[32808.179649] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[32808.180380] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.180666] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.180942] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.181268] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.181562] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.181818] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.182100] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.182389] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.182658] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.182945] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.183226] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.183489] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.183766] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.184062] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.184364] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.184644] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.207322] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.233225] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32808.245820] elgato_gchd 1-2:1.0: START poll=249 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[32808.246244] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[32808.565925] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[32808.585010] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[32808.604368] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[32808.624382] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[32808.642935] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[32810.962984] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32811.785900] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32813.190592] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32813.384921] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32814.155857] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32814.923552] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32816.459848] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32817.229981] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32818.196143] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32818.764325] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32820.304038] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf59
[32821.131519] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32821.905310] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32822.732622] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32823.202793] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[32823.496774] elgato_gchd 1-2:1.0: component poll: raw6665=0xb459 raw6867=0xbf58
[32828.207263] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[32833.213376] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[32838.218389] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32838.218680] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[32838.986042] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32839.757120] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32840.524321] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32841.291104] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32842.058779] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32842.826277] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32843.224979] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=7
[32844.362728] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32846.663794] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32847.438734] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf59
[FAIL] signal lost logged (expected /input 1: signal lost/, got: [32807.074010] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87904 comm=read_thread [32807.086109] elgato_gchd 1-2:1.0: gchd-diag detect compo)
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[32807.074010] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87904 comm=read_thread [32807.086109] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59 [32807.086122] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1 [32807.086125] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0 [32807.086128] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0 [32807.086503] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [32808.158666] elgato_gchd 1-2:1.0: capture setup: input configuration completed [32808.173684] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [32808.173801] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [32808.173894] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [32808.175473] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [32808.176163] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0 [32808.176699] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [32808.176817] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [32808.177002] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [32808.179649] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [32808.180380] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.180666] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.180942] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.181268] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.181562] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.181818] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.182100] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.182389] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.182658] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.182945] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.183226] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.183489] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.183766] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.184062] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.184364] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.184644] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.207322] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.233225] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32808.245820] elgato_gchd 1-2:1.0: START poll=249 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [32808.246244] elgato_gchd 1-2:1.0: gchd-diag START transition completed [32808.565925] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [32808.585010] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [32808.604368] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [32808.624382] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [32808.642935] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [32810.962984] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32811.785900] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32813.190592] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [32813.384921] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e [32814.155857] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32814.923552] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32816.459848] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32817.229981] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32818.196143] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4 [32818.764325] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32820.304038] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf59 [32821.131519] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58 [32821.905310] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32822.732622] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32823.202793] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5 [32823.496774] elgato_gchd 1-2:1.0: component poll: raw6665=0xb459 raw6867=0xbf58 [32828.207263] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6 [32833.213376] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6 [32838.218389] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32838.218680] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6 [32838.986042] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32839.757120] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32840.524321] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32841.291104] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58 [32842.058779] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e [32842.826277] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32843.224979] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=7 [32844.362728] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59 [32846.663794] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58 [32847.438734] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf59 
[FAIL] source found again after the loss (expected /signal lost.*signal detected: input=1/, got: [32807.074010] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87904 comm=read_thread [32807.086109] elgato_gchd 1-2:1.0: gchd-diag detect compo)
--- polled timing values while capturing
[32807.086125] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[32810.962984] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32811.785900] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32813.384921] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32814.155857] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32814.923552] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32816.459848] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32817.229981] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32818.764325] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32820.304038] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf59
[32821.131519] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32821.905310] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32822.732622] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32823.496774] elgato_gchd 1-2:1.0: component poll: raw6665=0xb459 raw6867=0xbf58
[32838.218389] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32838.986042] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32839.757120] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32840.524321] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32841.291104] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32842.058779] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32842.826277] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32844.362728] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32846.663794] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32847.438734] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf59
[FAIL] While the cable was out, the window showed a black picture (not the last picture frozen)?
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 4
[32807.086109] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xba95 raw6867=0xbf59
[32807.086122] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=1280x720 fps=60/1 interlaced=0 signal_present=1
[32807.086125] elgato_gchd 1-2:1.0: signal detected: input=1 mode=1280x720 fps=60/1 interlaced=0
[32807.086128] elgato_gchd 1-2:1.0: capture setup: input=1 mode=1280x720 fps=60/1 interlaced=0
[32808.158666] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[32808.173684] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[32808.173894] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[32808.175473] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[32808.176163] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=1280x720 fps=60/1 interlaced=0
[32808.176699] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[32808.246244] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[32810.962984] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32811.785900] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32813.190592] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=242 bytes=15859712 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32813.384921] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32814.155857] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32814.923552] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32816.459848] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32817.229981] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32818.196143] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=503 bytes=32964608 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=4
[32818.764325] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32820.304038] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf59
[32821.131519] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32821.905310] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32822.732622] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32823.202793] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=764 bytes=50069504 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[32823.496774] elgato_gchd 1-2:1.0: component poll: raw6665=0xb459 raw6867=0xbf58
[32828.207263] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1025 bytes=67174400 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[32833.213376] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1286 bytes=84279296 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[32838.218389] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32838.218680] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1547 bytes=101384192 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=6
[32838.986042] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32839.757120] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32840.524321] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32841.291104] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf58
[32842.058779] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf5e
[32842.826277] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32843.224979] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=1808 bytes=118489088 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=7
[32844.362728] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf59
[32846.663794] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58
[32847.438734] elgato_gchd 1-2:1.0: component poll: raw6665=0xba9a raw6867=0xbf59
[32848.232163] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=2069 bytes=135593984 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=5
[32848.267764] elgato_gchd 1-2:1.0: component poll: raw6665=0xba95 raw6867=0xbf58

=== step 5: green cable pulled while capturing (50 Hz)
PROMPT: Connect the 50 Hz (PAL) source to the component input, set it to 576p, and wait until the window 'Elgato component' shows it. The window closes when you press Enter.
PROMPT: The window 'Elgato component' shows the 50 Hz source. Pull the green (Y) component cable, wait 5 s, put it back, and wait until the picture is back (close the window if it stays frozen; it reopens).
$ sh -c sudo dmesg | grep elgato_gchd
[32941.006624] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=88059 comm=read_thread
[32941.020386] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb74 raw6867=0xa6b7
[32941.020391] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[32941.020393] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[32941.020395] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[32941.020553] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[32942.126706] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[32942.141915] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[32942.142031] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00
[32942.142132] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[32942.143401] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[32942.144291] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[32942.145189] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[32942.145324] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02
[32942.145764] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05
[32942.147867] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[32942.148649] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.148932] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.149257] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.149547] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.149830] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.150138] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.150445] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.150801] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.151089] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.151399] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.151686] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.151986] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.152304] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.152610] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.152929] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.153229] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.180255] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.212287] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0
[32942.227538] elgato_gchd 1-2:1.0: START poll=248 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1
[32942.228003] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[32942.519637] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32942.554157] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536
[32942.589585] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072
[32942.622019] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608
[32942.656914] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144
[32942.690267] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680
[32943.335142] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32944.164068] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32945.001758] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32945.809469] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32946.632586] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32947.163437] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[32947.407985] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32948.231348] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32949.007494] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32949.832834] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32950.609286] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32951.446031] elgato_gchd 1-2:1.0: component poll: raw6665=0xb4a8 raw6867=0xa6b7
[32952.163600] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[32957.165012] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[32962.165420] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[32963.468388] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32964.237990] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32965.010617] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32965.832033] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32966.601221] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32967.198687] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=745 bytes=48824320 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[32967.369496] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32968.141453] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32968.907146] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32969.683431] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32970.506625] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32971.278979] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32972.106265] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32972.199421] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=896 bytes=58720256 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=34
[FAIL] signal lost logged (expected /input 1: signal lost/, got: [32941.006624] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=88059 comm=read_thread [32941.020386] elgato_gchd 1-2:1.0: gchd-diag detect compo)
$ sh -c sudo dmesg | grep elgato_gchd | tr '\n' ' '
[32941.006624] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=88059 comm=read_thread [32941.020386] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb74 raw6867=0xa6b7 [32941.020391] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1 [32941.020393] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0 [32941.020395] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0 [32941.020553] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [32942.126706] elgato_gchd 1-2:1.0: capture setup: input configuration completed [32942.141915] elgato_gchd 1-2:1.0: capture setup: encoder programming completed [32942.142031] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=04 a0 00 00 [32942.142132] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001 [32942.143401] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0 [32942.144291] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0 [32942.145189] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e [32942.145324] elgato_gchd 1-2:1.0: SCMD write succeeded: req=0xb8 value=0x0000 index=0x0000 payload=05 00 00 02 [32942.145764] elgato_gchd 1-2:1.0: SCMD interrupt completed: command=0x05 [32942.147867] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [32942.148649] elgato_gchd 1-2:1.0: START poll=0 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.148932] elgato_gchd 1-2:1.0: START poll=1 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.149257] elgato_gchd 1-2:1.0: START poll=2 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.149547] elgato_gchd 1-2:1.0: START poll=3 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.149830] elgato_gchd 1-2:1.0: START poll=4 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.150138] elgato_gchd 1-2:1.0: START poll=5 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.150445] elgato_gchd 1-2:1.0: START poll=6 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.150801] elgato_gchd 1-2:1.0: START poll=7 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.151089] elgato_gchd 1-2:1.0: START poll=8 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.151399] elgato_gchd 1-2:1.0: START poll=9 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.151686] elgato_gchd 1-2:1.0: START poll=10 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.151986] elgato_gchd 1-2:1.0: START poll=11 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.152304] elgato_gchd 1-2:1.0: START poll=12 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.152610] elgato_gchd 1-2:1.0: START poll=13 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.152929] elgato_gchd 1-2:1.0: START poll=14 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.153229] elgato_gchd 1-2:1.0: START poll=15 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.180255] elgato_gchd 1-2:1.0: START poll=100 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.212287] elgato_gchd 1-2:1.0: START poll=200 state=0x0001 completion(0900:0074)=0x011a clear_index(0900:01b0)=0x0150 ack=0 [32942.227538] elgato_gchd 1-2:1.0: START poll=248 state=0x0002 completion(0900:0074)=0x011e clear_index(0900:01b0)=0x0150 ack=1 [32942.228003] elgato_gchd 1-2:1.0: gchd-diag START transition completed [32942.519637] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4 [32942.554157] elgato_gchd 1-2:1.0: bulk-IN first reads: read=1 ep=0x81 actual=65536 total_bytes=65536 [32942.589585] elgato_gchd 1-2:1.0: bulk-IN first reads: read=2 ep=0x81 actual=65536 total_bytes=131072 [32942.622019] elgato_gchd 1-2:1.0: bulk-IN first reads: read=3 ep=0x81 actual=65536 total_bytes=196608 [32942.656914] elgato_gchd 1-2:1.0: bulk-IN first reads: read=4 ep=0x81 actual=65536 total_bytes=262144 [32942.690267] elgato_gchd 1-2:1.0: bulk-IN first reads: read=5 ep=0x81 actual=65536 total_bytes=327680 [32943.335142] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4 [32944.164068] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7 [32945.001758] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7 [32945.809469] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4 [32946.632586] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7 [32947.163437] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36 [32947.407985] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4 [32948.231348] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7 [32949.007494] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4 [32949.832834] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4 [32950.609286] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7 [32951.446031] elgato_gchd 1-2:1.0: component poll: raw6665=0xb4a8 raw6867=0xa6b7 [32952.163600] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35 [32957.165012] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35 [32962.165420] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36 [32963.468388] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4 [32964.237990] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7 [32965.010617] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4 [32965.832033] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4 [32966.601221] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7 [32967.198687] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=745 bytes=48824320 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36 [32967.369496] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4 [32968.141453] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7 [32968.907146] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4 [32969.683431] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7 [32970.506625] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4 [32971.278979] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7 [32972.106265] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4 [32972.199421] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=896 bytes=58720256 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=34 
[FAIL] source found again after the loss (expected /signal lost.*signal detected: input=1/, got: [32941.006624] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=88059 comm=read_thread [32941.020386] elgato_gchd 1-2:1.0: gchd-diag detect compo)
--- polled timing values while capturing
[32941.020393] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[32942.519637] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32943.335142] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32944.164068] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32945.001758] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32945.809469] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32946.632586] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32947.407985] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32948.231348] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32949.007494] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32949.832834] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32950.609286] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32951.446031] elgato_gchd 1-2:1.0: component poll: raw6665=0xb4a8 raw6867=0xa6b7
[32963.468388] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32964.237990] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32965.010617] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32965.832033] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32966.601221] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32967.369496] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32968.141453] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32968.907146] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32969.683431] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32970.506625] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32971.278979] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32972.106265] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[FAIL] While the cable was out, the window showed a black picture (not the last picture frozen)? -- Same behavior as with 720p.
[PASS] The picture came back by itself after the cable was put back?
--- dmesg step 5
[32941.020386] elgato_gchd 1-2:1.0: gchd-diag detect component: raw6665=0xbb74 raw6867=0xa6b7
[32941.020391] elgato_gchd 1-2:1.0: gchd-diag detected input=1 mode=720x576 fps=50/1 interlaced=0 signal_present=1
[32941.020393] elgato_gchd 1-2:1.0: signal detected: input=1 mode=720x576 fps=50/1 interlaced=0
[32941.020395] elgato_gchd 1-2:1.0: capture setup: input=1 mode=720x576 fps=50/1 interlaced=0
[32942.126706] elgato_gchd 1-2:1.0: capture setup: input configuration completed
[32942.141915] elgato_gchd 1-2:1.0: capture setup: encoder programming completed
[32942.142132] elgato_gchd 1-2:1.0: capture setup: state after final SCMD_INIT=0x0001
[32942.143401] elgato_gchd 1-2:1.0: async bulk-IN starting: ep=0x81 URBs=32 maxpacket=512; ep=0x84 URBs=8 maxpacket=512 speed=3 alt=0
[32942.144291] elgato_gchd 1-2:1.0: gchd-diag issuing START: input=1 mode=720x576 fps=50/1 interlaced=0
[32942.145189] elgato_gchd 1-2:1.0: START before SCMD: state=0x0001 enable_state=0xd39e (r=0) enable=0x020e (r=0) completion=0x011e (r=0) saved=0xd39e hw_state=0xd39e hw_enable=0x020e
[32942.228003] elgato_gchd 1-2:1.0: gchd-diag START transition completed
[32942.519637] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32943.335142] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32944.164068] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32945.001758] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32945.809469] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32946.632586] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32947.163437] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=140 bytes=9175040 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[32947.407985] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32948.231348] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32949.007494] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32949.832834] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32950.609286] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32951.446031] elgato_gchd 1-2:1.0: component poll: raw6665=0xb4a8 raw6867=0xa6b7
[32952.163600] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=291 bytes=19070976 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[32957.165012] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=442 bytes=28966912 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=35
[32962.165420] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=593 bytes=38862848 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[32963.468388] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32964.237990] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32965.010617] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32965.832033] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32966.601221] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b7
[32967.198687] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=745 bytes=48824320 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=36
[32967.369496] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32968.141453] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32968.907146] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32969.683431] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32970.506625] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb74 raw6867=0xa6b4
[32971.278979] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b7
[32972.106265] elgato_gchd 1-2:1.0: component poll: raw6665=0xbb75 raw6867=0xa6b4
[32972.199421] elgato_gchd 1-2:1.0: async bulk-IN stats: reads=896 bytes=58720256 ep84_bytes=0 empty=0 errors=0 urb_errors=0 last_status=0 queued=0 start_pending=0 ring_dropped=0 frames_waiting=34

=== summary (T-108, e51e639 HDMI/component: bitrate range after S_DV_TIMINGS, signal lost logged by the poll; 0.5.20)
PASS | step 2 v4l2-compliance on component | v4l2-compliance: 0 failures
FAIL | step 3 green cable pulled while capturing (60 Hz) | signal lost logged (expected /input 1: signal lost/, got: [32749.763805] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87803 comm=read_thread [32749.776030] elgato_gchd 1-2:1.0: gchd-diag detect compo)
FAIL | step 3 green cable pulled while capturing (60 Hz) | source found again after the loss (expected /signal lost.*signal detected: input=1/, got: [32749.763805] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87803 comm=read_thread [32749.776030] elgato_gchd 1-2:1.0: gchd-diag detect compo)
FAIL | step 3 green cable pulled while capturing (60 Hz) | While the cable was out, the window showed a black picture (not the last picture frozen)?
PASS | step 3 green cable pulled while capturing (60 Hz) | The picture came back by itself after the cable was put back?
FAIL | step 4 all three video cables pulled while capturing (60 Hz) | signal lost logged (expected /input 1: signal lost/, got: [32807.074010] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87904 comm=read_thread [32807.086109] elgato_gchd 1-2:1.0: gchd-diag detect compo)
FAIL | step 4 all three video cables pulled while capturing (60 Hz) | source found again after the loss (expected /signal lost.*signal detected: input=1/, got: [32807.074010] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=87904 comm=read_thread [32807.086109] elgato_gchd 1-2:1.0: gchd-diag detect compo)
FAIL | step 4 all three video cables pulled while capturing (60 Hz) | While the cable was out, the window showed a black picture (not the last picture frozen)?
PASS | step 4 all three video cables pulled while capturing (60 Hz) | The picture came back by itself after the cable was put back?
FAIL | step 5 green cable pulled while capturing (50 Hz) | signal lost logged (expected /input 1: signal lost/, got: [32941.006624] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=88059 comm=read_thread [32941.020386] elgato_gchd 1-2:1.0: gchd-diag detect compo)
FAIL | step 5 green cable pulled while capturing (50 Hz) | source found again after the loss (expected /signal lost.*signal detected: input=1/, got: [32941.006624] elgato_gchd 1-2:1.0: GCHD lifecycle: V4L2 open requested by pid=88059 comm=read_thread [32941.020386] elgato_gchd 1-2:1.0: gchd-diag detect compo)
FAIL | step 5 green cable pulled while capturing (50 Hz) | While the cable was out, the window showed a black picture (not the last picture frozen)? -- Same behavior as with 720p.
PASS | step 5 green cable pulled while capturing (50 Hz) | The picture came back by itself after the cable was put back?
