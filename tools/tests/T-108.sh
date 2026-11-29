# T-108: component fixes from the component deep test (suite 0.4.1).
# 1. v4l2-compliance on component: two G/S_CTRL failures (the bitrate
#    range was not updated after VIDIOC_S_DV_TIMINGS).
# 2. The green cable pulled while capturing at 576p: nothing detected, the
#    stream went on with the last picture frozen. Now "signal lost" is
#    logged when the poll shows no signal; the polled timing values are
#    logged (debug) to see what the front end reports with a cable out.
# Needs: a 60 Hz (NTSC) and a 50 Hz (PAL) source on component.
INST="$REPO/install-driver.sh"
# "signal lost" is what the pulls must log here, not a failure.
DMESG_BAD=${DMESG_BAD#signal lost|}
D=$DEV
VSTOP=/tmp/gchd-viewer-stop
viewer_start() { rm -f $VSTOP; ( while [ ! -e $VSTOP ]; do ffplay -loglevel error -autoexit -window_title "$1" -f mpegts $D >/dev/null 2>&1; sleep 1; done ) & VIEWER=$!; sleep 3; }
viewer_stop() { touch $VSTOP; pkill -f "window_title Elgato" 2>/dev/null; wait $VIEWER 2>/dev/null; sleep 2; }

# pull WHAT MODE: a cable pulled while capturing, with the window.
pull() {
	sudo dmesg -C
	viewer_start "Elgato component"
	prompt "The window 'Elgato component' shows the $2 source. Pull $1, wait 5 s, put it back, and wait until the picture is back (close the window if it stays frozen; it reopens)."
	sleep 3
	expect "signal lost logged" "input 1: signal lost" sh -c "sudo dmesg | grep elgato_gchd"
	expect "source found again after the loss" "signal lost.*signal detected: input=1" sh -c "sudo dmesg | grep elgato_gchd | tr '\n' ' '"
	log "--- polled timing values while capturing"
	sudo dmesg | grep -E "component poll|signal lost|signal detected|source mode changed|output now" >> "$LOG"
	viewer_stop
	confirm "While the cable was out, the window showed a black picture (not the last picture frozen)?"
	confirm "The picture came back by itself after the cable was put back?"
}

step "install"
run sudo rmmod elgato_gchd
run bash "$INST" --core --yes --in-terminal < /dev/null
prompt "Connect the 60 Hz (NTSC) source to the component input and set it to 720p (or 1080i). Unplug the Elgato and plug it in again; wait 5 s."
set_input 1
set_fmt 1920 1080
viewer_start "Elgato component"
prompt "The window 'Elgato component' should show the source (check it does). The window closes when you press Enter."
viewer_stop

step "v4l2-compliance on component"
run sh -c "v4l2-compliance -d $D > /tmp/gchd-compliance.txt 2>&1"
cat /tmp/gchd-compliance.txt >> "$LOG"
expect "v4l2-compliance: 0 failures" "Failed: 0" grep -E "^Total" /tmp/gchd-compliance.txt

step "green cable pulled while capturing (60 Hz)"
pull "the green (Y) component cable" "60 Hz"
step "all three video cables pulled while capturing (60 Hz)"
pull "all three video cables (green, blue, red; leave the audio)" "60 Hz"

step "green cable pulled while capturing (50 Hz)"
viewer_start "Elgato component"
prompt "Connect the 50 Hz (PAL) source to the component input, set it to 576p, and wait until the window 'Elgato component' shows it. The window closes when you press Enter."
viewer_stop
pull "the green (Y) component cable" "50 Hz"
