#!/usr/bin/env python3
"""
NetCore - Rol 7: Automatizacion de respaldo y consulta (Netmiko)
Ejecutar desde Srv-Syslog (172.16.25.75), permitido en VTY-ACCESS.
Requisitos:  pip3 install netmiko  (Python 3.8+)
Uso:         python3 backup_netcore.py
Salida:      ./respaldos/<fecha>/<equipo>.cfg
             ./respaldos/<fecha>/resumen.txt
             Copia TFTP opcional a 172.16.25.75 (TFTP=True)
"""
import datetime
import os
import sys
from netmiko import ConnectHandler

USER = "admin"
PASS = "cisco123"
TFTP = True
TFTP_SERVER = "172.16.25.75"

DEVICES = {
    "R-ISP": "135.0.0.1",
    "R-HQ": "172.16.250.1",
    "DSW1-HQ": "172.16.250.2",
    "DSW2-HQ": "172.16.250.3",
    "R-STI": "172.16.250.11",
    "DSW1-STI": "172.16.250.12",
    "DSW2-STI": "172.16.250.13",
    "R-ROM": "172.16.250.21",
    "R-PPL": "172.16.250.31",
    "R-BAR": "172.16.250.41",
    "ASW-A1": "172.16.25.132",
    "ASW-A2": "172.16.25.133",
    "SW-DC1": "172.16.25.134",
    "SW-DC2": "172.16.25.135",
    "SW1-STI": "172.16.47.4",
    "SW2-STI": "172.16.47.5",
    "SW1-ROM": "172.16.49.162",
    "SW2-ROM": "172.16.49.163",
    "SW1-PPL": "172.16.51.162",
    "SW2-PPL": "172.16.51.163",
    "SW1-BAR": "172.16.53.162",
    "SW2-BAR": "172.16.53.163",
}

COMANDOS = [
    "show version | include Cisco IOS|uptime",
    "show ip interface brief",
    "show cdp neighbors",
    "show ntp status",
]


def tftp_copy(conn, name: str) -> str:
    out = conn.send_command_timing(f"copy running-config tftp://{TFTP_SERVER}/{name}.cfg")
    for _ in range(4):
        if any(prompt in out for prompt in ("Address or name", "Destination filename", "confirm")):
            out += conn.send_command_timing("\n")
        else:
            break
    return out


def backup_device(nombre: str, ip: str, carpeta: str) -> str:
    params = {
        "device_type": "cisco_ios",
        "host": ip,
        "username": USER,
        "password": PASS,
        "secret": PASS,
        "conn_timeout": 20,
        "banner_timeout": 30,
        "auth_timeout": 30,
    }
    conn = None
    try:
        conn = ConnectHandler(**params)
        conn.enable()

        cfg = conn.send_command("show running-config")
        cfg_path = os.path.join(carpeta, f"{nombre}.cfg")
        with open(cfg_path, "w", encoding="utf-8") as f:
            f.write(cfg)

        lines = [f"===== {nombre} ({ip}) OK ====="]
        for cmd in COMANDOS:
            lines.append(f"--- {cmd}")
            lines.append(conn.send_command(cmd))

        if TFTP and nombre != "R-ISP":
            tftp_copy(conn, nombre)

        print(f"[OK]    {nombre} ({ip})")
        return "\n".join(lines)
    except Exception as exc:
        print(f"[ERROR] {nombre} ({ip}): {exc}", file=sys.stderr)
        return f"===== {nombre} ({ip}) ERROR: {exc} ====="
    finally:
        if conn is not None:
            conn.disconnect()


def main() -> None:
    fecha = datetime.datetime.now().strftime("%Y-%m-%d_%H%M")
    carpeta = os.path.join("respaldos", fecha)
    os.makedirs(carpeta, exist_ok=True)

    resumen = [backup_device(nombre, ip, carpeta) for nombre, ip in DEVICES.items()]

    resumen_path = os.path.join(carpeta, "resumen.txt")
    with open(resumen_path, "w", encoding="utf-8") as f:
        f.write("\n".join(resumen))

    print(f"Respaldos guardados en {carpeta}")


if __name__ == "__main__":
    main()
