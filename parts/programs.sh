# SPDX-License-Identifier: GPL-2.0
# shellcheck shell=bash
# The programs: settings window (gchd-settings-gui), text menu
# (gchd-settings), OBS plugin, installer. The tester uses the program as
# told; the suite checks the result through the driver. They run on the
# composite input (a source there gives the OBS cases a picture; the
# settings themselves need none).

PROFILE_DIR=${XDG_CONFIG_HOME:-$HOME/.config}/elgato-gchd/profiles
PNAME="Suite test"
# The test profile's file (removed before a save case and checked after a
# delete).
pfile() { echo "${PROFILE_DIR:?}/${PNAME:?}.conf"; }
pfile_rm() { rm -f -- "$(pfile)"; }

# A program's start: composite, the settings at their defaults.
p_setup() {
	input 2
	size 720 480
	ctl brightness=0,contrast=0,saturation=0,hue=0,analog_audio_gain_db=0,stretch_sd_input=0
	ctl video_bitrate_mode=1,video_bitrate=11250000
	unset "HAVE[psrc]"
	have psrc "Is a source (switched on) connected to the composite input?"
}
# in_range VALUE LO HI: VALUE between LO and HI.
in_range() { awk -v v="$1" -v a="$2" -v b="$3" 'BEGIN { exit !(v >= a && v <= b) }'; }
# vcheck CONTROL LO HI TITLE: the control's value between LO and HI.
vcheck() {
	local x
	x=$(v "$1")
	if [ -n "$x" ] && in_range "$x" "$2" "$3"; then result PASS "$4 ($1 $x)"
	else result FAIL "$4 ($1 ${x:-none}, expected $2 to $3)"; fi
}
# pcheck_deleted: the test profile is gone.
pcheck_deleted() {
	if [ -e "$(pfile)" ]; then result FAIL "profile deleted"; else result PASS "profile deleted"; fi
}

# ------------------------------------------------------------ settings window

w_setup() {
	p_setup
	unset "HAVE[gui]"
	if command -v gchd-settings-gui >/dev/null; then HAVE["gui"]=1; else
		HAVE["gui"]=0; say "${R}The settings window (gchd-settings-gui) is not installed: its cases are skipped.${N}"; fi
	[ "${HAVE["gui"]}" = 1 ] || return 0
	prompt "Open the settings window from the system menu (Preferences > Hardware > Elgato Game Capture HD; in some desktops under Settings). Keep it open for the next steps."
}
w_open() {
	needs gui || return
	confirm "The window 'Elgato Game Capture HD' is open and shows the device and Input: Composite?"
}
w_input() {
	needs gui || return
	prompt "In the window choose Input: S-Video."
	sleep 2
	expect "input S-video set by the window" "^3$" cur_input
	prompt "Choose Input: Composite again."
	sleep 2
	expect "input composite set by the window" "^2$" cur_input
}
w_size() {
	needs gui || return
	prompt "Choose Output size: 640x480."
	sleep 2
	expect "640x480 set by the window" "^640x480$" cur_size
	prompt "Choose the first output size (720x480 NTSC / 720x576 PAL)."
	sleep 2
	expect "720x480/576 set by the window" "^720x(480|576)$" cur_size
}
w_bitrate() {
	needs gui || return
	prompt "Move the Bitrate slider to about 6.00 Mbit/s (it shows VBR)."
	sleep 2
	expect "VBR set by the window" "^0$" v video_bitrate_mode
	vcheck video_bitrate 10000000 14000000 "about 6.00 Mbit/s average (12 Mbit/s)"
	prompt "Move the Bitrate slider to the right end (CBR)."
	sleep 2
	expect "CBR set by the window" "^1$" v video_bitrate_mode
	vcheck video_bitrate 11250000 11250000 "the highest, 11.25 Mbit/s"
}
w_stretch() {
	needs gui || return
	prompt "Switch 'Stretch SD input' on."
	sleep 2
	expect "stretch on" "^1$" v stretch_sd_input
	prompt "Switch it off again."
	sleep 2
	expect "stretch off" "^0$" v stretch_sd_input
}
w_picture() {
	needs gui || return
	prompt "Move Brightness to about +50 and Audio gain to about +6 dB."
	sleep 2
	vcheck brightness 40 60 "brightness about +50"
	vcheck analog_audio_gain_db 4 8 "audio gain about +6"
	prompt "Press 'Reset picture'."
	sleep 2
	expect "picture reset" "^0$" v brightness
	ctl analog_audio_gain_db=0
}
w_follow() {
	needs gui || return
	ctl brightness=-40
	sleep 3
	confirm "The window shows Brightness -40 (changed by another program)?"
	ctl brightness=0
}
w_hidden() {
	needs gui || return
	confirm "With composite the window shows 'Stretch SD input' and hides 'H.264 Level 3.1' and 'HDMI color range'?"
}
w_help() {
	needs gui || return
	confirm "Resting the mouse on a setting's name, and on its control (slider, list, switch), shows a short help?"
}
w_profiles() {
	needs gui || return
	pfile_rm
	ctl brightness=12
	prompt "Press Save, enter the name '$PNAME' and save."
	sleep 1
	expect "profile saved" "^brightness=12$" grep -x "brightness=12" "$(pfile)"
	ctl brightness=0
	prompt "Choose '$PNAME' in the Profile list and press Load."
	sleep 2
	expect "profile loaded" "^12$" v brightness
	prompt "Choose '$PNAME' and press Delete (answer the question)."
	sleep 1
	pcheck_deleted
	ctl brightness=0
}
w_unplug() {
	needs gui || return
	prompt "Unplug the Elgato's USB cable and look at the window."
	confirm "The window says no device is found, and its settings are grayed out?"
	prompt "Plug it in again and wait 5 s."
	wait_dev 20 || { result FAIL "device not back"; return; }
	sleep 3
	confirm "The window shows the device again and its settings can be changed?"
	prompt "Close the window."
}

