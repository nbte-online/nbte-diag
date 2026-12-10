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
  
  It only reads; its one write is a copy in `/var/opt/diag/last-snapshot.txt` for the previous boot. Wi-Fi passwords are never printed.
- **Site:** Admin → "Diagnostics (Diag)". Pick a car, list its files, view the last 256 KB, refresh, save. Requests go through `GET /api/admin/logs?box=` and `GET /api/admin/log?box=&path=`, which check the admin role and use the car's own paired key.

Build: `apps/diag/build.sh` stages `packages/Diag` (version in `apps/diag/VERSION`).
