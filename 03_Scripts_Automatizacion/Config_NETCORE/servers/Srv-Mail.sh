#!/bin/bash
set -euo pipefail
# NetCore | Srv-Mail | 172.16.25.73/27 | Ejecutar como root: sudo bash Srv-Mail.sh

if [ "$(id -u)" -ne 0 ]; then
  echo "Ejecuta con sudo"
  exit 1
fi

IF=$(ip -o link show | awk -F': ' '$2!="lo"{print $2; exit}')
IPADDR="172.16.25.73/27"
GW="172.16.25.65"
DNSIP="172.16.25.70"

hostnamectl set-hostname srv-mail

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

grep -q " srv-mail$" /etc/hosts || echo "172.16.25.73 srv-mail.netcore.com.do srv-mail" >> /etc/hosts

export DEBIAN_FRONTEND=noninteractive
USERS="admin integrante2 integrante3 integrante4 integrante5"
PASS="cisco123"

echo "postfix postfix/main_mailer_type select Internet Site" | debconf-set-selections
echo "postfix postfix/mailname string netcore.com.do" | debconf-set-selections
apt-get install -y postfix dovecot-imapd dovecot-pop3d mailutils || true

postconf -e 'myhostname = mail.netcore.com.do'
postconf -e 'mydomain = netcore.com.do'
postconf -e 'myorigin = $mydomain'
postconf -e 'inet_interfaces = all'
postconf -e 'mydestination = $myhostname, $mydomain, localhost'
postconf -e 'mynetworks = 127.0.0.0/8, 172.16.0.0/16'
postconf -e 'home_mailbox = Maildir/'

cat > /etc/dovecot/conf.d/99-netcore.conf <<'EOF'
mail_location = maildir:~/Maildir
disable_plaintext_auth = no
auth_mechanisms = plain login
EOF

for u in $USERS; do
  id "$u" >/dev/null 2>&1 || useradd -m -s /usr/sbin/nologin "$u"
  echo "$u:$PASS" | chpasswd
done

systemctl enable postfix dovecot
systemctl restart postfix dovecot
ss -lntp | grep -E ':(25|110|143) '
