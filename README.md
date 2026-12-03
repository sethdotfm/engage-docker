DISCLOSURE: This was written by an LLM.

# Engage in Docker

This project runs the NETGEAR Engage Controller on a Linux server. You use a web browser on a different computer to operate Engage.

This project is not from NETGEAR. NETGEAR does not support it. NETGEAR and Engage are trademarks of NETGEAR, Inc.

## Before you start

### License and terms

- This repository contains only scripts and configuration files. It does not contain NETGEAR software.
- When you build the image, the build downloads the Windows Engage package from NETGEAR.
- Build the image yourself. Do not push the image to a registry. Do not give the image to other persons. The image contains NETGEAR software.
- Read the [NETGEAR Terms and Conditions](https://www.netgear.com/about/terms-and-conditions/) before you use Engage. Section 17.1 gives a license for personal, non-commercial use. Speak to NETGEAR before you use Engage for a business.
- The MIT license in [LICENSE](LICENSE) applies only to the files in this repository.

### Equipment

| Item | Requirement |
|------|-------------|
| Server | Linux, x86-64 or arm64 |
| Software | Docker Engine with the Compose plugin |
| Disk space | 2 GB for the image |
| Network | A wired connection to the same layer-2 network segment as the switches and access points |

Docker Desktop on macOS or Windows can build and start the image. But it cannot find devices on your network, because host networking does not operate there.

## Start the server

1. Get the repository:

   ```bash
   git clone https://github.com/sethdotfm/engage-docker.git
   ```

   ```bash
   cd engage-docker
   ```

2. Optional: copy the settings file. All settings in the file are off. The default settings are satisfactory for most servers.

   ```bash
   cp .env.example .env
   ```

3. Build the image and start the server. The first build downloads approximately 800 MB from NETGEAR.

   ```bash
   docker compose up -d --build
   ```

4. Make sure that the server started:

   ```bash
   docker compose logs engage | grep "open https"
   ```

   The output is similar to this line:

   ```
   Engage 2.6.3.5 backend on 127.0.0.1:8090; open https://<host>:8443/
   ```

5. On a different computer, open `https://<server-address>:8443/` in a web browser.

6. The browser shows a certificate warning. This is correct, because the server makes its own certificate. Accept the certificate.

If you already downloaded the Engage zip file from NETGEAR, put it in the repository folder before step 3. The file name must be `Engage-Windows-V<version>.zip`, for example `Engage-Windows-V2.6.3.5.zip`. The build then uses this file and does not download it.

## Do the first setup

When you open Engage for the first time, the setup wizard starts. The wizard has six steps.

| Step | Action |
|------|--------|
| 1. Engage Password | Set the password for the `admin` account. |
| 2. Site Setup | Type a site name, a site description and a site password. The description is necessary. |
| 3. Network Setup | Select the mode and the network interface. Refer to the note below. |
| 4. Wireless Setup | Type the wireless settings, or select **Skip**. |
| 5. Device Setup | Engage shows the devices that it found. You can add devices later. |
| 6. Profile Setup | Select **Finish**. |

Note: On Linux, Engage cannot see if an interface gets its address from DHCP. Because of this, all interfaces show in all three modes. Select the mode that agrees with the server configuration.

After the wizard, log in with the user name `admin` and the password from step 1.

## Network modes

Engage finds devices with broadcast and multicast (mDNS) messages. These messages do not go through the default Docker bridge network. Because of this, the container must connect directly to your network. There are two modes.

### Host networking (default)

The container uses the network interfaces and the IP address of the server. You do not have to do more configuration.

These ports must be free on the server:

| Port | Address | Use |
|------|---------|-----|
| 8443 | All interfaces (`HTTPS_LISTEN`) | The web page that you open |
| 8090 | 127.0.0.1 | The Engage backend. If 8090 is not free, Engage uses the next free port. |

The "Static IP Address + DHCP Server" mode does not operate in host networking. The container does not run as root, and it cannot use UDP port 67.

### Own IP address (macvlan)

The container gets its own MAC address and IP address on your network.

1. Copy the settings file, if you did not do this before:

   ```bash
   cp .env.example .env
   ```

2. In `.env`, remove the `#` from these lines. Then set the values for your network:

   ```bash
   MACVLAN_PARENT=eth0
   MACVLAN_SUBNET=192.168.1.0/24
   MACVLAN_GATEWAY=192.168.1.1
   MACVLAN_IP=192.168.1.50
   ```

   Use an IP address that is not in the address range of your DHCP server.

3. Start the server:

   ```bash
   docker compose -f compose.yaml -f compose.macvlan.yaml up -d --build
   ```

4. Open `https://<MACVLAN_IP>/` in a web browser.

In this mode:

- The web page uses port 443.
- The container can use UDP port 67. Because of this, the "Static IP Address + DHCP Server" mode can operate.
- In the setup wizard, select "Static IP Address", because Docker sets the address.
- The server cannot connect to the container address. Other computers on the network can connect. This is a limit of macvlan on Linux.
- The parent interface must accept more than one MAC address. Wired Ethernet usually accepts this. Wi-Fi usually does not.

## Settings

Put the settings in `.env`. All settings are optional.

| Setting | Default | Description |
|---------|---------|-------------|
| `HTTPS_PORT` | `8443` | Port of the web page |
| `HTTPS_LISTEN` | `0.0.0.0` | Address of the web page. Use `127.0.0.1` to block other computers. |
| `JAVA_XMX` | `2048m` | Maximum memory for Java |
| `ENGAGE_VERSION` | `2.6.3.5` | Engage version to download |
| `MACVLAN_*` | None | Only for the macvlan mode |

## Data and backups

Docker keeps the data in four volumes. The volume names start with the name of the repository folder, for example `engage-docker_data`.

| Volume | Contents |
|--------|----------|
| `data` | The Engage database and settings. Make backups of this volume. |
| `images` | Images that you upload to Engage |
| `logs` | Backend logs |
| `certs` | The HTTPS certificate |

Engage does not make automatic backups in this configuration. Make backups of the `data` volume.

To make a backup:

```bash
docker compose stop
```

```bash
docker run --rm -v engage-docker_data:/data:ro -v "$PWD":/backup debian:trixie-slim tar czf /backup/engage-data.tgz -C /data .
```

```bash
docker compose start
```

To restore a backup into an empty `data` volume:

```bash
docker compose stop
```

```bash
docker run --rm -v engage-docker_data:/data -v "$PWD":/backup debian:trixie-slim tar xzpf /backup/engage-data.tgz -C /data
```

```bash
docker compose start
```

To use your own certificate, put `cert.pem` and `key.pem` in the `certs` volume. User ID 1000 must have read access to the two files. Then restart the server.

## Update Engage

The update button in Engage does not operate in this configuration. To install a different Engage version, build the image again:

```bash
ENGAGE_VERSION=2.6.3.5 docker compose up -d --build
```

The Engage data stays in the `data` volume. Find the release notes on kb.netgear.com.

## Stop the server

To stop the server and keep the data:

```bash
docker compose down
```

WARNING: The command `docker compose down -v` deletes all volumes. This deletes all Engage data.

## Troubleshooting

| Problem | Possible cause | Action |
|---------|----------------|--------|
| The browser shows a certificate warning. | The server makes its own certificate. | Accept the certificate, or use your own certificate. |
| The web page does not open. | Port 8443 is in use, or a firewall blocks it. | Set a different `HTTPS_PORT`, or open the port in the firewall. |
| Engage does not find devices. | The container is not on the same network segment as the devices. | Use host networking or macvlan on a wired interface. |
| Engage shows "The account login timed out". | The server restarted. | Log in again. |

To see the logs:

```bash
docker compose logs -f engage
```

## How it works

The Engage desktop app for Windows has two parts:

- An Electron window. It starts Java and shows the web interface.
- A Java web server (`engage.jar`). It does the work: it finds devices, configures them and keeps the database.

Java also operates on Linux. Because of this, the image keeps the Java server, the web interface and the firmware files. It does not keep the Electron window or the Windows Java runtime. The image does not change the NETGEAR files.

```
browser --HTTPS :8443--> Caddy --HTTPS 127.0.0.1:8090--> engage.jar --> switches and access points
                         (adds the launch token)
```

When the container starts, `entrypoint.sh` does these steps:

1. It makes an HTTPS certificate if there is no certificate.
2. It makes the keystore that the backend uses on 127.0.0.1.
3. It makes a random launch token.
4. It starts `engage.jar` with the launch token, the same as the desktop app does.
5. It starts Caddy.

The backend accepts requests only from 127.0.0.1. Each request must have the launch token in the User-Agent header. Caddy adds the token to each request. Because of this, only Caddy can connect to the backend. The Engage `admin` login protects the web interface, the same as in the desktop app.

On Linux, `engage.jar` operates in a special mode for the NETGEAR Align appliance. This mode needs software that is only on the appliance. Because of this, `entrypoint.sh` starts Java with `-Dos.name="Mac OS X"`. Engage then operates in its desktop mode, the same as on a Mac. Two small scripts replace macOS commands that this mode uses:

- `arp` shows the ARP table in the macOS format.
- `networksetup` shows no data.

The start page (`start.html`) asks the backend if the first setup is complete. Then it opens the setup wizard or the login page. The desktop app does the same check.

## Files

| File | Use |
|------|-----|
| `Dockerfile` | Builds the image |
| `compose.yaml` | Starts the server with host networking |
| `compose.macvlan.yaml` | Changes to the macvlan mode |
| `entrypoint.sh` | Starts the backend and Caddy |
| `Caddyfile` | Configuration of the HTTPS proxy |
| `start.html` | Start page that opens setup or login |
| `arp`, `networksetup` | Replacements for macOS commands |
| `.env.example` | Example settings |
| `NEEDS-TESTING.md` | Tests to do on real equipment, with results |

## Known limits

- Tests with real switches and access points are not complete. [NEEDS-TESTING.md](NEEDS-TESTING.md) lists the open tests.
- With host networking, the container does not run as root. Thus the Engage TFTP server (UDP port 69) and DHCP server (UDP port 67) probably cannot start. This is not tested. Switch firmware updates and the "Static IP Address + DHCP Server" mode can fail. Use the macvlan mode for these functions.
- The device "launch UI" links and terminal links (ports 49151 and 8081) are not tested.
- The Engage update button does not operate.
- Automatic database backups from the Align appliance mode are not available.
