# T-108: component fixes from the component deep test (suite 0.4.1).
# Runs 1-2 (0.5.20, 0.5.21): compliance fixed; the pull was not seen by
# the timing registers, and a black colour conversion had no effect (the
# device repeats its last picture). 0.5.23 as the Windows software
# (recording of the green cable pulled): signal flags 0x9C:2B/2A, stop,
# detection, start again; the input reports no signal meanwhile, and the
# OBS source shows black. A plain viewer (the test's window) keeps its
# last picture while no data comes.
# Needs: a 60 Hz (NTSC) and a 50 Hz (PAL) source on component; OBS with
# the Elgato Game Capture HD source.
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
	prompt "The window 'Elgato component' shows the $2 source. Pull $1 now and leave it out (the window keeps its last picture)."
	sleep 3
	expect "signal lost logged" "input 1: signal lost" sh -c "sudo dmesg | grep elgato_gchd"
	expect "input reports no signal" "no signal" v4l2-ctl -d $D --list-inputs
	prompt "Put the cable back and wait until the picture is back (close the window if it stays frozen; it reopens)."
	sleep 2
	expect "source found again after the loss" "signal lost.*signal detected: input=1" sh -c "sudo dmesg | grep elgato_gchd | tr '\n' ' '"
	log "--- signal flags and timing values while capturing"
	sudo dmesg | grep -E "component poll|signal lost|signal detected|source mode changed|output now" >> "$LOG"
	viewer_stop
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

step "green cable pulled while capturing in OBS (50 Hz)"
prompt "Open OBS with an 'Elgato Game Capture HD' source on Component showing the 576p picture (this test's window is closed now)."
prompt "Pull the green (Y) cable, wait 5 s and look at OBS, put the cable back and wait until the picture is back."
confirm "While the cable was out, OBS showed a black picture (not the last picture frozen)?"
confirm "The picture came back by itself in OBS?"
prompt "Close OBS."
