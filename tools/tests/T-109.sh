# T-109, second run. First run: the control, its level in the stream and
# the conversion of 0.5 settings files and profiles passed; the frame rate
# was asked before any capture (no source detected yet: the last one seen
# was reported); no window to set the PS3; help texts shortened.
# T-109: "H.264 Level 3.1" instead of "Allow 50/60 fps" (inverse sense),
# inactive where it has no effect; help for every setting in the settings
# window, the text menu and OBS (0.6.0).
# Needs: a component source that outputs 720p and 1080i (the PS3); OBS
# with the plugin (installed by this test).
INST="$REPO/install-driver.sh"
D=$DEV
PDIR=${XDG_CONFIG_HOME:-$HOME/.config}/elgato-gchd/profiles
CONF=/etc/modprobe.d/elgato-gchd-settings.conf
l31() { v4l2-ctl -d $D -C h_264_level_3_1 | sed 's/.*: *//'; }
l31_state() { v4l2-ctl -d $D -l | grep -E '^ *h_264_level_3_1 ' | grep -q 'flags=[^ ]*inactive' && echo inactive || echo active; }
# level FILE: the H.264 level of a stream; grab FILE: 10 s of the stream.
level() { ffprobe -v error -select_streams v:0 -show_entries stream=level -of csv=p=0 "$1" | head -1; }
grab() { timeout -k 3 10 head -c 40000000 < $D > "$1" 2>/dev/null; true; }
VSTOP=/tmp/gchd-viewer-stop
viewer_start() { rm -f $VSTOP; ( while [ ! -e $VSTOP ]; do ffplay -loglevel error -autoexit -window_title "$1" -f mpegts $D >/dev/null 2>&1; sleep 1; done ) & VIEWER=$!; sleep 3; }
viewer_stop() { touch $VSTOP; pkill -f "window_title Elgato" 2>/dev/null; wait $VIEWER 2>/dev/null; sleep 2; }
# ps3 MODE: the PS3 set to MODE with the window open, then the source
# detected (DV timings of MODE's lines).
ps3() {
	viewer_start "Elgato component"
	prompt "A window 'Elgato component' shows the PS3. Set the PS3's output to $1 and wait until the window shows it (close the window if it freezes; it reopens). The window closes when you press Enter."
	viewer_stop
	grab /tmp/t109-detect.ts
	expect "source detected: ${1%[ip]*} lines" "Active height: ${1%[ip]*}" v4l2-ctl -d $D --get-dv-timings
}
reload() { sudo rmmod elgato_gchd; sleep 1; sudo modprobe elgato_gchd; sleep 3; set_input 1 >/dev/null; sleep 3; }

step "install (driver, settings programs, OBS plugin)"
run sudo rmmod elgato_gchd
run bash "$INST" --all --yes --in-terminal < /dev/null
expect "driver 0.6.0" "^0\.6\.0" cat /sys/module/elgato_gchd/version
prompt "Connect the PS3 to component. Unplug the Elgato and plug it in again; wait 5 s."
set_input 1
set_fmt 1920 1080
ps3 720p

step "the control"
expect "control h_264_level_3_1 (bool, default 0)" "h_264_level_3_1 .*\(bool\).*default=0" v4l2-ctl -d $D -l
expect "no allow_50_60_fps any more" "^0$" sh -c "v4l2-ctl -d $D -l | grep -c allow_50_60_fps"
expect "active with 720p" "^active$" l31_state
set_ctrl h_264_level_3_1=1
expect "frame rate reported with level 3.1: the source's (60)" "Frames per second: (60|59\.9)" v4l2-ctl -d $D --get-parm
set_fmt 1920 1080
grab /tmp/t109-on.ts
expect "level 3.1 on: H.264 level 31 in the stream" "^31$" level /tmp/t109-on.ts
set_ctrl h_264_level_3_1=0
grab /tmp/t109-off.ts
expect "level 3.1 off: H.264 level 40 in the stream" "^40$" level /tmp/t109-off.ts

step "settings files and profiles of 0.5 (Allow 50/60 fps, inverse)"
run sudo cp -a $CONF /tmp/gchd-settings.conf.bak
run sudo sh -c "sed -i 's/ level31=[0-9]*//; s/\$/ allow_5060=0/' $CONF"
run cat $CONF
reload
expect "allow_5060=0 of a 0.5 settings file loads as level 3.1 on" "^1$" l31
set_ctrl h_264_level_3_1=0
sleep 1
expect "the settings file now has level31=0" "level31=0" cat $CONF
mkdir -p "$PDIR"
printf '# elgato-gchd profile 1\ninput=1\noutput=0\nallow_50_60_fps=0\n' > "$PDIR/T-109 old.conf"
run gchd-profile -d $D load "T-109 old"
expect "a 0.5 profile with allow_50_60_fps=0 loads as level 3.1 on" "^1$" l31
run gchd-profile -d $D save "T-109 new" --replace
expect "a new profile holds h_264_level_3_1=1" "^h_264_level_3_1=1" cat "$PDIR/T-109 new.conf"
rm -f "$PDIR/T-109 old.conf" "$PDIR/T-109 new.conf"
set_ctrl h_264_level_3_1=0

step "inactive where it has no effect"
ps3 1080i
expect "inactive with 1080i" "^inactive$" l31_state
ps3 720p
expect "active again with 720p" "^active$" l31_state

step "settings window"
prompt "Open the settings window (System > Preferences > Hardware > Elgato Game Capture HD, or run gchd-settings-gui). Input: Component, the PS3 at 720p."
confirm "Every setting's name has a small help icon, and resting the mouse on it shows a help text?"
confirm "The help texts are short and clear ('H.264 Level 3.1': playable on older devices)?"
prompt "Switch 'H.264 Level 3.1' on in the window."
sleep 2
expect "the window switched the control on" "^1$" l31
ps3 1080i
prompt "Look at the settings window (it updates within 2 s)."
confirm "'H.264 Level 3.1' is hidden in the window with 1080i?"
ps3 720p
prompt "Switch 'H.264 Level 3.1' off in the window and close it."
sleep 2
expect "the window switched the control off" "^0$" l31

step "text menu"
prompt "In a terminal run gchd-settings. Open 'H.264 Level 3.1', read the text, choose Off, then Quit."
confirm "The text menu shows 'H.264 Level 3.1' with a help text in its menu?"

step "OBS"
prompt "Open OBS, open the properties of the Elgato Game Capture HD source (component, 720p)."
confirm "Every property has OBS's help icon and resting the mouse on it shows a help text, 'H.264 Level 3.1' too?"
prompt "Switch 'H.264 Level 3.1' on in the properties, wait 2 s."
sleep 1
expect "OBS switched the control on" "^1$" l31
prompt "Set the PS3 to 1080i and wait until OBS's preview shows it; close and open the properties again."
confirm "'H.264 Level 3.1' is hidden in the properties with 1080i?"
prompt "Set the PS3 back to 720p and wait until OBS's preview shows it; switch 'H.264 Level 3.1' off in the properties, close OBS."
sleep 1
expect "OBS switched the control off" "^0$" l31
