#!/bin/bash
set -euo pipefail
# NetCore | Srv-Web | 172.16.25.72/27 | Ejecutar como root: sudo bash Srv-Web.sh

if [ "$(id -u)" -ne 0 ]; then
  echo "Ejecuta con sudo"
  exit 1
fi

IF=$(ip -o link show | awk -F': ' '$2!="lo"{print $2; exit}')
IPADDR="172.16.25.72/27"
GW="172.16.25.65"
DNSIP="172.16.25.70"

hostnamectl set-hostname srv-web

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

grep -q " srv-web$" /etc/hosts || echo "172.16.25.72 srv-web.netcore.com.do srv-web" >> /etc/hosts

export DEBIAN_FRONTEND=noninteractive
apt-get install -y apache2 || true

cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<title>NetCore - Soluciones de Redes Empresariales</title>
<style>
body{font-family:Arial,Helvetica,sans-serif;margin:0;background:#0b1e33;color:#e8eef5}
header{background:#0f4c81;padding:40px 20px;text-align:center}
section{max-width:900px;margin:30px auto;padding:0 20px}
h1{margin:0;font-size:2.4em}
h2{color:#5cc8ff}
footer{text-align:center;padding:20px;color:#8aa4bd}
</style>
</head>
<body>
<header><h1>NetCore</h1><p>Redes empresariales seguras, redundantes y escalables</p></header>
<section><h2>Quienes somos</h2>
<p>NetCore es una integradora de TI dominicana que disena, implementa y asegura redes multisede para empresas de ventas y servicios.</p></section>
<section><h2>Mision</h2>
<p>Conectar a las empresas con redes confiables, seguras y administrables.</p>
<h2>Vision</h2>
<p>Ser la integradora de redes de referencia en el Caribe.</p>
<h2>Valores</h2>
<p>Seguridad, disponibilidad, escalabilidad y trabajo en equipo.</p></section>
<section><h2>Equipo</h2>
<p>Abraham Veloz Luna - ITLA - 20250670</p></section>
<footer>www.netcore.com.do - Santo Domingo, Republica Dominicana</footer>
</body>
</html>
EOF

echo "ServerName www.netcore.com.do" > /etc/apache2/conf-available/servername.conf
a2enconf servername
apache2ctl configtest
systemctl enable apache2
systemctl restart apache2
curl -sI http://127.0.0.1 | head -1
