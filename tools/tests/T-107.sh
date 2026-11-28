# T-107: the device hangs at a stream stop (PAL source; three times in the
# suite's deep runs). Each condition separately, several times, with the
# stop checked after each: plain start/stop; a stop after the signal was
# gone for 30 s (the encoder without pictures); a stop after the source
# changed 576i <-> 288p; the same with NTSC for comparison. A hang is
# recorded with its condition, then the device is replugged.
# Needs: a PAL source (that can change to 288p) and an NTSC source on
# composite.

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

step "install"
run sudo rmmod elgato_gchd
run bash "$INST" --core --yes --in-terminal < /dev/null
prompt "PAL source (576i) on composite. Unplug the Elgato and plug it in again; wait 5 s."
set_input 2
run v4l2-ctl -d $D -v width=720,height=480,pixelformat=MPEG

step "A: PAL, 30 plain captures"
for i in $(seq 1 30); do
	sudo dmesg -C
	timeout -k 3 5 head -c 30000000 < $D > /dev/null 2>&1
	stop_ok "A PAL plain $i" >/dev/null || break
done
result PASS "A: done ($HANGS hangs so far)"

step "B: PAL, stop after 30 s without signal (5 times)"
for i in 1 2 3 4 5; do
	sudo dmesg -C
	viewer_start "Elgato composite"
	prompt "Round $i/5: the window shows the PAL source. Pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter."
	viewer_stop
	stop_ok "B PAL 30 s without signal, round $i"
done

step "C: PAL, stop after 576i <-> 288p changes (5 times)"
for i in 1 2 3 4 5; do
	sudo dmesg -C
	viewer_start "Elgato composite"
	prompt "Round $i/5: change the PAL source to 288p and back to 576i (e.g. start a game, return to the menu); when the 576i picture is back, press Enter."
	viewer_stop
	stop_ok "C PAL 576i/288p change, round $i"
done

step "D: NTSC, the same (comparison)"
prompt "Connect the NTSC source to composite instead."
for i in 1 2 3; do
	sudo dmesg -C
	viewer_start "Elgato composite"
	prompt "Round $i/3 (NTSC): pull the composite video cable, wait 30 s, put it back, wait until the picture is back, then press Enter."
	viewer_stop
	stop_ok "D NTSC 30 s without signal, round $i"
done
for i in 1 2 3; do
	sudo dmesg -C
	viewer_start "Elgato composite"
	prompt "Round $i/3 (NTSC): change the source to 240p and back to 480i; when the 480i picture is back, press Enter."
	viewer_stop
	stop_ok "D NTSC 480i/240p change, round $i"
done
for i in $(seq 1 30); do
	sudo dmesg -C
	timeout -k 3 5 head -c 30000000 < $D > /dev/null 2>&1
	stop_ok "D NTSC plain $i" >/dev/null || break
done
log "hangs: $HANGS"
say "Device hangs in this test: $HANGS"