part window "Settings window" w_setup
tcase window fast "opens with the device" w_open
tcase window fast "input set by the window" w_input
tcase window fast "output size set by the window" w_size
tcase window fast "bitrate set by the window" w_bitrate
tcase window deep "stretch set by the window" w_stretch
tcase window deep "picture and audio gain, reset" w_picture
tcase window deep "follows changes by other programs" w_follow
tcase window deep "settings of other inputs hidden" w_hidden
tcase window deep "help" w_help
tcase window deep "profiles: save, load, delete" w_profiles
tcase window deep "device unplugged and back" w_unplug

# ------------------------------------------------------------ text menu

m_setup() {
	p_setup
	unset "HAVE[tmenu]"
	if command -v gchd-settings >/dev/null; then HAVE["tmenu"]=1; else
		HAVE["tmenu"]=0; say "${R}The text menu (gchd-settings) is not installed: its cases are skipped.${N}"; fi
	[ "${HAVE["tmenu"]}" = 1 ] || return 0
	prompt "Open a second terminal and run: gchd-settings   Keep it open for the next steps."
}
m_input() {
	needs tmenu || return
	prompt "In the text menu choose Input, then S-Video."
	sleep 2
	expect "input S-video set by the menu" "^3$" cur_input
	prompt "Choose Input, then Composite."
	sleep 2
	expect "input composite set by the menu" "^2$" cur_input
}
m_size() {
	needs tmenu || return
	prompt "Choose Output size, then 640x480."
	sleep 2
	expect "640x480 set by the menu" "^640x480$" cur_size
	prompt "Choose Output size, then the first one (720x480 / 720x576)."
	sleep 2
	expect "720x480/576 set by the menu" "^720x(480|576)$" cur_size
}
m_bitrate() {
	needs tmenu || return
	prompt "Choose Bitrate and enter 6.00."
	sleep 2
	expect "VBR set by the menu" "^0$" v video_bitrate_mode
	vcheck video_bitrate 11900000 12100000 "6.00 Mbit/s average (12 Mbit/s)"
	ctl video_bitrate_mode=1,video_bitrate=11250000
}
m_settings() {
	needs tmenu || return
	prompt "Choose Stretch SD input, then On. Then Picture, Brightness, and enter 25."
	sleep 2
	expect "stretch on" "^1$" v stretch_sd_input
	expect "brightness 25" "^25$" v brightness
	ctl stretch_sd_input=0,brightness=0
	confirm "The menu shows no 'H.264 Level 3.1' and no 'HDMI color range' with composite, and the Stretch menu has a short help text?"
}
m_profiles() {
	needs tmenu || return
	pfile_rm
	ctl brightness=12
	prompt "Choose Profiles, Save, a new profile, name '$PNAME'."
	sleep 1
	expect "profile saved" "^brightness=12$" grep -x "brightness=12" "$(pfile)"
	ctl brightness=0
	prompt "Choose Profiles, Load, '$PNAME'."
	sleep 2
	expect "profile loaded" "^12$" v brightness
	prompt "Choose Profiles, Delete, '$PNAME' (answer the question). Then Quit the menu."
	sleep 1
	pcheck_deleted
	ctl brightness=0
}

