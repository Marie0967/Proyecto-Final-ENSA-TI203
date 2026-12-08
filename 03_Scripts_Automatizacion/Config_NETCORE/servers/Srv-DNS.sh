#!/bin/bash
set -euo pipefail
# NetCore | Srv-DNS | 172.16.25.70/27 | Ejecutar como root: sudo bash Srv-DNS.sh

if [ "$(id -u)" -ne 0 ]; then
  echo "Ejecuta con sudo"
  exit 1
fi

IF=$(ip -o link show | awk -F': ' '$2!="lo"{print $2; exit}')
IPADDR="172.16.25.70/27"
GW="172.16.25.65"
DNSIP="172.16.25.70"

hostnamectl set-hostname srv-dns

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

grep -q " srv-dns$" /etc/hosts || echo "172.16.25.70 srv-dns.netcore.com.do srv-dns" >> /etc/hosts

export DEBIAN_FRONTEND=noninteractive
apt-get install -y bind9 bind9utils || true

mkdir -p /etc/bind/zones

cat > /etc/bind/named.conf.options <<'EOF'
options {
    directory "/var/cache/bind";
    listen-on { any; };
    listen-on-v6 { none; };
    allow-query { 172.16.0.0/16; 127.0.0.1; };
    recursion yes;
    allow-recursion { 172.16.0.0/16; 127.0.0.1; };
    dnssec-validation no;
};
EOF

cat > /etc/bind/named.conf.local <<'EOF'
zone "netcore.com.do" {
    type master;
    file "/etc/bind/zones/db.netcore.com.do";
};
zone "25.16.172.in-addr.arpa" {
    type master;
    file "/etc/bind/zones/db.172.16.25";
};
EOF

cat > /etc/bind/zones/db.netcore.com.do <<'EOF'
$TTL 3600
@       IN SOA ns1.netcore.com.do. admin.netcore.com.do. (
                2026120701 ; serial
                3600       ; refresh
                900        ; retry
                604800     ; expire
                300 )      ; negative TTL
@       IN NS  ns1.netcore.com.do.
@       IN MX  10 mail.netcore.com.do.
@       IN A   172.16.25.72
ns1     IN A   172.16.25.70
dhcp    IN A   172.16.25.71
www     IN A   172.16.25.72
web     IN CNAME www
mail    IN A   172.16.25.73
radius  IN A   172.16.25.74
syslog  IN A   172.16.25.75
ntp     IN CNAME syslog
tftp    IN CNAME syslog
dsw1-hq    IN A 172.16.250.2
dsw1-sti   IN A 172.16.250.12
dsw2-hq    IN A 172.16.250.3
dsw2-sti   IN A 172.16.250.13
r-bar      IN A 172.16.250.41
r-hq       IN A 172.16.250.1
r-ppl      IN A 172.16.250.31
r-rom      IN A 172.16.250.21
r-sti      IN A 172.16.250.11
asw-a1     IN A 172.16.25.132
asw-a2     IN A 172.16.25.133
sw-dc1     IN A 172.16.25.134
sw-dc2     IN A 172.16.25.135
sw1-bar    IN A 172.16.53.162
sw1-ppl    IN A 172.16.51.162
sw1-rom    IN A 172.16.49.162
sw1-sti    IN A 172.16.47.4
sw2-bar    IN A 172.16.53.163
sw2-ppl    IN A 172.16.51.163
sw2-rom    IN A 172.16.49.163
sw2-sti    IN A 172.16.47.5
r-isp      IN A 135.0.0.1
EOF

cat > /etc/bind/zones/db.172.16.25 <<'EOF'
$TTL 3600
@ IN SOA ns1.netcore.com.do. admin.netcore.com.do. ( 2026120701 3600 900 604800 300 )
@ IN NS ns1.netcore.com.do.
70 IN PTR ns1.netcore.com.do.
71 IN PTR dhcp.netcore.com.do.
72 IN PTR www.netcore.com.do.
73 IN PTR mail.netcore.com.do.
74 IN PTR radius.netcore.com.do.
75 IN PTR syslog.netcore.com.do.
EOF

named-checkconf
named-checkzone netcore.com.do /etc/bind/zones/db.netcore.com.do
named-checkzone 25.16.172.in-addr.arpa /etc/bind/zones/db.172.16.25
systemctl enable bind9
systemctl restart bind9
dig @127.0.0.1 www.netcore.com.do +short
