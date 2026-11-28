# T-105: hue greyed out with a PAL source (driver flag, settings window,
# text menu, OBS plugin), active with NTSC; "signal lost" logged when the
# cable is pulled while capturing. The driver's picture and signal cases
# run in the suite (composite deep); this file covers the programs.
# Needs: a PAL and an NTSC source on composite, OBS with the plugin.

INST="$REPO/install-driver.sh"
D=$DEV
VSTOP=/tmp/gchd-viewer-stop
viewer_start() {
	rm -f $VSTOP
	( while [ ! -e $VSTOP ]; do ffplay -loglevel error -autoexit -window_title "$1" -f mpegts $D >/dev/null 2>&1; sleep 1; done ) &
	VIEWER=$!
	sleep 3
}
viewer_stop() { touch $VSTOP; pkill -f "window_title Elgato" 2>/dev/null; wait $VIEWER 2>/dev/null; sleep 2; }
hue_flags() { v4l2-ctl -d $D -l | grep -E '^ *hue '; }

step "install"
run sudo rmmod elgato_gchd
run bash "$INST" --all --yes --in-terminal < /dev/null
prompt "Unplug the Elgato and plug it in again; wait 5 s."
set_input 2
run v4l2-ctl -d $D -v width=720,height=480,pixelformat=MPEG

step "PAL source: hue inactive"
viewer_start "Elgato composite"
prompt "Connect the PAL source to composite; wait until its picture is in the window 'Elgato composite'."
expect "driver: hue inactive with PAL" "flags=[^ ]*inactive" hue_flags
viewer_stop
prompt "Open 'Elgato Game Capture HD' (system settings menu); input Composite."
confirm "Settings window: the Hue slider is greyed out and its label says 'no effect on PAL'?"
prompt "Close the window. Run gchd-settings in another terminal, open Picture."
confirm "Text menu: the Hue item says '(no effect on PAL)'? (Quit the menu.)"
prompt "Start OBS (source 'Elgato Game Capture HD'), open its properties."
confirm "OBS: the Hue slider is greyed out, named 'Hue (degrees), no effect on PAL'? (Close OBS.)"

step "signal lost logged"
mark() { N0=$(sudo dmesg | wc -l); }
viewer_start "Elgato composite"
sudo dmesg -C
prompt "Pull the composite video cable for 5 s, put it back, wait until the picture is back."
expect "signal lost logged" "input 2: signal lost" sh -c "sudo dmesg | grep elgato_gchd"
viewer_stop

step "NTSC source: hue active"
viewer_start "Elgato composite"
prompt "Connect the NTSC source to composite; wait until its picture is in the window."
expect "driver: hue active with NTSC" "^ *hue .*value=" sh -c "v4l2-ctl -d $D -l | grep -E '^ *hue ' | grep -v inactive"
viewer_stop
prompt "Open 'Elgato Game Capture HD' (input Composite)."
confirm "Settings window: the Hue slider is usable and labelled 'Hue (degrees)' without a note? (Close it.)"
