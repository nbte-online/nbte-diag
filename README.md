# Diag

[Українською](README.uk.md)

Admin-only logger for nbte.online. It lets the site admin read our apps' logs and a read-only system snapshot from a car without SSH.

- **No binary and no HMI screen.** `nbtapp.ini` has `headless=yes`. App Installer (Deck >= 1.4.0) does the work.
- **Only admins see it.** `audience=admin` hides it from everyone else in the site catalog, the car's app list and the install action. Installing it on a car is the owner's consent. Without it, Deck refuses the log requests (`NDK_LOGS 0x1A`, `NDK_LOG_READ 0x1B`).
- **`diag.conf`** lists the folders that may be served, one `root=` line each:
  - only under `/dev/shmem/`, `/var/opt/` or the HMI plugins folder;
  - files directly in the folder, `*.log *.txt *.conf *.json` only;
  - never `cloud.txt`, `clients.txt` or names with key/pass/secret/token.
  
  Deck enforces these limits itself.
- **`diag.sh DIR`** writes `DIR/snapshot.txt` (`/dev/shmem/diag`), at most every 20 s when the admin page lists the logs. It holds:
  - processes, mounts, interfaces, routes and `syset` version/state;
  - candidate files for chassis/VIN (roadmap T24).
  
  It only reads; its one write is a copy in `/var/opt/diag/last-snapshot.txt` for the previous boot: the first snapshot of a boot, then every third, to spare the flash. Wi-Fi passwords are never printed.
- **Kept on the server.** While the car is online, the site copies the logs every minute into its own storage (`cloud/diag_logs.py`), so they can be read later with the car off:
  - each time only the new part of each file is fetched;
  - a file rewritten on the car (the `*-app.log` copies, a restart) is joined after the lines already kept, or after a marker line;
  - the file list, and with it a fresh snapshot, is asked for at most every 10 min;
  - limits are 2 MB per file and 24 MB per car (older parts go first).

  Nothing changes on the car for this (Deck 1.4.0 is enough). Removing Diag stops it.
- **Site:** Admin → "Diagnostics (Diag)". Pick a car; the "Saved on the server" tab (`/api/admin/saved-logs`, `/api/admin/saved-log`) works with the car off, "Live from the car" lets you list its files, view the last 256 KB, refresh, save. Requests go through `GET /api/admin/logs?box=` and `GET /api/admin/log?box=&path=`, which check the admin role and use the car's own paired key.

**PlayNav records (0.2.1).** `diag.conf` also serves `/var/opt/playnav`: the maneuvers PlayNav could not draw and their CarPlay frames (see `apps/playnav/README.md`). PlayNav records them only while Diag is installed.

Build: `apps/diag/build.sh` stages `packages/Diag` (version in `apps/diag/VERSION`).
