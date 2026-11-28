# T-105, second run: the hue hidden (not greyed out) with a PAL source in
# the settings window, text menu and OBS plugin, also when the source
# changes while they are open; the window's title. (Passed in the first
# run: the driver's inactive flag with PAL / active with NTSC, the signal
# lost message.)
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

step "PAL source: hue hidden"
viewer_start "Elgato composite"
prompt "Connect the PAL source to composite; wait until its picture is in the window 'Elgato composite'."
expect "driver: hue inactive with PAL" "flags=[^ ]*inactive" hue_flags
viewer_stop
prompt "Open 'Elgato Game Capture HD' from the system settings menu (input Composite)."
confirm "The window's title is 'Elgato Game Capture HD' (no 'Settings'), and there is no Hue row (Brightness, Contrast, Saturation, Audio gain only)?"
prompt "Leave the window open. Start OBS (source 'Elgato Game Capture HD') and open its properties; leave them open."
confirm "OBS: no Hue slider in the properties?"
prompt "Close OBS's properties and OBS. Run gchd-settings in another terminal."
confirm "Text menu: the main menu's Picture line and the Picture menu show no hue? (Quit the menu.)"

step "source changed while the programs are open"
prompt "Keep the settings window open; start OBS again and open the source's properties."
viewer_start "Elgato composite"
prompt "Now change to the NTSC source on composite; wait until its picture is in the window 'Elgato composite', then 3 s more."
expect "driver: hue active with NTSC" "^ *hue .*value=" sh -c "v4l2-ctl -d $D -l | grep -E '^ *hue ' | grep -v inactive"
viewer_stop
confirm "The settings window shows the Hue row again by itself (without reopening it)?"
confirm "OBS's properties show the Hue slider again by itself?"
prompt "Change back to the PAL source; wait until its picture is back (about 5 s)."
confirm "The Hue row and the OBS Hue slider disappeared again by themselves?"
prompt "Close the settings window, OBS's properties and OBS."
