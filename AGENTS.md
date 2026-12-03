# Engage in Docker

Docker image that runs the NETGEAR Engage Controller backend (`engage.jar`) on a Linux JRE, behind Caddy. README.md covers running it, networking, the disclaimer and what the repo may contain.

## Packaging facts the build depends on

- `Netgear-Engage-<ver>.exe` in NETGEAR's Windows zip is a WinRAR SFX (RAR5, method v6). 7-Zip and Debian's unar 1.10 fail on parts of it; `unrar` works.
- The image keeps `Engage/resources/engage/` (jar, `dist/` frontend, `firmware/`) and drops the Electron shell and bundled Windows JRE.
- The desktop app's `resources/app/main.js` (plain JavaScript) shows how it launches the backend: generate `avc.jks` with keytool, run `java -jar engage.jar <token>` in `resources/engage`, poll `/ac/api/v1/init`, then open `index.html#/login?initialized=false` for first-run setup or `index.html?initialized=true` otherwise. `entrypoint.sh` and `start.html` repeat those steps.
- The backend requires `Engage <token>` in the User-Agent; Caddy supplies it. It binds 127.0.0.1 on 8090 or the next free port and writes the port to `~/Documents/Engage/tmp/p`.
- On Linux the backend runs NETGEAR's Align appliance mode: it calls the appliance's API at `localhost:5000` for interfaces, onboarding credentials, profiles and more, and first-run setup fails without it. `entrypoint.sh` passes `-Dos.name="Mac OS X"` to get the desktop mode instead. Don't remove it.
- In macOS mode, discovery runs `arp -an` (parsed in macOS's format; see the `arp` script) and `networksetup` (stubbed), plus `ifconfig -a`.
- Data lives in `~/Documents/Engage`; logs and uploaded images in the working dir.

## Rules

- Never commit NETGEAR files (zip, exe, extracted tree) or `.env`, and never publish built images. They contain NETGEAR's software.
- Don't add instructions for decompiling or modifying NETGEAR's software.
- Describe the token handling as supplying the launch argument the desktop app would. Don't call it a bypass.
- `/opt/engage` must stay owned by the `engage` user because the backend writes into its working dir.
- Keep LICENSE as the license for this repo's own files.
