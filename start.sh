#!/bin/sh

# =========================
# 3PROXY AUTO INSTALLER
# NORTHFLANK VERSION
# =========================

USERNAME="free-net"
PASSWORD="lelo-bheekh"

mkdir -p /data
mkdir -p /etc/3proxy

# Generate ports only once

if [ -f /data/http_port ]; then
    HTTP_PORT=$(cat /data/http_port)
else
    HTTP_PORT=$(shuf -i 20000-40000 -n 1)
    echo "$HTTP_PORT" > /data/http_port
fi

if [ -f /data/socks_port ]; then
    SOCKS_PORT=$(cat /data/socks_port)
else
    SOCKS_PORT=$(shuf -i 40001-60000 -n 1)
    echo "$SOCKS_PORT" > /data/socks_port
fi

echo "[+] Creating config..."

cat > /etc/3proxy/3proxy.cfg <<EOF
maxconn 1000

nserver 1.1.1.1
nserver 8.8.8.8

timeouts 1 5 30 60 180 1800 15 60

auth strong

users $USERNAME:CL:$PASSWORD

allow $USERNAME

proxy -a -p$HTTP_PORT
socks -p$SOCKS_PORT

flush
EOF

sed -i '/^daemon$/d' /etc/3proxy/3proxy.cfg

echo
echo "======================================"
echo "         3PROXY STARTING"
echo "======================================"
echo
echo "HTTP PORT : $HTTP_PORT"
echo "SOCKS PORT: $SOCKS_PORT"
echo "USERNAME  : $USERNAME"
echo "PASSWORD  : $PASSWORD"
echo
echo "======================================"
echo

echo "[+] Listening ports:"
echo "HTTP  -> $HTTP_PORT"
echo "SOCKS -> $SOCKS_PORT"

echo
echo "[+] Starting 3proxy..."
echo

exec /usr/local/3proxy/bin/3proxy /etc/3proxy/3proxy.cfg
