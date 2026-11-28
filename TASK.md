# TASK T-104 — Recovery from a device that stops responding

**Development-only file** (never merged to `master`, RULES B2).

- **Status:** done, merged into `dev` as 0.5.17 (2026-11-28)
- **Type:** driver (stage 5)
- **Branch:** `feat/device-reset` (from `dev` 0.5.16)
- **TODO items:** T-104

## Why

In the T-102 composite deep run (2026-11-28) the device stopped answering
at the end of a capture (576i, CBR): the stop sequence failed at step
'IDLE' (-5), the state read 0xffff. The driver kept it as initialized;
every later open tried the stop again (60 s, -110) and every capture
failed until the device was unplugged.

## Goal (acceptance criteria)

1. A failed stop sequence resets the device on the USB bus (as a replug):
   the driver is bound again, the next capture loads the firmware and
   uses the remembered settings.
2. At most one reset a minute (no reset loop); after that the log asks
   the user to unplug the device.
3. Nothing changes for a device that answers.

## Done so far

- `gchd_reset_unresponsive()` (core.c): `usb_queue_reset_device()` after
  a failed stop on the last close, rate-limited; README Troubleshooting.
- Build without warnings.

## Findings

- T-102 composite deep run on this branch (f05e2b7, suite 0.2.5): 62 PASS,
  7 FAIL (all of the suite; T-102 findings). No lockup in the run, no
  regression: the reset path itself not triggered (it cannot be caused on
  purpose); to watch in the suite's runs. Merged as 0.5.17.

## Hardware test (maintainer)

The lockup cannot be caused on purpose; this branch runs with the suite
(T-102), which also checks that nothing else changed:

```sh
cd ~ && git -C elgato-gchd fetch origin
mkdir -p gchd-tests && git -C elgato-gchd archive origin/tests | tar -x -C gchd-tests
bash gchd-tests/gchd-test --repo ~/elgato-gchd --branch feat/device-reset composite deep
```

If the device stops responding during the run, the log shows "device not
responding; resetting it" and the next cases go on.

## Maintainer comments

