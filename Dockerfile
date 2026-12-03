# syntax=docker/dockerfile:1
# Runs the Java backend from the Windows Engage package on a Linux JRE.
# engage.jar is plain Java 21 and ships Linux x86-64 and arm64 netty natives.

ARG ENGAGE_VERSION=2.6.3.5

FROM debian:trixie-slim AS fetch
ARG ENGAGE_VERSION
ARG ENGAGE_URL=https://www.downloads.netgear.com/files/GDC/NETGEAR_Engage/Engage-Windows-V${ENGAGE_VERSION}.zip
RUN sed -i 's/^Components: main$/Components: main non-free/' /etc/apt/sources.list.d/debian.sources \
 && apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl unzip unrar \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /fetch
# The exe is a WinRAR SFX (RAR5, method v6). 7-Zip and Debian's unar 1.10 fail on parts of it; unrar doesn't.
# Only resources/engage is needed: the Electron shell and Windows JRE are dropped.
# A matching zip in the build context skips the ~800 MB download.
RUN --mount=type=bind,target=/ctx \
    if [ -f "/ctx/Engage-Windows-V${ENGAGE_VERSION}.zip" ]; then \
      cp "/ctx/Engage-Windows-V${ENGAGE_VERSION}.zip" engage.zip; \
    else \
      curl -fsSLo engage.zip "$ENGAGE_URL"; \
    fi \
 && unzip -q engage.zip \
 && unrar x -idq -x'*/ejre/*' Netgear-Engage-*.exe 'Engage/resources/engage/*' /x/ \
 && mv /x/Engage/resources/engage /out \
 && rm -f /out/avc.jks \
 && test -f /out/engage.jar -a -d /out/dist

FROM caddy:2 AS caddy

FROM eclipse-temurin:21-jre-noble
ARG ENGAGE_VERSION
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl net-tools iproute2 \
 && rm -rf /var/lib/apt/lists/* \
 && userdel -r ubuntu 2>/dev/null; useradd -m -u 1000 -s /bin/bash engage

COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy
# The backend writes logs/, images/, site/ and avc.jks into its working dir.
COPY --from=fetch --chown=engage:engage /out /opt/engage
COPY Caddyfile start.html /etc/caddy/
COPY --chmod=755 entrypoint.sh arp networksetup /usr/local/bin/

USER engage
WORKDIR /opt/engage
RUN mkdir -p /home/engage/Documents/Engage /home/engage/certs logs images
ENV HTTPS_PORT=8443 \
    HTTPS_LISTEN=0.0.0.0 \
    JAVA_XMX=2048m \
    ENGAGE_VERSION=${ENGAGE_VERSION}

VOLUME ["/home/engage/Documents/Engage", "/home/engage/certs", "/opt/engage/logs", "/opt/engage/images"]
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
