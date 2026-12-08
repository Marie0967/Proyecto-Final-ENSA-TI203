#!/bin/bash
set -euo pipefail
# NetCore | Srv-DHCP | 172.16.25.71/27 | Ejecutar como root: sudo bash Srv-DHCP.sh

if [ "$(id -u)" -ne 0 ]; then
  echo "Ejecuta con sudo"
  exit 1
fi

IF=$(ip -o link show | awk -F': ' '$2!="lo"{print $2; exit}')
IPADDR="172.16.25.71/27"
GW="172.16.25.65"
DNSIP="172.16.25.70"

hostnamectl set-hostname srv-dhcp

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

grep -q " srv-dhcp$" /etc/hosts || echo "172.16.25.71 srv-dhcp.netcore.com.do srv-dhcp" >> /etc/hosts

export DEBIAN_FRONTEND=noninteractive
apt-get install -y isc-dhcp-server || true

cat > /etc/dhcp/dhcpd.conf <<'EOF'
authoritative;
default-lease-time 3600;
max-lease-time 7200;
option domain-name "netcore.com.do";
option domain-name-servers 172.16.25.70;
log-facility local7;

subnet 172.16.25.64 netmask 255.255.255.224 { }

subnet 172.16.0.0 netmask 255.255.248.0 {
  range 172.16.0.10 172.16.7.254;
  option routers 172.16.0.1;
  option subnet-mask 255.255.248.0;
  option broadcast-address 172.16.7.255;
}

subnet 172.16.8.0 netmask 255.255.248.0 {
  range 172.16.8.10 172.16.15.254;
  option routers 172.16.8.1;
  option subnet-mask 255.255.248.0;
  option broadcast-address 172.16.15.255;
}

subnet 172.16.16.0 netmask 255.255.252.0 {
  range 172.16.16.10 172.16.19.254;
  option routers 172.16.16.1;
  option subnet-mask 255.255.252.0;
  option broadcast-address 172.16.19.255;
}

subnet 172.16.20.0 netmask 255.255.254.0 {
  range 172.16.20.10 172.16.21.254;
  option routers 172.16.20.1;
  option subnet-mask 255.255.254.0;
  option broadcast-address 172.16.21.255;
}

subnet 172.16.22.0 netmask 255.255.254.0 {
  range 172.16.22.10 172.16.23.254;
  option routers 172.16.22.1;
  option subnet-mask 255.255.254.0;
  option broadcast-address 172.16.23.255;
}

subnet 172.16.24.0 netmask 255.255.255.0 {
  range 172.16.24.10 172.16.24.254;
  option routers 172.16.24.1;
  option subnet-mask 255.255.255.0;
  option broadcast-address 172.16.24.255;
}
EOF

sed -i "s/^INTERFACESv4=.*/INTERFACESv4=\"$IF\"/" /etc/default/isc-dhcp-server
dhcpd -t -cf /etc/dhcp/dhcpd.conf
systemctl enable isc-dhcp-server
systemctl restart isc-dhcp-server
systemctl --no-pager status isc-dhcp-server | head -5
