<div align="center">

<img src="img/banner.svg" alt="Red Empresarial Segura - Net Core" width="100%"/>

<br/>

<!-- Texto animado tipo máquina de escribir -->
<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=18&duration=3000&pause=1000&color=00E5FF&center=true&vCenter=true&width=750&lines=Conectando+5+ciudades+de+Rep%C3%BAblica+Dominicana+%F0%9F%87%A9%F0%9F%87%B4;3%2C800+empleados+%7C+Crecimiento+proyectado+%2B40%25+a+5+a%C3%B1os+%F0%9F%93%88;Alta+disponibilidad+con+HSRPv2%2C+LACP+y+OSPFv2+Multi%C3%A1rea+%E2%9A%A1;T%C3%BAneles+cifrados+GRE%2FIPsec+%2B+Automatizaci%C3%B3n+en+Python+%F0%9F%94%90" alt="Typing SVG" />

<br/>

![ITLA](https://img.shields.io/badge/ITLA-REDES%20Y%20SEGURIDAD-00e5ff?style=for-the-badge&labelColor=0d1117)
![PNETLab](https://img.shields.io/badge/SIMULADOR-PNETLAB%204.2.8-7c3aed?style=for-the-badge&labelColor=0d1117)
![OSPFv2](https://img.shields.io/badge/OSPFv2-ÁREAS%200%20A%204-22c55e?style=for-the-badge&labelColor=0d1117)
![HSRP](https://img.shields.io/badge/HSRPv2-BALANCEO%20ACTIVO-ec4899?style=for-the-badge&labelColor=0d1117)
![IPsec](https://img.shields.io/badge/VPN-GRE%20SOBRE%20IPSEC-ef4444?style=for-the-badge&labelColor=0d1117)
![Python](https://img.shields.io/badge/PYTHON-NETMIKO%20AUTO-f59e0b?style=for-the-badge&labelColor=0d1117)

**👨‍🏫 Product Owner / Docente:** Prof. Onel Luis Pelegrino &nbsp;|&nbsp; **📘 Asignatura:** TI-203 (ENSA) &nbsp;|&nbsp; **🏢 Cliente:** `netcore.com.do`

</div>

---

## 🚀 ¿De qué va esta red?

Diseñamos y levantamos desde cero la columna vertebral de **Net Core** (`netcore.com.do`), una infraestructura empresarial multisede pensada para que **ni las llamadas del Call Center, ni las ventas web, ni las sucursales se detengan jamás** — con capacidad lista para crecer un **40% en los próximos 5 años**.

| 🛡️ Pilar de Diseño | ⚙️ ¿Cómo lo resolvimos? | 📍 ¿Dónde vive? |
| :--- | :--- | :--- |
| **Segmentación inteligente** | VLANs departamentales (`10` a `60`), `VLAN 99` Gestión, `VLAN 999` Nativa y `VLAN 666` (puertos apagados) | Todas las sedes (16 switches) |
| **Cero caídas de Gateway** | **HSRPv2** (`.1` VIP, `.2` DSW1, `.3` DSW2) con balanceo por VLAN y `preempt` | Santo Domingo (HQ) y Santiago |
| **Redundancia en Capa 2** | **EtherChannel (LACP)** + **Rapid-PVST+** con Root Bridge alineado al HSRP activo | Núcleo colapsado y sucursales |
| **Enrutamiento Multiárea** | **OSPFv2** (Área 0 Hub/Túneles, Área 1 Stub, Áreas 2–4 Sucursales) con autenticación MD5 | Toda la topología WAN/LAN |
| **Túneles Cifrados WAN** | **GRE sobre IPsec** (AES-256, SHA-256, DH-14, MTU 1400 / MSS 1360) + PAT y NAT estática | Enlaces `R-HQ` ↔ Sucursales |
| **Blindaje Total (L2 & L3)** | Port-Security, DHCP Snooping, DAI, BPDU/Root Guard, SSHv2 (RSA 2048), AAA/RADIUS y ACLs | Acceso, Distribución y Borde |
| **Voz Nítida y Auto-Backup** | **QoS** (`DSCP EF` + LLQ 30% para Voz) + script `backup_netcore.py` con **Netmiko** + TFTP | Borde WAN y `Srv-Syslog` |

---

## 🗺️ Mapa de Sedes y Direccionamiento (`172.16.0.0/16`)

<details>
<summary><b>👆 Haz clic aquí para desplegar el resumen rápido de subredes por sede</b></summary>
<br/>

| 🏙️ Sede | 👥 Empleados | 🌐 Bloque VLSM | 🔀 Área OSPF | 🏗️ Arquitectura |
| :--- | :---: | :---: | :---: | :--- |
| **Santo Domingo (HQ)** | `2,000` | `172.16.0.0/19` | `Área 0` (Hub) | Núcleo colapsado (2 DSW) + 4 Acceso/DC + 6 Servidores |
| **Santiago** | `1,200` | `172.16.32.0/20` | `Área 1` (Stub) | Distribución redundante (2 DSW) + 2 Switches de acceso |
| **La Romana** | `200` | `172.16.48.0/23` | `Área 2` | Router-on-a-Stick + 2 Switches en EtherChannel LACP |
| **Puerto Plata** | `200` | `172.16.50.0/23` | `Área 3` | Router-on-a-Stick + 2 Switches en EtherChannel LACP |
| **Barahona** | `200` | `172.16.52.0/23` | `Área 4` | Router-on-a-Stick + 2 Switches en EtherChannel LACP |
| **Infraestructura & VPN** | — | `172.16.250–255.0/24` | `Área 0 / 1` | Loopbacks (`.250`), Túneles GRE (`.254`), P2P (`.255`) |
| **WAN Pública (Lab)** | — | `135.0.0.0/27` | `ASBR / NAT` | Salida hacia `R-ISP` (`8.8.8.8/32`) y NAT Web (`135.0.0.3`) |

</details>

---

## 🧑‍💻 El Dream Team de Net Core

> *"Cada integrante domina su especialidad y está listo para defender también el terreno de sus compañeros."*

| # | 👤 Integrante | 🆔 Matrícula | 🎯 Rol en la Misión | 🛡️ Superpoderes Técnicos |
| :---: | :--- | :---: | :--- | :--- |
| **1** | **Hanna Espinal** | `2025-0032` | **Scrum Master & Documentación** | Gestión ágil (4 Sprints), cotización con ITBIS, bitácora OSI e informe APA 7 |
| **2** | **Abraham Veloz** | `2025-0670` | **Arquitecto de Red e Integración** | Diseño VLSM (+40%), topología multisede, VLANs, LACP, Rapid-PVST+ e HSRPv2 |
| **3** | **Ramon Diaz** | `2025-0165` | **Ingeniero de Enrutamiento y WAN** | OSPFv2 multiárea, Stub, ruta por defecto, NAT/PAT, VPN GRE/IPsec y WAN |
| **4** | **Ashley Pérez** | `2024-0461` | **Especialista en Seguridad Capa 2** | Port-Security, DHCP Snooping, DAI, BPDU Guard, Root Guard y VLAN 666 |
| **5** | **Brayan Pineda** | `2023-0540` | **Ingeniero de Seguridad Capa 3** | Hardening (SSHv2 RSA 2048), AAA con RADIUS y ACLs nombradas |
| **6** | **Raúl Sanchez** | `2025-2159` | **Ingeniero de Servicios y QoS** | Servidores Data Center (DNS, DHCP, Web, Mail), QoS de voz y virtualización |
| **7** | **Winny Peña** | `2024-2204` | **Ingeniera de Operaciones & Auto** | CDP/LLDP, NTP, Syslog, SNMP, respaldos TFTP y script Python (Netmiko) |

---

## 🖼️ Topología en PNETLab

<div align="center">
  <img src="img/topologia.png" alt="Topología implementada en PNETLab - Net Core" width="100%"/>
  <br/>
  <sub><b>Figura 1.</b> Arquitectura multisede completa en PNETLab: 5 sedes interconectadas sobre GRE/IPsec y OSPFv2 Multiárea.</sub>
</div>

<br/>

<details>
<summary><b>🖥️ Ver inventario rápido de nodos de la maqueta</b></summary>
<br/>

| Dispositivo | Función en la Red |
| :--- | :--- |
| **`R-ISP`** | Simulación de proveedor de Internet (`135.0.0.0/27` y servidor público `8.8.8.8/32`) |
| **`R-HQ`** | Router de borde Sede Central: ASBR OSPF, PAT, NAT estática web y Hub VPN GRE/IPsec |
| **`R-STI` / `R-ROM` / `R-PPL` / `R-BAR`** | Routers de borde en sucursales (ABRs OSPF Áreas 1–4, PAT local y extremos VPN) |
| **`DSW1-HQ` / `DSW2-HQ`** | Switches L3 de núcleo colapsado en HQ: Enrutamiento inter-VLAN, HSRPv2, LACP y STP |
| **`DSW1-STI` / `DSW2-STI`** | Switches L3 redundantes de distribución en Santiago |
| **`ASW-A1/A2` & `SW-DC1/DC2`** | Switches L2 de acceso (Edificio A) y Data Center (Edificio B) en Santo Domingo |
| **`SW1–2` (STI, ROM, PPL, BAR)** | Switches L2 de acceso departamental en las cuatro sucursales |
| **Servidores VLAN 60 (`172.16.25.70–75`)** | `Srv-DNS`, `Srv-DHCP`, `Srv-Web`, `Srv-Mail`, `Srv-RADIUS` y `Srv-Syslog` |

</details>

---

## 📚 Documentación Oficial (Entregables)

| # | 📄 Documento | Descripción |
| :---: | :--- | :--- |
| **01** | [🏢 Documentación Institucional](04_Documentacion_y_Scrum/documentacion_institucional_netcore.pdf) | Quiénes somos, misión, visión, valores, catálogo de servicios y perfiles del equipo |
| **02** | [📘 Informe Académico (APA 7)](04_Documentacion_y_Scrum/informe_academico_apa7_netcore.pdf) | Justificación técnica, VLSM, diagramas, seguridad, QoS, virtualización y análisis crítico |
| **03** | [🛠️ Bitácora de Incidentes (OSI)](04_Documentacion_y_Scrum/bitacora_incidentes_netcore.pdf) | 15 incidentes reales (`NC-INC-001` a `015`) diagnosticados y resueltos capa por capa |
| **04** | [💰 Cotización con ITBIS](04_Documentacion_y_Scrum/cotizacion_implementacion_netcore.pdf) | Presupuesto detallado (`US$ 993,501` con 18% ITBIS) y cronograma de 14 semanas |
| **05** | [📊 Evidencia Scrum y Actas](04_Documentacion_y_Scrum/evidencia_scrum_netcore.pdf) | Product Backlog, Sprint Planning, Dailies, Reviews, Retrospectives y Burndown |

---

## 🗂️ Explorador del Repositorio

| 📁 Carpeta | Contenido |
| :--- | :--- |
| [`01_Topologias_Sprints/`](01_Topologias_Sprints/) | 📦 Exportaciones funcionales de la topología en PNETLab por sprint |
| [`02_Running_Configs/`](02_Running_Configs/) | 💾 Configuraciones activas (`show running-config`) de todos los equipos |
| [`03_Scripts_Automatizacion/`](03_Scripts_Automatizacion/) | 🐍 Script `backup_netcore.py` con Netmiko para respaldo automático por SSH/TFTP |
| [`04_Documentacion_y_Scrum/`](04_Documentacion_y_Scrum/) | 📄 Todos los entregables oficiales en formato PDF |
| [`img/`](img/) | 🎨 Banner animado (`banner.svg`) y captura general de la topología (`topologia.png`) |

---

<div align="center">

### ⚡ Estado del Proyecto: `100% COMPLETADO`
![Progreso](https://geps.dev/progress/100)

🎓 **Instituto Tecnológico de las Américas (ITLA)** · *Redes Empresariales, Seguridad y Automatización (TI-203)*  
Hecho con rigor técnico y trabajo en equipo por **Net Core** (`netcore.com.do`) 🚀

</div>
