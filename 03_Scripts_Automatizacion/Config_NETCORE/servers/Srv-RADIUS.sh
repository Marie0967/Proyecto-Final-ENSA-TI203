#!/bin/bash
set -euo pipefail
# NetCore | Srv-RADIUS | 172.16.25.74/27 | Ejecutar como root: sudo bash Srv-RADIUS.sh

if [ "$(id -u)" -ne 0 ]; then
  echo "Ejecuta con sudo"
  exit 1
fi

IF=$(ip -o link show | awk -F': ' '$2!="lo"{print $2; exit}')
IPADDR="172.16.25.74/27"
GW="172.16.25.65"
DNSIP="172.16.25.70"

hostnamectl set-hostname srv-radius

if systemctl is-active --quiet NetworkManager; then
  nmcli con delete netcore-lan >/dev/null 2>&1 || true
  nmcli con add type ethernet ifname "$IF" con-name netcore-lan ipv4.method manual ipv4.addresses "$IPADDR" ipv4.gateway "$GW" ipv4.dns "$DNSIP" ipv4.dns-search netcore.com.do ipv6.method ignore
  nmcli con up netcore-lan
else
  ip addr flush dev "$IF"
  ip addr add "$IPADDR" dev "$IF"
  ip link set "$IF" up
  ip route replace default via "$GW"
fi

grep -q " srv-radius$" /etc/hosts || echo "172.16.25.74 srv-radius.netcore.com.do srv-radius" >> /etc/hosts

export DEBIAN_FRONTEND=noninteractive
USERS="admin integrante2 integrante3 integrante4 integrante5"
PASS="cisco123"

apt-get install -y freeradius freeradius-utils nfs-kernel-server || true

RADDIR="/etc/freeradius/3.0"

cat >> "$RADDIR/clients.conf" <<'EOF'

client netcore-red {
    ipv4addr  = 172.16.0.0/16
    secret    = cisco123
    shortname = netcore
    nastype   = cisco
}
EOF

for u in $USERS; do
  cat >> "$RADDIR/mods-config/files/authorize" <<EOF

$u Cleartext-Password := "$PASS"
        Service-Type = NAS-Prompt-User,
        Cisco-AVPair = "shell:priv-lvl=15"
EOF
done

freeradius -CX >/dev/null 2>&1 && echo "config RADIUS OK" || freeradius -CX | tail -5
systemctl enable freeradius
systemctl restart freeradius
radtest admin cisco123 127.0.0.1 0 testing123

mkdir -p /srv/nfs/netcore
chmod 777 /srv/nfs/netcore
grep -q "/srv/nfs/netcore" /etc/exports || echo "/srv/nfs/netcore 172.16.0.0/16(rw,sync,no_subtree_check)" >> /etc/exports
exportfs -ra
systemctl enable nfs-kernel-server
systemctl restart nfs-kernel-server
showmount -e 127.0.0.1
