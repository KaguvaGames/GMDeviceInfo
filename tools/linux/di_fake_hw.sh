#!/bin/bash
# Runs the demo's autotest with made-up hardware: substitute /sys and /proc files in a private mount namespace, so only
# the game sees them. On the build VM (needs sudo): bash tools/linux/di_fake_hw.sh <case>|all [run name]
#   none     no battery, no thermal zones, no platform profile      nosys    /sys/class itself is empty
#   laptop   discharging, negative current, a mouse battery to skip, 85 C over the passive trip, low-power profile
#   usb      charging over USB-C, unknown level of a second source, cool thermal zone
#   lowmem   3 % of memory available, no PSI                        psi      heavy memory stalls
CASE=$1; N=${2:-gmdeviceinfo}; F=/tmp/di_fake/$CASE
if [ "$CASE" = all ]; then for c in none nosys laptop usb lowmem psi; do bash "$0" $c "$N"; done; exit; fi
rm -rf "$F"; mkdir -p "$F"/{power_supply,thermal,acpi,class}
put() { mkdir -p "$(dirname "$F/$1")"; printf '%s\n' "$2" > "$F/$1"; }
P=power_supply; B="$P/BAT1"; Z=thermal/thermal_zone0
MOUNTS="mount --bind $F/power_supply /sys/class/power_supply; mount --bind $F/thermal /sys/class/thermal"
meminfo() { sed "s/^MemAvailable:.*/MemAvailable:   $1 kB/" /proc/meminfo > "$F/meminfo"; MOUNTS="mount --bind $F/meminfo /proc/meminfo"; }
case $CASE in
none) ;;
nosys) MOUNTS="mount --bind $F/class /sys/class" ;;
laptop)
    put $P/AC/type Mains; put $P/AC/online 0
    put $P/A_mouse/type Battery; put $P/A_mouse/scope Device; put $P/A_mouse/capacity 99; put $P/A_mouse/status Discharging
    put $B/type Battery; put $B/present 1; put $B/capacity 37; put $B/status Discharging; put $B/temp 312
    put $B/charge_now 1850000; put $B/charge_full 5000000; put $B/current_now -925000
    put $Z/temp 85000; put $Z/trip_point_0_type critical; put $Z/trip_point_0_temp 100000
    put $Z/trip_point_1_type passive; put $Z/trip_point_1_temp 80000
    put thermal/thermal_zone1/temp 41000
    put acpi/platform_profile low-power; MOUNTS="$MOUNTS; mount --bind $F/acpi /sys/firmware/acpi" ;;
usb)
    put $P/ucsi/type USB; put $P/ucsi/online 1
    put $B/type Battery; put $B/energy_now 20000000; put $B/energy_full 50000000; put $B/power_now 15000000; put $B/status Charging
    put $Z/temp 45000; put $Z/trip_point_0_type critical; put $Z/trip_point_0_temp 105000
    put acpi/platform_profile balanced; MOUNTS="$MOUNTS; mount --bind $F/acpi /sys/firmware/acpi" ;;
lowmem) meminfo 180000; MOUNTS="$MOUNTS; mount --bind /dev/null /proc/pressure/memory" ;;
psi) put pressure $'some avg10=42.50 avg60=9.00 avg300=1.00 total=1\nfull avg10=3.20 avg60=1.00 avg300=0.10 total=1'
    MOUNTS="mount --bind $F/pressure /proc/pressure/memory" ;;
*) echo "unknown case $CASE"; exit 2 ;;
esac
echo "===== $CASE"
sudo unshare -m bash -c "$MOUNTS; exec sudo -u $USER env LXRUN_TIMEOUT=180 $(command -v lxrun) $N ${DI_RUN_ENV-GMDI_AUTOTEST=1}" </dev/null |
    grep -E "^FAIL|     (memory|battery|thermal|device|safe)|checks:|^listen|RESULT|exit code|mount"
