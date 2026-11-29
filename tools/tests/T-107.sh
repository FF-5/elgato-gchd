# T-107, fourth run. Runs 1-3: no hang in about 430 stops (plain,
# without signal, mode changes, random settings, a 90-minute soak). Not yet
# tested alone: the TV system change while capturing that starts the PAL
# half of every deep run (all three hangs came in that half, though one
# deep run with it passed). Here, three times: NTSC capture, change to the
# PAL source while capturing, 40 automatic PAL rounds, back to NTSC while
# capturing.
# Needs: an NTSC and a PAL source for composite.
INST="$REPO/install-driver.sh"
D=$DEV
VSTOP=/tmp/gchd-viewer-stop
viewer_start() { rm -f $VSTOP; ( while [ ! -e $VSTOP ]; do ffplay -loglevel error -autoexit -window_title "$1" -f mpegts $D >/dev/null 2>&1; sleep 1; done ) & VIEWER=$!; sleep 3; }
viewer_stop() { touch $VSTOP; pkill -f "window_title Elgato" 2>/dev/null; wait $VIEWER 2>/dev/null; sleep 2; }
HANGS=0
# stop_ok CONDITION: the last stop completed; a hang is recorded, then a
# replug.
stop_ok() {
	sleep 3
	if sudo dmesg | grep -qE "not completed|stop on last close failed|not responding|could not be started"; then
		HANGS=$((HANGS + 1))
		result FAIL "device hung at the stop: $1"
		sudo dmesg | grep elgato_gchd | grep -E "not completed|failed|not responding|state" | tail -8 >> "$LOG"
		prompt "The device hung. Unplug it, wait 3 s, plug it in again; wait 5 s."
		v4l2-ctl -d $D -i 2 >/dev/null 2>&1
		v4l2-ctl -d $D -v width=720,height=480,pixelformat=MPEG >/dev/null 2>&1
		return 1
	fi
	result PASS "stop completed: $1"
}
# bg_capture / bg_stop: a capture running in the background.
bg_capture() { timeout 300 head -c 2000000000 < $D > /dev/null 2>&1 & CAPP=$!; sleep 4; }
bg_stop() { kill $CAPP 2>/dev/null; wait $CAPP 2>/dev/null; }

SIZES="720x480 640x480 480x360"
T0=$(date +%s)
i=0
# one_round: a capture with random settings, the stop checked.
one_round() {
	i=$((i + 1))
	min=$(( ($(date +%s) - T0) / 60 ))
	sz=$(echo $SIZES | tr ' ' '\n' | shuf -n1)
	w=${sz%x*}; h=${sz#*x}
	v4l2-ctl -d $D -v width=$w,height=$h,pixelformat=MPEG >/dev/null 2>&1
	if [ "$sz" = 480x360 ] || [ $((RANDOM % 2)) = 0 ]; then
		mode=0; rate=$(( (8 + RANDOM % 12) * 1000000 ))
	else
		mode=1; rate=$(( (10 + RANDOM % 2) * 1000000 ))
	fi
	st=$((RANDOM % 2)); br=$(( (RANDOM % 201) - 100 )); sa=$(( (RANDOM % 201) - 100 ))
	v4l2-ctl -d $D -c video_bitrate_mode=$mode,video_bitrate=$rate,stretch_sd_input=$st,brightness=$br,saturation=$sa >/dev/null 2>&1
	during=$((RANDOM % 3))
	long=0; [ $((i % 10)) = 0 ] && long=1
	desc="minute $min, round $i (long=$long): $sz mode=$mode rate=$rate stretch=$st brightness=$br saturation=$sa change-during=$during"
	log "$desc"
	sudo dmesg -C
	if [ $long = 1 ]; then secs=60; else secs=6; fi
	( timeout -k 3 $secs head -c 2000000000 < $D > /dev/null 2>&1 ) &
	cp=$!
	sleep 3
	case $during in
	1) v4l2-ctl -d $D -c video_bitrate=$(( (10 + RANDOM % 2) * 1000000 )) >/dev/null 2>&1 ;;
	2) v4l2-ctl -d $D -c saturation=$(( (RANDOM % 201) - 100 )) >/dev/null 2>&1 ;;
	esac
	wait $cp
	stop_ok "$desc" >/dev/null || say "hang after: $desc"
}

step "install"
run sudo rmmod elgato_gchd
run bash "$INST" --core --yes --in-terminal < /dev/null
prompt "NTSC source on composite. Unplug the Elgato and plug it in again; wait 5 s."
set_input 2

for c in 1 2 3; do
	step "cycle $c: NTSC -> PAL while capturing, 40 PAL rounds"
	v4l2-ctl -d $D -v width=720,height=480,pixelformat=MPEG >/dev/null 2>&1
	v4l2-ctl -d $D -c video_bitrate_mode=1,video_bitrate=11250000,stretch_sd_input=0,brightness=0,saturation=0 >/dev/null 2>&1
	sudo dmesg -C
	viewer_start "Elgato composite"
	prompt "Cycle $c: the window shows the NTSC source. Now change to the PAL source (connect it to composite) and wait until its picture is in the window."
	viewer_stop
	stop_ok "cycle $c: stop after the NTSC -> PAL change"
	for r in $(seq 1 40); do one_round; done
	v4l2-ctl -d $D -v width=720,height=480,pixelformat=MPEG >/dev/null 2>&1
	sudo dmesg -C
	viewer_start "Elgato composite"
	prompt "Cycle $c: the window shows the PAL source. Now change back to the NTSC source and wait until its picture is in the window."
	viewer_stop
	stop_ok "cycle $c: stop after the PAL -> NTSC change"
done
log "hangs: $HANGS"
say "Device hangs in this test: $HANGS"
run v4l2-ctl -d $D -v width=720,height=480,pixelformat=MPEG
run v4l2-ctl -d $D -c video_bitrate_mode=1,video_bitrate=11250000,stretch_sd_input=0,brightness=0,saturation=0
