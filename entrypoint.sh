#!/usr/bin/env bash
set -euo pipefail

cd /opt/engage
data="$HOME/Documents/Engage"
certs="$HOME/certs"

if [[ ! -s "$certs/cert.pem" ]]; then
  echo "Generating self-signed certificate for $(hostname)"
  openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
    -keyout "$certs/key.pem" -out "$certs/cert.pem" \
    -subj "/CN=$(hostname)" -addext "subjectAltName=DNS:$(hostname),DNS:localhost,IP:127.0.0.1" 2>/dev/null
fi

# The desktop app regenerates this keystore on every launch; the backend loads it (alias avc, password avcontroller) for its 127.0.0.1 HTTPS listener.
rm -f avc.jks
keytool -genkey -keystore avc.jks -keyalg RSA -keysize 2048 -validity 10000 -alias avc \
  -keypass avcontroller -storepass avcontroller \
  -dname 'CN=localhost' >/dev/null 2>&1

ENGAGE_TOKEN="$(openssl rand -hex 16)"
export ENGAGE_TOKEN
rm -f "$data/tmp/p"

# JVM flags match main.js in the Windows package. On Linux the backend switches to NETGEAR's Align
# appliance mode, which needs the appliance's local API; reporting macOS selects the desktop mode instead.
java -Dos.name="Mac OS X" -server --add-opens=java.base/java.lang=ALL-UNNAMED -XX:MaxDirectMemorySize=200M \
  -Djava.net.preferIPv4Stack=true "-Xmx${JAVA_XMX}" -Xms32m -Xss256k -XX:+UseG1GC \
  -jar engage.jar "$ENGAGE_TOKEN" &
java_pid=$!

# The backend picks the first free port from 8090 up and writes it to tmp/p.
for _ in $(seq 120); do
  [[ -s "$data/tmp/p" ]] && break
  kill -0 "$java_pid" 2>/dev/null || { echo "Engage backend exited during startup" >&2; exit 1; }
  sleep 1
done
ENGAGE_PORT="$(tr -dc 0-9 < "$data/tmp/p")"
[[ -n "$ENGAGE_PORT" ]] || { echo "Engage backend never wrote its port" >&2; exit 1; }
export ENGAGE_PORT
echo "Engage ${ENGAGE_VERSION} backend on 127.0.0.1:${ENGAGE_PORT}; open https://<host>:${HTTPS_PORT}/"

caddy run --config /etc/caddy/Caddyfile --adapter caddyfile &
caddy_pid=$!

trap 'kill "$java_pid" "$caddy_pid" 2>/dev/null' TERM INT
wait -n "$java_pid" "$caddy_pid"
status=$?
kill "$java_pid" "$caddy_pid" 2>/dev/null || true
exit "$status"
