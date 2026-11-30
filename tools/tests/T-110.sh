# T-110: v4l2-compliance, bitrate control (G/S_CTRL) failing on two inputs
# after some driver loads. Cause found in v4l2-compliance's check and the
# V4L2 framework: a set of a volatile control returns the control's stored
# value, which the framework never updates; the driver's was the one from
# its load (from the remembered settings). Fix 0.6.1: the stored value
# follows the bitrate in use.
# First the installed driver (0.6.0: expected to fail after a load with a
# 1080 source's bitrate remembered), then the fix.
# Needs: the PS3 on component (1080i, then 720p).
INST="$REPO/install-driver.sh"
D=$DEV
VSTOP=/tmp/gchd-viewer-stop
viewer_start() { rm -f $VSTOP; ( while [ ! -e $VSTOP ]; do ffplay -loglevel error -autoexit -window_title "$1" -f mpegts $D >/dev/null 2>&1; sleep 1; done ) & VIEWER=$!; sleep 3; }
viewer_stop() { touch $VSTOP; pkill -f "window_title Elgato" 2>/dev/null; wait $VIEWER 2>/dev/null; sleep 2; }
grab() { timeout -k 3 6 head -c 30000000 < $D > /tmp/t110.ts 2>/dev/null; true; }
ver() { cat /sys/module/elgato_gchd/version; }
# top_then_reload MODE: the PS3 in MODE, the bitrate at the top of its
# range (remembered), a capture, the driver loaded again.
top_then_reload() {
	viewer_start "Elgato component"
	prompt "A window 'Elgato component' shows the PS3. Set the PS3's output to $1 and wait until the window shows it. The window closes when you press Enter."
	viewer_stop
	set_fmt 1920 1080
	grab
	top=$(v4l2-ctl -d $D -l | sed -n 's/.*video_bitrate .*default=\([0-9]*\).*/\1/p')
	set_ctrl "video_bitrate_mode=1,video_bitrate=$top"
	grab
	run v4l2-ctl -d $D -C video_bitrate
	run sudo rmmod elgato_gchd
	run sudo modprobe elgato_gchd
	sleep 4
	run v4l2-ctl -d $D -C video_bitrate -I
}
# compliance NAME: v4l2-compliance on every input.
compliance() {
	v4l2-compliance -d $D > /tmp/t110-compliance.txt 2>&1
	grep -E "fail:|FAIL|^Total" /tmp/t110-compliance.txt >> "$LOG"
	expect "$1: v4l2-compliance 0 failures" "Failed: 0," grep -E "^Total" /tmp/t110-compliance.txt
}

step "the installed driver: after a load with a 1080 source's bitrate"
say "installed driver: $(ver)"
set_input 1
top_then_reload 1080i
compliance "installed driver $(ver), 1080i bitrate remembered"

step "install the fix"
run sudo rmmod elgato_gchd
run bash "$INST" --core --yes --in-terminal < /dev/null
expect "driver 0.6.1" "^0\.6\.1" ver
prompt "Unplug the Elgato and plug it in again; wait 5 s."
set_input 1

step "the fix: after a load with a 1080 source's bitrate"
top_then_reload 1080i
compliance "0.6.1, 1080i bitrate remembered"

step "the fix: after a load with a 720p source's bitrate"
set_input 1
top_then_reload 720p
compliance "0.6.1, 720p bitrate remembered"

step "the fix: without a reload"
set_input 1
compliance "0.6.1, no reload"
