DISCLOSURE: This was written by an LLM.

# Engage in Docker

Runs the NETGEAR Engage Controller backend in a Linux container and serves its web UI over HTTPS to any browser on the network.

**Unofficial.** This project is not affiliated with, endorsed by, or supported by NETGEAR. NETGEAR and Engage are trademarks of NETGEAR, Inc. NETGEAR supports Engage only as a Windows or macOS desktop app.

## What this repo contains, and what it doesn't

The repo has only build scripts and configuration. It contains no NETGEAR software. When you build the image, the Dockerfile downloads the Windows Engage package from NETGEAR's site (or uses a copy you downloaded) and takes the Java backend, web frontend and firmware files from it, unchanged.

- **Build the image yourself, from your own download.** Don't push built images to a public registry or share them; they contain NETGEAR's software.
- **NETGEAR's terms apply to your use of Engage.** Read [NETGEAR's Terms and Conditions](https://www.netgear.com/about/terms-and-conditions/) before you build. Section 17.1 describes the software as licensed for personal, non-commercial use; check with NETGEAR before using it for business.
- The MIT license in [LICENSE](LICENSE) covers this repo's files only, not NETGEAR software.

## How it works

The Engage desktop app is an Electron window around a Java backend (`engage.jar`). The image runs that jar on a Linux Java 21 runtime without the Electron window.

- The backend listens only on 127.0.0.1. It accepts requests whose User-Agent carries a token it's given at launch, which the desktop window normally supplies.
- The entrypoint starts the backend with a fresh random token the same way the desktop app does, and runs Caddy in front of it. Caddy serves HTTPS on port 8443 and supplies the token on each request, so only Caddy can reach the backend.
- Engage's own admin login protects the UI, exactly as in the desktop app.
- On Linux, the backend switches to a mode built for NETGEAR's Align appliance, which depends on the appliance's own software; first-run setup fails without it. The entrypoint starts the backend reporting macOS, so it runs the same desktop mode as Engage on a Mac. Two small scripts stand in for the macOS commands that mode calls: `arp` prints the ARP table in macOS's format, and `networksetup` prints nothing.

## Requirements

- A Linux host (x86-64 or arm64) with Docker and the Compose plugin.
- About 2 GB of disk for the image.
- A network connection on the same layer-2 segment as the switches and access points you want to manage.

## Run

```bash
docker compose up -d --build
```

Open `https://<linux-host>:8443/` and accept the self-signed certificate. The first visit opens Engage's setup, where you set the admin password, create a site and pick the network interface.

On the Network Setup step, pick the mode that matches how the host's interface gets its address. Engage can't tell DHCP from static on Linux, so every interface appears under all three modes.

```bash
docker compose logs -f
```

Optional settings go in `.env`; see `.env.example`.

## Networking

Engage finds devices with broadcast and multicast (mDNS) on the local segment, so it needs a real presence on that network. Docker's default bridge network hides it behind NAT, and discovery fails. There are two options.

### Host networking (default)

`compose.yaml` uses `network_mode: host`. The container shares the host's interfaces and address.

| Port | Listens on | What |
|------|-----------|------|
| 8443 | `HTTPS_LISTEN` (default all interfaces) | Caddy, the URL you open |
| 8090 | 127.0.0.1 | Engage backend; moves to the next free port if 8090 is taken |

Engage's "Static IP Address + DHCP Server" mode needs to bind UDP port 67. The container runs as a non-root user, so this mode doesn't work with host networking.

### Its own IP address (macvlan)

`compose.macvlan.yaml` gives the container its own MAC and IP address on the LAN. Set the `MACVLAN_*` values in `.env`, then:

```bash
docker compose -f compose.yaml -f compose.macvlan.yaml up -d --build
```

Open `https://<MACVLAN_IP>/`. In this mode:

- The container has its own ports, so 8090 can't clash with the host, and HTTPS uses port 443.
- The DHCP server mode can bind port 67.
- In Engage's setup, choose "Static IP Address", because Docker assigns the address.
- The Docker host itself can't reach the container's address. This is a Linux macvlan limitation; other machines on the LAN can. Adding a macvlan interface on the host fixes it if you need it.
- The parent interface must accept extra MAC addresses. Wired Ethernet usually does; Wi-Fi usually doesn't, and some switches limit MACs per port.

## Data

| Volume | Holds |
|--------|-------|
| `data` | H2 database and settings |
| `images` | Uploaded images |
| `logs` | Backend logs |
| `certs` | Self-signed certificate for the HTTPS proxy |

Back up the `data` volume to keep your sites and devices. `docker compose down -v` deletes it.

To use your own certificate, put `cert.pem` and `key.pem` in the `certs` volume and restart.

## Upgrading Engage

The in-app "update Engage" button needs the desktop app and doesn't work here. Rebuild with the new version instead:

```bash
ENGAGE_VERSION=2.6.3.5 docker compose up -d --build
```

The build downloads `Engage-Windows-V<version>.zip` from NETGEAR. If a zip with that name is in the repo folder, the build uses it instead. Release notes are on kb.netgear.com.

## Known gaps

- Device discovery and adoption haven't been tested against real switches yet.
- Device "launch UI" and terminal links (ports 49151 and 8081) haven't been tested.
- Features that exist only in Engage's Align appliance mode, such as its automatic database backups, aren't active. Back up the `data` volume instead.
