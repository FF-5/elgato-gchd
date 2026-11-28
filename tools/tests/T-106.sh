# T-106 (with T-105), third run: "signal lost" logged once when the cable
# is pulled while capturing (the mode worker's polls; before, only when
# the reconfiguration coincided). Passed: kept running between captures,
# 60 captures, driver reloads, replug, the composite deep test except
# this message.
# Needs: a PAL source on composite.
INST="$REPO/install-driver.sh"
D=$DEV
P=/sys/module/elgato_gchd/parameters/debug
VSTOP=/tmp/gchd-viewer-stop
viewer_start() { rm -f $VSTOP; ( while [ ! -e $VSTOP ]; do ffplay -loglevel error -autoexit -window_title "$1" -f mpegts $D >/dev/null 2>&1; sleep 1; done ) & VIEWER=$!; sleep 3; }
viewer_stop() { touch $VSTOP; pkill -f "window_title Elgato" 2>/dev/null; wait $VIEWER 2>/dev/null; sleep 2; }
grab() { timeout -k 3 "$1" head -c 30000000 < "$D" > "$2" 2>/dev/null; }

step "install"
run sudo rmmod elgato_gchd
run bash "$INST" --core --yes --in-terminal < /dev/null
prompt "PAL source on composite. Unplug the Elgato and plug it in again; wait 5 s."
set_input 2
run v4l2-ctl -d $D -v width=720,height=480,pixelformat=MPEG

for n in 1 2 3; do
	step "cable pulled while capturing ($n)"
	sudo dmesg -C
	viewer_start "Elgato composite"
	prompt "The window 'Elgato composite' shows the source. Pull the composite video cable, wait 5 s, put it back, and wait until the picture is back."
	sleep 2
	expect "signal lost logged once" "^1$" sh -c "sudo dmesg | grep -c 'input 2: signal lost'"
	expect "source found again" "signal detected: input=2|analog mode now 576i" sh -c "sudo dmesg | grep elgato_gchd"
	viewer_stop
	confirm "The picture came back by itself?"
done
