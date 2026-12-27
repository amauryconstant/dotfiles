#!/usr/bin/env bash
# Measure watts / temperature / throttling at several speed caps, then check that the CPU
# accepts an 87 °C ceiling. About 75 s, restores everything on exit.
# Run on AC, video and games closed:  sudo bash .thermal/calibrate.sh

set -euo pipefail
export LC_ALL=C

[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

PSTATE=/sys/devices/system/cpu/intel_pstate/max_perf_pct
RAPL=/sys/class/powercap/intel-rapl:0
THROTTLE=/sys/devices/system/cpu/cpu0/thermal_throttle/package_throttle_total_time_ms
SECONDS_PER_RUN=10

TEMP="" FAN=""
for h in /sys/class/hwmon/hwmon*; do
    case $(<"$h/name") in
    coretemp) TEMP=$h/temp1_input ;;
    thinkpad) FAN=$h/fan1_input ;;
    *) ;;
    esac
done
TCC=""
for t in /sys/class/thermal/cooling_device*/type; do
    if [[ $(<"$t") == "TCC Offset" ]]; then TCC=${t%/type}; fi
done
[[ -n $TEMP ]] || { echo "coretemp not found" >&2; exit 1; }

orig_pct=$(<"$PSTATE")
orig_offset=""
[[ -n $TCC ]] && orig_offset=$(<"$TCC/cur_state")
daemon_was_active=0
if systemctl is-active --quiet cpu-thermal.service; then
    daemon_was_active=1
    systemctl stop cpu-thermal.service
    orig_pct=$(<"$PSTATE")
    [[ -n $TCC ]] && orig_offset=$(<"$TCC/cur_state")
fi

restore() {
    local job
    for job in $(jobs -p); do kill "$job" 2>/dev/null || true; done
    echo "$orig_pct" >"$PSTATE"
    [[ -n $TCC ]] && echo "$orig_offset" >"$TCC/cur_state"
    ((daemon_was_active)) && systemctl start cpu-thermal.service
    return 0
}
trap restore EXIT
trap 'exit 130' INT TERM

run() { # label cap_pct
    local e0 e1 t0 t1 max=0 temp joules
    echo "$2" >"$PSTATE"
    e0=$(<"$RAPL/energy_uj") t0=$(<"$THROTTLE")
    timeout "$SECONDS_PER_RUN" taskset -c 0 sha256sum /dev/zero &
    timeout "$SECONDS_PER_RUN" taskset -c 1 sha256sum /dev/zero &
    for ((i = 0; i < SECONDS_PER_RUN * 2; i++)); do
        sleep 0.5
        temp=$(($(<"$TEMP") / 1000))
        ((temp > max)) && max=$temp
    done
    wait || true
    e1=$(<"$RAPL/energy_uj") t1=$(<"$THROTTLE")
    joules=$((e1 - e0))
    ((joules < 0)) && joules=$((joules + $(<"$RAPL/max_energy_range_uj")))
    printf '%-22s cap=%3s%%  avg=%3s W  max=%3s C  fan=%5s  throttled=%5s ms\n' \
        "$1" "$2" "$((joules / SECONDS_PER_RUN / 1000000))" "$max" \
        "$([[ -n $FAN ]] && cat "$FAN" || echo '?')" "$((t1 - t0))"
    sleep 5
}

[[ $(cat /sys/class/power_supply/AC/online 2>/dev/null || echo 1) == 1 ]] ||
    echo "warning: not on AC, numbers will not match plugged-in use"
echo "start: $(($(<"$TEMP") / 1000)) C, offset=${orig_offset:-none}"

for cap in 100 80 70 60; do run "current ceiling" "$cap"; done

if [[ -n $TCC ]]; then
    echo 13 >"$TCC/cur_state"
    sleep 3
    if [[ $(<"$TCC/cur_state") == 13 ]]; then
        run "87 C ceiling" 100
        echo "ceiling: accepted, still $(<"$TCC/cur_state") after the run (13 expected)"
    else
        echo "ceiling: REJECTED (reads $(<"$TCC/cur_state")) — only speed caps will work"
    fi
else
    echo "ceiling: no 'TCC Offset' device — only speed caps will work"
fi
