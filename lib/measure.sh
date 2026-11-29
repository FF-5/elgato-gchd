# SPDX-License-Identifier: GPL-2.0
# shellcheck shell=bash
# Measurements on captured streams. Sourced by gchd-test.

# pic_stats FILE: the picture's average over its frames after the first
# 2.5 seconds (the device starts with dark pictures), from ffmpeg's
# signalstats: "YAVG SATAVG HUE YLOW YHIGH"
# (luma average, saturation average, hue average in degrees, luma 10th
# and 90th percentile).
pic_stats() {
	# Decoded from the start (seeking into the stream loses the reference
	# pictures), the first 2.5 seconds dropped by the filter. The hue is
	# the direction of the average colour (atan2 of the average V and U
	# around 128): a hue rotation turns it by the rotation, also in a
	# picture with little colour (the average of each pixel's hue does
	# not: nearly grey pixels have random hues).
	ffmpeg -v error -i "$1" -an -vf "trim=start=2.5,signalstats,metadata=print:file=-" \
		-f null - 2>/dev/null |
	awk -F= '
		/signalstats.YAVG=/   { y += $2; n++ }
		/signalstats.SATAVG=/ { s += $2 }
		/signalstats.UAVG=/   { u += $2 }
		/signalstats.VAVG=/   { v += $2 }
		/signalstats.YLOW=/   { lo += $2 }
		/signalstats.YHIGH=/  { hi += $2 }
		END {
			if (!n) exit
			h = atan2(v / n - 128, u / n - 128) * 180 / 3.14159265
			if (h < 0) h += 360
			printf "%.1f %.1f %.1f %.1f %.1f\n", y / n, s / n, h, lo / n, hi / n
		}'
}

# pstat N "STATS": field N of pic_stats (1 YAVG, 2 SATAVG, 3 HUEAVG, 4 YLOW,
# 5 YHIGH).
pstat() { echo "$2" | awk -v n="$1" '{ print $n }'; }

# hue_diff A B: the smaller angle between two hue averages (degrees).
hue_diff() { awk -v a="$1" -v b="$2" 'BEGIN { d = a - b; if (d < 0) d = -d; d = d % 360; if (d > 180) d = 360 - d; printf "%.1f", d }'; }

# level FILE: mean audio volume in dB (ffmpeg volumedetect), after the
# first second.
level() {
	ffmpeg -hide_banner -i "$1" -map 0:a -af "atrim=start=1,volumedetect" -f null - 2>&1 |
		sed -n 's/.*mean_volume: \(-*[0-9.]*\) dB.*/\1/p'
}

# aspect FILE: the stream's display aspect ratio (e.g. 4:3, 16:9).
# aspect_value RATIO: as a number (20:11 -> 1.82).
aspect_value() { echo "$1" | awk -F: '{ if ($2 > 0) printf "%.2f", $1 / $2; else print 0 }'; }
aspect() {
	ffprobe -v error -select_streams v:0 -show_entries stream=display_aspect_ratio \
		-of default=nw=1:nk=1 "$1" | head -1
}

# frame_rate FILE: the video frames per second in the stream, counted
# from the frames' time stamps (not the rate the stream signals: 720p
# with "Allow 50/60 fps" off carries 30 frames per second and signals
# 60000/1001).
frame_rate() {
	ffprobe -v error -select_streams v:0 -show_entries packet=pts_time -of csv=p=0 "$1" |
	awk -F, '$1 != "" && $1 != "N/A" { t = $1 + 0; if (!n || t < lo) lo = t; if (!n || t > hi) hi = t; n++ }
		END { if (n > 1 && hi > lo) printf "%.1f\n", (n - 1) / (hi - lo) }'
}

# picture_rate FILE: "FRAMES PICTURES" per second, after the first 2
# seconds (the encoder settling): every video frame, and those that carry
# a picture of their own (not a repeat: a frame under a tenth of the 75th
# percentile of the frame sizes is the encoder repeating the previous
# picture; a real picture of a video source, with its noise, is ten times
# larger and more).
picture_rate() {
	ffprobe -v error -select_streams v:0 -show_entries packet=pts_time,size -of csv=p=0 "$1" |
	awk -F, 'BEGIN { m = 0 } $1 != "" && $1 != "N/A" { a[m] = $1 + 0; b[m] = $2 + 0; m++ }
		END {
			if (m < 2) exit
			t0 = a[0]; for (i = 0; i < m; i++) if (a[i] < t0) t0 = a[i]
			n = 0
			for (i = 0; i < m; i++) if (a[i] >= t0 + 2) { t[n] = a[i]; s[n] = b[i]; z[n + 1] = b[i]; n++ }
			if (n < 2) exit
			asort(z); p75 = z[int(n * 0.75) + 1]
			lo = hi = t[0]; k = 0
			for (i = 0; i < n; i++) { if (t[i] < lo) lo = t[i]; if (t[i] > hi) hi = t[i]; if (s[i] >= p75 / 10) k++ }
			if (hi > lo) printf "%.1f %.1f\n", (n - 1) / (hi - lo), (k - 1) / (hi - lo)
		}'
}
