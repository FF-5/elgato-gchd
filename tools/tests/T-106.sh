# T-106, second run: the driver reload (the full shutdown on release, now
# with the device usable during the release; a device found still running
# is shut down before the boot). Passed in the first run: kept running
# between captures, 60 captures in a row, the replug.
# Needs: a PAL source on composite (the lockups were at 576i).

INST="$REPO/install-driver.sh"
D=$DEV
P=/sys/module/elgato_gchd/parameters/debug
grab() { timeout -k 3 "$1" head -c 30000000 < "$D" > "$2" 2>/dev/null; }

step "install"
run sudo rmmod elgato_gchd
run bash "$INST" --core --yes --in-terminal < /dev/null
prompt "PAL source on composite. Unplug the Elgato and plug it in again; wait 5 s."
set_input 2
run v4l2-ctl -d $D -v width=720,height=480,pixelformat=MPEG
capture 6 720 576 50/1 tt

for n in 1 2; do
	step "driver reload $n: full shutdown on release, boot again"
	sudo dmesg -C
	run sudo modprobe -r elgato_gchd
	expect "shutdown on release without error" "^0$" sh -c "sudo dmesg | grep -c 'shutdown on driver release failed\|hardware shutdown failed'"
	run sudo modprobe elgato_gchd
	sleep 3
	echo 1 | sudo tee $P >/dev/null
	set_input 2
	capture 6 720 576 50/1 tt
	expect "booted from the boot state (not still running)" "^0$" sh -c "sudo dmesg | grep -c 'device still running'"
	capture 6 720 576 50/1 tt
done
