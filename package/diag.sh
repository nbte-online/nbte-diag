#!/bin/sh
# diag.sh DIR - the read-only system snapshot for the nbte.online admin page: DIR/snapshot.txt.
# App Installer (Deck >= 1.4.0) starts it when the admin page lists the logs, at most every 20 s.
# Reads only: nothing here writes outside DIR. No passwords: the Wi-Fi config is not printed, only interface state.
D=${1:-/dev/shmem/diag}
mkdir -p "$D" 2>/dev/null
T="$D/snapshot.tmp"
S=/opt/sys/bin/sysetshellevo
sec() { echo; echo "=== $1"; }
{
  echo "Diag snapshot"
  date
  sec uname;    uname -a
  sec uptime;   uptime 2>/dev/null || pidin info 2>/dev/null | head -n 3
  sec "our processes"
  pidin -f an 2>/dev/null | grep -i -e nbtdeck -e deck -e netlink -e weatherd -e rcbridge -e rcdash -e hudtach \
      -e playnav -e heroswap -e mm-ipod -e carplay -e hostapd -e dhcp -e ppp -e slip -e hmi
  sec mounts;   mount
  sec df;       df -h 2>/dev/null || df
  sec ifconfig; ifconfig -a 2>/dev/null
  sec routes;   netstat -rn 2>/dev/null
  sec "connections (who talks to where: does the unit call BMW servers over our internet?)"
  netstat -an 2>/dev/null | head -n 200
  sec resolv;   cat /etc/resolv.conf 2>/dev/null
  sec "syset versioninfo / getstate"
  if [ -x "$S" ]; then
    { echo versioninfo; echo getstate; echo exit; } | "$S" 2>&1 | head -n 120
  fi
  # platform: where the chassis, HU generation and VIN live (roadmap T24) - file names and matching lines only
  sec "platform candidates"
  for f in /var/opt/sys/persistence /mnt/persistency /etc/version* /opt/sys/etc/*.cfg; do
    [ -e "$f" ] || continue
    grep -r -l -i -e BAUREIHE -e HMI_ID_VERSION -e VIN -e FGNR "$f" 2>/dev/null | head -n 40
  done
  sec "plugins"
  ls -l /var/opt/hmi/data/ID5/Plugins 2>/dev/null
  sec "PlayNav iAP2 hook (route data from the iPhone)"
  ls -l /opt/conn/bin/carplay/mm-ipod /dev/shmem/playnav/hook 2>&1
  pidin -f anA 2>/dev/null | grep -i mm-ipod | head -n 5
  sec "usb / serial"
  ls /dev | grep -i -e usb -e ser -e ttyACM -e en 2>/dev/null
} > "$T" 2>&1
mv -f "$T" "$D/snapshot.txt"
# the plugins' own logs sit directly in /dev/shmem (deck-app.log, hudtach-app.log, playnav-app.log, ...): the last
# 2000 lines of each into DIR, which the admin page lists (diag.conf does not list /dev/shmem as a whole)
for f in /dev/shmem/*-app.log /dev/shmem/uilab.log; do
  [ -f "$f" ] || continue
  tail -n 2000 "$f" > "$D/${f##*/}.tmp" 2>/dev/null && mv -f "$D/${f##*/}.tmp" "$D/${f##*/}"
done
# a copy that survives a restart, so the previous boot can still be read (only the last one). Flash: the first
# snapshot of a boot and then every 3rd one (the server asks every 10 min while the car is online: ~2 writes an hour)
N=$(cat "$D/.count" 2>/dev/null); N=$(( ${N:-0} + 1 )); echo "$N" > "$D/.count"
if [ "$N" = 1 ] || [ $(( N % 3 )) = 0 ]; then
  [ -d /var/opt/hmi ] && mkdir -p /var/opt/diag 2>/dev/null && cp -f "$D/snapshot.txt" /var/opt/diag/last-snapshot.txt 2>/dev/null
fi
exit 0
