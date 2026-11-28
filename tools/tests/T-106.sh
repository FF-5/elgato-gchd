# T-106: the device stays initialized between captures (stream stopped,
# encoder loaded, no shutdown and firmware reload per capture), as the
# Windows software keeps it. Many captures in a row (the lockups came after
# many full shutdowns), a capture start without firmware reload, the
# driver reload (full shutdown on release), a replug.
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

step "first capture: boot, then kept running"
capture 6 720 576 50/1 tt
expect "first capture booted the device" "starting hardware boot/init" sudo dmesg
expect "no shutdown after the capture" "^0$" sh -c "sudo dmesg | grep -c 'hardware shutdown'"

step "60 captures in a row (no shutdown, no firmware reload)"
sudo dmesg -C
n=0; t0=$(date +%s)
for i in $(seq 1 60); do
	f=$HOME/gchd-test-logs/t106-$i.ts
	grab 4 "$f"
	[ -s "$f" ] && n=$((n + 1))
	rm -f "$f"
done
t1=$(date +%s)
log "60 captures of 4 s: $n with data, $((t1 - t0)) s"
expect "all 60 captures with data" "^60$" echo "$n"
expect "no firmware reload (no boot)" "^0$" sh -c "sudo dmesg | grep -c 'starting hardware boot/init'"
expect "no shutdown" "^0$" sh -c "sudo dmesg | grep -c 'hardware shutdown'"
expect "no failure" "^0$" sh -c "sudo dmesg | grep -cE 'failed|timeout|not responding'"

step "driver reload: full shutdown on release, boot again"
sudo dmesg -C
run sudo modprobe -r elgato_gchd
run sudo modprobe elgato_gchd
sleep 3
expect "no error on release" "^0$" sh -c "sudo dmesg | grep -c 'shutdown on driver release failed'"
echo 1 | sudo tee $P >/dev/null
set_input 2
capture 6 720 576 50/1 tt
expect "booted after the reload" "starting hardware boot/init" sudo dmesg

step "replug"
prompt "Unplug the Elgato's USB cable, wait 3 s, plug it in again; wait 5 s."
echo 1 | sudo tee $P >/dev/null
set_input 2
capture 6 720 576 50/1 tt
