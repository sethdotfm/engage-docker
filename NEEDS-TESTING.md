DISCLOSURE: This was written by an LLM.

# Needs testing

This file lists the Engage functions that need tests on real equipment. Write your results in this file.

The tests on macOS with Docker Desktop are complete for these items: build, start, first setup wizard, login, and restart. Docker Desktop cannot find devices, so all device tests are open.

## How to use this file

1. Record the test equipment in [Test equipment](#test-equipment).
2. Do the tests in each table. Start with the tests that have the risk "High".
3. In the "Result" column, write one of these words: Pass, Fail, Partial, or Skip.
4. In the "Notes" column, write what you saw. For a failure, write the error message.
5. For a failure, attach the log output. Use this command:

   ```bash
   docker compose logs engage > engage-log.txt
   ```

The risk column tells you why a test can fail in this container:

| Risk | Meaning |
|------|---------|
| High | The container is different from the desktop app in a way that can stop this function. |
| Medium | The function uses file transfer, time, or a browser action that can be different in the container. |
| Low | The function uses only the device API. It is the same as the desktop app. Test it to find regressions. |

## Reference documents

The "Manual" column refers to the page numbers printed in this document:

- [Engage Controller User Manual](https://www.downloads.netgear.com/files/GDC/NETGEAR_Engage/Engage_Controller_UM.pdf), 202-12936-03, October 2026

Other documents:

- [Engage data sheet](https://www.downloads.netgear.com/files/GDC/NETGEAR_Engage/Engage_DS.pdf)
- [Installing the Engage Controller](https://www.downloads.netgear.com/files/GDC/Managed_Switches/Documents/Installing-the-Engage-Controller.pdf)
- [Adding a Switch to Engage Controller](https://www.downloads.netgear.com/files/GDC/Managed_Switches/Documents/Adding-a-Switch-to-Engage-Controller.pdf)
- [Compatible devices and firmware](https://kb.netgear.com/000065072)

## Test equipment

| Item | Value |
|------|-------|
| Date of the tests | |
| Tester | |
| Server OS and version | |
| Server CPU (x86-64 or arm64) | |
| Docker version (`docker version`) | |
| Repository commit (`git rev-parse --short HEAD`) | |
| Engage version (`ENGAGE_VERSION`) | |
| Network mode (host or macvlan) | |
| Server interface and IP address | |
| DHCP server on the network (yes or no, which device) | |
| Switches (model, firmware, Engage agent version) | |
| Access points (model, firmware) | |
| Pro Router (model, firmware) | |

## 1. Install, access and data

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 1.1 | Build and start the image on an x86-64 server. Only arm64 has had tests. | README | Medium | | |
| 1.2 | Open the web page from a different computer on the network. Accept the certificate. | README | Low | | |
| 1.3 | Do the first setup wizard with a real network interface in "Dynamic IP Address" mode. | p. 13 | Medium | | |
| 1.4 | At first access, import an existing site from a file instead of the wizard. | p. 18 | Medium | | |
| 1.5 | Restart the container (`docker compose restart`). Make sure that the sites, devices and login stay. | README | Low | | |
| 1.6 | Make a backup of the `data` volume. Restore it into a new volume. Make sure that Engage starts with the same sites. | README | Medium | | |
| 1.7 | Start a different service on port 8090 first. Make sure that Engage moves to the next port and the web page still opens. | README | Medium | | |
| 1.8 | Build a newer Engage version over an existing `data` volume. Make sure that the database upgrade is correct. | p. 6 | Medium | | |
| 1.9 | Select the in-app controller update. It must fail without damage to the data. | p. 6 | High | | |
| 1.10 | Change the theme. Lock and unlock the site configuration. Save the running configuration. | p. 19–21 | Low | | |
| 1.11 | Log in from two browsers at the same time. | p. 22 | Low | | |
| 1.12 | Set `HTTPS_LISTEN=127.0.0.1`. Make sure that other computers cannot open the page. | README | Low | | |
| 1.13 | Install your own certificate in the `certs` volume. | README | Low | | |
| 1.14 | Keep the server on for 7 days or more. Record the memory use (`docker stats`) and the size of the `logs` volume. | — | Medium | | |

## 2. Network setup

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 2.1 | Make sure that the "Engage Network Interface" list shows the correct interfaces. Record all names in the list. | p. 13 | High | | |
| 2.2 | Select "Static IP Address" mode. Engage on a desktop changes the computer IP address in this mode. In the container it cannot do this. Record what Engage shows and if the server IP address changes. | p. 11, 241 | High | | |
| 2.3 | With host networking, select "Static IP Address + DHCP Server". The container does not run as root, so the DHCP server cannot use UDP port 67. Record the error. | p. 11–12 | High | | |
| 2.4 | With macvlan, select "Static IP Address + DHCP Server". Make sure that devices in factory default state get addresses from Engage. | p. 11–12 | High | | |
| 2.5 | Remove the DHCP server from the network. The desktop app then uses the address 192.168.0.100. Record what the container does. | p. 11–12 | High | | |
| 2.6 | Use macvlan mode. Open the web page from a different computer. Do the device discovery tests in section 3 again. | README | High | | |
| 2.7 | Use a server with two or more interfaces, or with VLAN interfaces. Make sure that you can select the correct interface. | p. 13, 170 | Medium | | |
| 2.8 | Edit the network setup of a site after the first setup. | p. 241 | High | | |
| 2.9 | Set the management VLAN for a site to a VLAN that is not VLAN 1. | p. 170–172 | Medium | | |

## 3. Device discovery and onboarding

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 3.1 | Make sure that Engage discovers the switches on the network. Record each model. | p. 26–28 | High | | |
| 3.2 | Make sure that the MAC address of each discovered device is correct. The container gives Engage the ARP table in a changed format. | p. 26–28 | High | | |
| 3.3 | Add a single discovered switch to a site. | p. 28 | High | | |
| 3.4 | Add more than one discovered device at the same time. | p. 31 | High | | |
| 3.5 | Add an undiscovered physical device with its IP address. | p. 33 | High | | |
| 3.6 | Add a discovered Pro Router. | p. 29 | High | | |
| 3.7 | Add a first access point in factory default state and set the global site SSID. Do this for a discovered AP and for an undiscovered AP. | p. 34–37 | High | | |
| 3.8 | Engage gives its MAC address to each device during onboarding. Delete and create the container again (`docker compose down`, then `up -d`). Make sure that Engage still manages all devices. Do this test in host mode and in macvlan mode. | — | High | | |
| 3.9 | Try to add a device that NETGEAR Insight manages. Engage must refuse it. | p. 11 | Low | | |
| 3.10 | Make a stack of two fully managed switches. | p. 76 | Low | | |
| 3.11 | Add a system name and a custom image for a device. The image goes to the `images` volume. Restart and make sure that the image stays. | p. 38 | Medium | | |
| 3.12 | Restart a device from Engage. Remove a device from the Managed Devices table. | p. 52–53 | Low | | |
| 3.13 | Resynchronize an AP or Pro Router. | p. 51 | Low | | |

## 4. Firmware

Engage sends switch firmware with its own TFTP server. The TFTP server uses UDP port 69. With host networking the container does not run as root and cannot use port 69. Thus switch firmware updates can fail in host mode. In macvlan mode the container can use port 69.

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 4.1 | Onboard a switch that has old firmware. Engage updates the firmware automatically during onboarding. Do this in host mode and in macvlan mode. | p. 26 | High | | |
| 4.2 | Do an online firmware update for one switch. Do this in host mode and in macvlan mode. | p. 47 | High | | |
| 4.3 | Upload a firmware file and update one device manually. | p. 49 | High | | |
| 4.4 | Update the firmware for a group of devices immediately. | p. 63 | High | | |
| 4.5 | Upload and remove manually selected firmware for a group. | p. 65–66 | Medium | | |
| 4.6 | Make a customized upgrade group and update it. | p. 67–68 | High | | |
| 4.7 | Schedule a firmware update for a group. The container clock uses UTC. Make sure that the update starts at the correct local time. | p. 70–71 | High | | |
| 4.8 | Show the firmware update report and the list of scheduled updates. Cancel a scheduled update. | p. 73–75 | Low | | |
| 4.9 | Manually update the firmware of an AP and of a Pro Router. | p. 283, 304 | Medium | | |
| 4.10 | Update the firmware of a switch from its configuration page. | p. 416 | High | | |

## 5. Configuration backups, import and export

These functions send files between the browser and Engage. The desktop app uses its own download function. The container uses the normal browser download.

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 5.1 | Add a group backup entry and back up the configuration. | p. 55 | Medium | | |
| 5.2 | Edit, save, save as, export and delete a backup entry. Make sure that the export downloads a file. | p. 58 | Medium | | |
| 5.3 | Restore or replace a device with a backup configuration. | p. 61 | Medium | | |
| 5.4 | Export the site configuration. Import it as a new site. | p. 237, 245 | Medium | | |
| 5.5 | Back up and restore the configuration of a Pro Router and of an AP. | p. 284–285, 305–307 | Medium | | |
| 5.6 | Download and restore the configuration of a switch. | p. 418–419 | Medium | | |
| 5.7 | Download diagnostics files for a Pro Router, an AP and a switch. | p. 288, 310, 452 | Medium | | |
| 5.8 | On the Engage Support page, download the controller support files. Make sure that the file opens and contains logs. | — | Medium | | |
| 5.9 | Display and download the switch message log. | p. 444 | Medium | | |
| 5.10 | Import a site to an Align controller. | p. 257 | Low | | |

## 6. Time

The container clock uses UTC. Engage can use the controller time for schedules and for new devices.

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 6.1 | Onboard a Pro Router and an AP. Make sure that they get the correct time zone. | p. 158 | High | | |
| 6.2 | Set the time settings and SNTP servers for a site. | p. 158 | Medium | | |
| 6.3 | Make a PoE schedule for a site. Make sure that it starts at the correct local time. | p. 190, 384 | High | | |
| 6.4 | Make sure that the time stamps in the Engage logs and reports are correct. | p. 225 | Medium | | |

## 7. Device web pages and terminal

These functions open the web page of the device on port 4443 in a new browser tab. Your browser must connect directly to the device IP address. Engage does not send this traffic through the container.

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 7.1 | Open the device UI of a switch, a Pro Router and an AP from the Managed Devices table. | p. 39–46 | Medium | | |
| 7.2 | Open the switch CLI with Diagnostics > Terminal. | p. 451 | Medium | | |
| 7.3 | Do the test 7.1 from a computer that is not on the device network. Record what happens. | p. 39–46 | Medium | | |

## 8. Topology and monitoring

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 8.1 | Show and change the topology of a site. | p. 79 | Low | | |
| 8.2 | Monitor APs and WiFi clients in the Tree View. | p. 83 | Low | | |
| 8.3 | Monitor port connections and set thresholds in the physical topology. | p. 84–88 | Low | | |
| 8.4 | Show the IGMP snooping querier topology. | p. 89 | Low | | |
| 8.5 | Show the site neighbors. | p. 93 | Low | | |
| 8.6 | Show the active multicast streams. Turn real-time multicast monitoring on and off. | p. 95, 228–229 | Medium | | |
| 8.7 | Run a packet capture to find more multicast streams. | p. 231 | Medium | | |
| 8.8 | Show multicast group memberships. | p. 232 | Low | | |
| 8.9 | Show the status, health and statistics of the devices. Show the fiber module status. | p. 221–224 | Low | | |
| 8.10 | Show and clear the logs. | p. 225 | Low | | |

## 9. Switch and site configuration

These functions use the device API. They have the same behavior as in the desktop app. Test the functions that you use.

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 9.1 | Add, edit and delete network profiles from AV profile templates. Include the Kramer, Shure and Hybrid SMPTE templates if you use them. | p. 97–143 | Low | | |
| 9.2 | Make and assign a custom AV profile template. | p. 348–354 | Low | | |
| 9.3 | Turn Auto-Trunk and Auto-LAG on and off. Set the non-unicast hash mode. | p. 145–150 | Low | | |
| 9.4 | Make, change and remove a LAG. | p. 369–373 | Low | | |
| 9.5 | Set up or view an MLAG. | p. 151–156 | Low | | |
| 9.6 | Configure RSTP, MSTP and RPVST+. Set the RSTP Hello Timer. | p. 160–167 | Low | | |
| 9.7 | Configure VLAN routing with the VLAN Routing Planner. Include the DHCP server, DHCP reservations and IGMP querier of a routing VLAN. | p. 169–185 | Low | | |
| 9.8 | Configure PoE interface settings and use the PoE Restart Wizard. | p. 187–195 | Low | | |
| 9.9 | Configure a PTPv2 boundary clock or grandmaster clock. | p. 359 | Low | | |
| 9.10 | Configure the IGMP querier for a network profile. Configure the multicast mode and blocked address ranges. | p. 362, 374–377 | Low | | |
| 9.11 | Configure port settings: description, enable, speed, frame size, flow control, storm control. | p. 391–403 | Low | | |
| 9.12 | Configure 802.1X port authentication and RADIUS servers. | p. 408–414 | Low | | |
| 9.13 | Set a fixed IP address or DHCP for the management interface and the OOB port of a switch. | p. 173, 424–428 | Medium | | |
| 9.14 | Do a cable test, a ping, a traceroute and port mirroring on a switch. | p. 320, 448–450 | Low | | |

## 10. WiFi and access points

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 10.1 | Set up open, secure and guest WiFi networks. | p. 197–205 | Low | | |
| 10.2 | Set up a WiFi network with Multi PSK. Change and remove the Multi PSK settings. | p. 205–212 | Low | | |
| 10.3 | Change the VLAN or network profile of a WiFi network. Remove a WiFi network. | p. 218 | Low | | |
| 10.4 | Set up RADIUS servers for WiFi. | p. 219 | Low | | |
| 10.5 | Change the radio settings of an AP: on or off, mode, channel, width, power. | p. 295–303 | Low | | |
| 10.6 | Set a fixed IP address and the DHCP client of an AP. | p. 292–293 | Low | | |
| 10.7 | Enable a Pro Router as an mDNS gateway. | p. 279 | Low | | |

## 11. Sites, users and virtual sites

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 11.1 | Add a second physical site. Change the default site. Delete a site. | p. 234–256 | Low | | |
| 11.2 | Change the password for a site. | p. 238 | Low | | |
| 11.3 | Add, edit and delete controller user accounts. | p. 22–25 | Low | | |
| 11.4 | Add site user accounts and a guest account. Log in with each account. | p. 247–255 | Low | | |
| 11.5 | Add an image for a site. Restart and make sure that the image stays. | p. 246 | Medium | | |
| 11.6 | Add, edit and deploy a virtual site. | p. 260–265 | Medium | | |
| 11.7 | Add, provision and remove virtual devices. Add virtual links. | p. 266–278 | Medium | | |
| 11.8 | Onboard a physical device with a virtual device configuration. Test auto-onboard. | p. 273–274 | High | | |

## 12. Support functions

| ID | Test | Manual | Risk | Result | Notes |
|----|------|--------|------|--------|-------|
| 12.1 | On the Support page, turn on Secure Diagnostics Mode. Record what Engage does. Read the [NETGEAR Remote Access Policy](https://kb.netgear.com/20932/NETGEAR-Remote-Access-Policy) first. | — | Medium | | |
| 12.2 | Make sure that Engage can connect to the NETGEAR update server for firmware lists. | p. 47 | Medium | | |

## Problems found

Write each problem here. Give the test ID.

| Test ID | Problem | Log file or screenshot | Status |
|---------|---------|------------------------|--------|
| | | | |
