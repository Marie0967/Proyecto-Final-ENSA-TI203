#!/bin/bash
set -euo pipefail
# NetCore | Srv-Syslog | 172.16.25.75/27 | Ejecutar como root: sudo bash Srv-Syslog.sh

if [ "$(id -u)" -ne 0 ]; then
  echo "Ejecuta con sudo"
  exit 1
fi

IF=$(ip -o link show | awk -F': ' '$2!="lo"{print $2; exit}')
IPADDR="172.16.25.75/27"
GW="172.16.25.65"
DNSIP="172.16.25.70"

hostnamectl set-hostname srv-syslog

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

grep -q " srv-syslog$" /etc/hosts || echo "172.16.25.75 srv-syslog.netcore.com.do srv-syslog" >> /etc/hosts

export DEBIAN_FRONTEND=noninteractive
apt-get install -y rsyslog chrony snmpd tftpd-hpa || true

# Syslog UDP 514
mkdir -p /var/log/netcore
chown syslog:adm /var/log/netcore
cat > /etc/rsyslog.d/10-netcore.conf <<'EOF'
module(load="imudp")
input(type="imudp" port="514")
template(name="NetCoreFile" type="string" string="/var/log/netcore/%fromhost-ip%.log")
if ($fromhost-ip startswith '172.16.') then {
    action(type="omfile" dynaFile="NetCoreFile")
    stop
}
EOF
rsyslogd -N1
systemctl restart rsyslog

# NTP (chrony)
grep -q "^allow 172.16.0.0/16" /etc/chrony/chrony.conf || cat >> /etc/chrony/chrony.conf <<'EOF'
allow 172.16.0.0/16
local stratum 8
EOF
systemctl enable chrony
systemctl restart chrony

# SNMP
cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bak 2>/dev/null || true
cat > /etc/snmp/snmpd.conf <<'EOF'
agentaddress udp:161
rocommunity cisco123 172.16.0.0/16
sysLocation NetCore-HQ-DataCenter
sysContact Abraham Veloz Luna 20250670
EOF
systemctl enable snmpd
systemctl restart snmpd

# TFTP
mkdir -p /srv/tftp
chmod 777 /srv/tftp
cat > /etc/default/tftpd-hpa <<'EOF'
TFTP_USERNAME="tftp"
TFTP_DIRECTORY="/srv/tftp"
TFTP_ADDRESS="0.0.0.0:69"
TFTP_OPTIONS="--secure --create"
EOF
systemctl enable tftpd-hpa
systemctl restart tftpd-hpa

ss -lunp | grep -E ':(514|123|161|69) '