part menu "Text menu" m_setup
tcase menu fast "input set by the menu" m_input
tcase menu fast "output size set by the menu" m_size
tcase menu fast "bitrate set by the menu" m_bitrate
tcase menu deep "stretch, picture; settings of other inputs hidden" m_settings
tcase menu deep "profiles: save, load, delete" m_profiles

# ------------------------------------------------------------ OBS plugin

o_setup() {
	p_setup
	unset "HAVE[obs]"
	if command -v obs >/dev/null && [ -e "$HOME/.config/obs-studio/plugins/obs-elgato-gchd" ]; then HAVE["obs"]=1; else
		HAVE["obs"]=0; say "${R}OBS or the plugin (installer: --obs) is not installed: its cases are skipped.${N}"; fi
	[ "${HAVE["obs"]}" = 1 ] || return 0
	prompt "Start OBS. Add a source 'Elgato Game Capture HD' (or use one you have), open its properties and choose Input: Composite. Keep OBS open for the next steps."
}
o_picture() {
	needs obs psrc || return
	confirm "OBS shows the composite source's picture, with sound?"
}
o_input() {
	needs obs || return
	prompt "In the source's properties choose Input: S-Video, wait 2 s."
	sleep 1
	expect "input S-video set by OBS" "^3$" cur_input
	prompt "Choose Input: Composite again, wait 2 s."
	sleep 1
	expect "input composite set by OBS" "^2$" cur_input
}
o_size() {
	needs obs || return
	prompt "Choose Output size: 640x480, wait 2 s."
	sleep 1
	expect "640x480 set by OBS" "^640x480$" cur_size
	prompt "Choose the first output size (720x480 NTSC / 720x576 PAL), wait 2 s."
	sleep 1
	expect "720x480/576 set by OBS" "^720x(480|576)$" cur_size
}
o_bitrate() {
	needs obs || return
	prompt "Set Bitrate to 6.00 (type it in the field next to the slider), wait 2 s."
	sleep 1
	expect "VBR set by OBS" "^0$" v video_bitrate_mode
	vcheck video_bitrate 11900000 12100000 "6.00 Mbit/s average (12 Mbit/s)"
	prompt "Set Bitrate to 11.25, wait 2 s."
	sleep 1
	expect "CBR set by OBS" "^1$" v video_bitrate_mode
}
o_settings() {
	needs obs || return
	prompt "Set Brightness to 30 and switch 'Stretch SD input' on, wait 2 s."
	sleep 1
	expect "brightness 30 set by OBS" "^30$" v brightness
	expect "stretch on set by OBS" "^1$" v stretch_sd_input
	prompt "Set Brightness to 0 and switch Stretch off, wait 2 s."
	sleep 1
	expect "brightness 0" "^0$" v brightness
	expect "stretch off" "^0$" v stretch_sd_input
}
o_follow() {
	needs obs || return
	ctl brightness=-40
	prompt "Close the properties and open them again."
	confirm "The properties show Brightness -40 (changed by another program)?"
	ctl brightness=0
	prompt "Close the properties and open them again (Brightness 0)."
}
o_help() {
	needs obs || return
	confirm "Each property has OBS's help icon, and resting the mouse on it shows a short help?"
}
o_profiles() {
	needs obs || return
	pfile_rm
	ctl brightness=12
	prompt "Close the properties and open them again (Brightness 12). In 'Profiles' type the name '$PNAME' and press Save."
	sleep 1
	expect "profile saved" "^brightness=12$" grep -x "brightness=12" "$(pfile)"
	ctl brightness=0
	prompt "Close the properties and open them again (Brightness 0). Choose '$PNAME' and press Load."
	sleep 2
	expect "profile loaded" "^12$" v brightness
	prompt "Choose '$PNAME' and press Delete (answer the question)."
	sleep 1
	pcheck_deleted
	ctl brightness=0
}
o_signal() {
	needs obs psrc || return
	prompt "Close the properties. Pull the yellow video cable from the composite input and look at OBS for 5 s."
	confirm "OBS shows a black picture while the cable is out (not the last picture frozen)?"
	prompt "Put the cable back and wait until the picture is back."
	confirm "The picture came back by itself in OBS?"
	prompt "Close OBS."
}

part obs "OBS plugin" o_setup
tcase obs fast "picture" o_picture
tcase obs fast "input set by OBS" o_input
tcase obs fast "output size set by OBS" o_size
tcase obs fast "bitrate set by OBS" o_bitrate
tcase obs deep "picture setting and stretch set by OBS" o_settings
tcase obs deep "follows changes by other programs" o_follow
tcase obs deep "help" o_help
tcase obs deep "profiles: save, load, delete" o_profiles
tcase obs deep "signal lost: black picture, back by itself" o_signal

# ------------------------------------------------------------ installer

INST_DIR=
i_setup() {
	local d
	INST_DIR=
	for d in "${REPO_DIR:-}" "$HOME/elgato-gchd"; do
		[ -n "$d" ] && [ -f "$d/install-driver.sh" ] && { INST_DIR=$d; break; }
	done
	unset "HAVE[inst]"
	if [ -n "$INST_DIR" ]; then HAVE["inst"]=1; say "installer: $INST_DIR/install-driver.sh"; else
		HAVE["inst"]=0; say "${R}No driver source folder with install-driver.sh (~/elgato-gchd or --repo DIR): the installer cases are skipped.${N}"; fi
}
inst() { log "\$ bash $INST_DIR/install-driver.sh $*"; bash "$INST_DIR/install-driver.sh" "$@" --in-terminal < /dev/null >> "$LOG" 2>&1; }
src_version() { sed -n 's/^PACKAGE_VERSION="\(.*\)"/\1/p' "$INST_DIR/src/driver/dkms.conf"; }
# i_files: 1 when the files of every part are installed (missing ones
# are logged).
i_files() {
	local f ok=1
	for f in /etc/udev/rules.d/*elgato-gchd*.rules /usr/local/bin/gchd-profile /usr/local/bin/gchd-settings \
		/usr/local/bin/gchd-settings-gui /usr/local/share/applications/elgato-gchd-settings.desktop \
		"$HOME/.config/obs-studio/plugins/obs-elgato-gchd"; do
		[ -e "$f" ] || { ok=0; log "missing: $f"; }
	done
	echo $ok
}
i_update() {
	needs inst || return
	ctl brightness=15
	if inst --all --yes; then result PASS "installer (update, every part): finished"; else result FAIL "installer: failed (see the log)"; return; fi
	expect "driver of the source folder loaded" "^$(src_version)$" driver_version
	expect "files of every part installed" "^1$" i_files
	expect "menu entry in Preferences > Hardware" "Categories=Settings;HardwareSettings;" cat /usr/local/share/applications/elgato-gchd-settings.desktop
	wait_dev 20 || { result FAIL "device not back after the update"; return; }
	sleep 2
	expect "settings kept by the update" "^15$" v brightness
	ctl brightness=0
}
i_uninstall() {
	needs inst || return
	if ! ls "$INST_DIR"/firmware/GameCaptureSetup*.msi >/dev/null 2>&1; then
		result SKIP "needs Elgato's GameCaptureSetup*.msi in $INST_DIR/firmware (to install the firmware again)"
		return
	fi
	if inst --uninstall --yes; then result PASS "uninstall: finished"; else result FAIL "uninstall: failed (see the log)"; fi
	expect "driver removed" "^0$" sh -c "lsmod | grep -c '^elgato_gchd '"
	expect "firmware removed" "^0$" sh -c "ls /lib/firmware/gchd 2>/dev/null | wc -l"
	expect "programs removed" "^0$" sh -c "ls /usr/local/bin/gchd-* /usr/local/share/applications/elgato-gchd-settings.desktop 2>/dev/null | wc -l"
	expect "OBS plugin removed" "^0$" sh -c "ls -d $HOME/.config/obs-studio/plugins/obs-elgato-gchd 2>/dev/null | wc -l"
	if inst --all --yes; then result PASS "installed again (firmware extracted)"; else result FAIL "install again: failed (see the log)"; return; fi
	expect "files of every part installed" "^1$" i_files
	prompt "Unplug the Elgato and plug it in again; wait 5 s."
	wait_dev 20 || { result FAIL "device not back"; return; }
	DEV=$(find_dev)
	input 2
	capture 6 noaudio >/dev/null && result PASS "capture after the new installation"
}

part install "Installer" i_setup
tcase install fast "update: every part, settings kept" i_update
tcase install deep "uninstall (firmware too) and install again" i_uninstall
