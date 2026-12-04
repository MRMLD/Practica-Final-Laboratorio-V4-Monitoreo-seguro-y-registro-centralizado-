<div align="center">

# 🛡️ Laboratorio V4
### Monitoreo seguro y registro centralizado

**Mario de Leon** · Matrícula **20250682** · Seguridad de Redes · Prof. Jonathan Rondon

<a href="https://youtu.be/c9colki-vPM"><img src="https://img.shields.io/badge/%E2%96%B6_VER_VIDEO_DE_DEMOSTRACI%C3%93N-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="Ver video"></a>

<br>

**📌 General**

<a href="#proposito"><img src="https://img.shields.io/badge/Prop%C3%B3sito-2563eb?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=readthedocs" alt="Prop%C3%B3sito"></a>
<a href="#topologia"><img src="https://img.shields.io/badge/Topolog%C3%ADa-2563eb?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=cisco" alt="Topolog%C3%ADa"></a>
<a href="#direccionamiento"><img src="https://img.shields.io/badge/Direccionamiento-2563eb?style=for-the-badge&labelColor=1e293b&logoColor=white" alt="Direccionamiento"></a>
<a href="#implementacion"><img src="https://img.shields.io/badge/Implementaci%C3%B3n-2563eb?style=for-the-badge&labelColor=1e293b&logoColor=white" alt="Implementaci%C3%B3n"></a>

**✅ Requisitos**

<a href="#base"><img src="https://img.shields.io/badge/1_Conectividad-16a34a?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=cisco" alt="1_Conectividad"></a>
<a href="#snmpv3"><img src="https://img.shields.io/badge/2_SNMPv3-16a34a?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=gnuprivacyguard" alt="2_SNMPv3"></a>
<a href="#zabbix"><img src="https://img.shields.io/badge/3_Zabbix-16a34a?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=zabbix" alt="3_Zabbix"></a>
<a href="#syslog"><img src="https://img.shields.io/badge/4_Syslog-16a34a?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=linux" alt="4_Syslog"></a>
<a href="#ntp"><img src="https://img.shields.io/badge/5_NTP-16a34a?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=clockify" alt="5_NTP"></a>

**📦 Archivos**

<a href="#configuraciones"><img src="https://img.shields.io/badge/Configuraciones-7c3aed?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=fortinet" alt="Configuraciones"></a>
<a href="#scripts"><img src="https://img.shields.io/badge/Scripts-7c3aed?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=gnubash" alt="Scripts"></a>
<a href="#estructura"><img src="https://img.shields.io/badge/Estructura-7c3aed?style=for-the-badge&labelColor=1e293b&logoColor=white&logo=github" alt="Estructura"></a>

</div>

---

<a id="video"></a>
## Video de demostración

> **Mira la demostración completa en vivo (máx. 10 min):** [https://youtu.be/c9colki-vPM](https://youtu.be/c9colki-vPM)

<div align="center">

<a href="https://youtu.be/c9colki-vPM"><img src="https://img.youtube.com/vi/c9colki-vPM/maxresdefault.jpg" alt="Video de demostración" width="560"></a>

</div>

---

<a id="proposito"></a>
## Propósito del laboratorio

El equipo de operaciones necesita visibilidad de los equipos de red sin exponer sus credenciales. Este laboratorio, montado en PNETLab, resuelve ese escenario con cuatro piezas:

- **SNMPv3** con autenticación y cifrado (`authPriv`), solo lectura y limitado por ACL al servidor de monitoreo.
- **Zabbix** para monitorear el router, el switch y el FortiGate con datos reales, y una alerta por caída de interfaz.
- **Syslog centralizado** en el servidor, con los eventos de los tres equipos.
- **NTP autenticado** en los equipos Cisco y marcas de tiempo completas en los logs.

**Equipos de red:** 1 router Cisco, 1 switch Cisco y 1 FortiGate (FortiOS 7.0.9). **Equipo final:** 1 servidor Linux de monitoreo (Zabbix 6.2 y rsyslog), más un PC Windows para administrar el FortiGate por GUI.

---

<a id="topologia"></a>
## Topología

![Topología del laboratorio](images/00-topologia.png)

*Topología en PNETLab con nombre, matrícula, materia y maestro.*

### Dispositivos

| Dispositivo | Nodo PNETLab | Función |
|---|---|---|
| R1-0682 | Cisco IOL L3 | Router, NAT hacia internet y servidor NTP |
| SW1-0682 | Cisco IOL L2 | Switch de la LAN de monitoreo |
| FW1-0682 | FortiGate 7.0.9 | Firewall administrado por GUI |
| SRV-MON-0682 | Ubuntu 20.04 con Zabbix 6.2 | Monitoreo (Zabbix) y receptor syslog |
| PC-Win | Windows | Administración del FortiGate y acceso web a Zabbix |

### Conexiones

| Origen | Destino | Función |
|---|---|---|
| R1 e0/0 | Nube Net | WAN (DHCP) |
| R1 e0/1 | SW1 e0/0 | LAN de monitoreo |
| R1 e0/2 | SW1 e0/1 | Enlace de prueba para la alerta de interfaz |
| SW1 e0/2 | FW1 port1 | LAN de monitoreo |
| SW1 e0/3 | SRV-MON e0 | LAN de monitoreo |
| SRV-MON e1 | Nube Management | Internet y acceso por SSH (DHCP) |
| FW1 port2 | PC-Win e0 | Red de administración |

---

<a id="direccionamiento"></a>
## Direccionamiento

El direccionamiento se basa en la matrícula 20250682, sin la parte del año (2025): **0682**. De ahí salen las redes `10.6.82.0/24` y `10.82.6.0/24`.

| Dispositivo | Interfaz | Dirección IP | Red |
|---|---|---|---|
| R1-0682 | e0/0 | DHCP (nube Net) | WAN |
| R1-0682 | e0/1 | 10.6.82.1/24 | LAN de monitoreo |
| SW1-0682 | Vlan1 | 10.6.82.2/24 (gateway 10.6.82.1) | LAN de monitoreo |
| FW1-0682 | port1 | 10.6.82.3/24 | LAN de monitoreo |
| SRV-MON-0682 | ens3 (e0) | 10.6.82.10/24 | LAN de monitoreo |
| SRV-MON-0682 | ens4 (e1) | DHCP (nube Management) | Gestión |
| FW1-0682 | port2 | 10.82.6.1/24 | Administración |
| PC-Win | Ethernet | 10.82.6.10/24 (gateway 10.82.6.1) | Administración |

### Parámetros de laboratorio

Son credenciales de laboratorio, sencillas a propósito.

| Elemento | Valor |
|---|---|
| Usuario y grupo SNMPv3 | `snmp0682` y `GRP0682` |
| Autenticación SNMPv3 | SHA, clave `admin0682` |
| Cifrado SNMPv3 | AES-128, clave `admin0682` |
| ACL de SNMP | `ACL-SNMP`: solo permite `10.6.82.10` |
| NTP autenticado | MD5, key 1, clave `ntp0682` |
| Servidor syslog | `10.6.82.10`, UDP 514 |

---

<a id="implementacion"></a>
## Descripción de lo implementado

| # | Requisito | Qué se implementó |
|---|---|---|
| 1 | Direccionamiento y conectividad base | Hostnames con la matrícula (`-0682`), IPs basadas en 0682, NAT en R1 y pruebas de conectividad entre todos los equipos |
| 2 | SNMPv3 | Usuario `authPriv` (SHA + AES-128) de solo lectura en R1, SW1 y FW1, con ACL al servidor en los equipos Cisco y captura que demuestra el cifrado |
| 3 | Zabbix | Tres hosts por SNMPv3 con datos reales y un trigger por caída de interfaz, disparado y recuperado |
| 4 | Syslog | rsyslog en el servidor recibe los logs de los tres equipos, un archivo por equipo, con un evento demostrado de cada uno |
| 5 | NTP | R1 como servidor NTP; SW1 sincronizado con autenticación MD5; FW1 sincronizado con R1; marcas de tiempo con año, milisegundos y zona horaria |

El FortiGate se administró por GUI desde PC-Win. Los ajustes de NTP, el usuario SNMPv3 y el envío de syslog se aplicaron con la consola CLI integrada en la GUI; sus equivalentes están en [`scripts/FW1-0682-cli.txt`](scripts/FW1-0682-cli.txt).

---

<a id="base"></a>
## 1. Direccionamiento y conectividad base

Cada equipo tiene el hostname con la matrícula y la IP del plan de direccionamiento.

**R1-0682**

![IPs de R1](images/01-r1-ip.png)

**SW1-0682**

![IPs de SW1](images/02-sw1-ip.png)

**FW1-0682** (Network > Interfaces)

![Interfaces del FortiGate](images/03-fw1-interfaces.png)

**SRV-MON-0682**

![IPs del servidor](images/04-srv-ip.png)

**PC-Win**

![IP del Windows](images/05-win-ipconfig.png)

### Pruebas de conectividad

**Desde SW1** hacia R1, el FortiGate y el servidor.

![Ping desde SW1](images/06a-ping-sw1.png)

**Desde R1** hacia SW1, el FortiGate, el servidor e internet.

![Ping desde R1](images/06b-ping-r1.png)

**Desde PC-Win** hacia el FortiGate (port2), R1 y SW1. El tráfico hacia la LAN de monitoreo pasa por el FortiGate gracias a la política `ADMIN-A-MON`.

![Ping desde Windows, parte 1](images/06c-ping-win1.png)

**Desde PC-Win** hacia el FortiGate (port1) y el servidor.

![Ping desde Windows, parte 2](images/06c-ping-win2.png)

**Desde el servidor** hacia R1, SW1 y el FortiGate.

![Ping desde el servidor](images/06d-ping-srv.png)

**Desde el FortiGate** hacia R1, SW1 y el servidor.

![Ping desde el FortiGate](images/06e-ping-fw1.png)

---

<a id="snmpv3"></a>
## 2. SNMPv3 autenticado y cifrado

R1 y SW1 usan un grupo `GRP0682` de solo lectura (`read V-RO`), nivel `priv`, y un usuario `snmp0682` con SHA y AES-128. Ambos están limitados por la ACL `ACL-SNMP`, que solo permite el servidor `10.6.82.10`.

```
ip access-list standard ACL-SNMP
 permit host 10.6.82.10
 deny any log
snmp-server view V-RO iso included
snmp-server group GRP0682 v3 priv read V-RO access ACL-SNMP
snmp-server user snmp0682 GRP0682 v3 auth sha admin0682 priv aes 128 admin0682 access ACL-SNMP
```

Los usuarios SNMPv3 no aparecen en el `running-config`; se comprueban con `show snmp user`.

**R1-0682**

![SNMP en R1](images/10-r1-snmp.png)

**SW1-0682**

![SNMP en SW1](images/11-sw1-snmp.png)

**FW1-0682** (System > SNMP): agente activo y usuario SNMPv3 `snmp0682`.

![SNMP en el FortiGate](images/12-fw1-snmp-gui.png)

### Consulta SNMPv3 desde el servidor

El servidor consulta el nombre de los tres equipos con las credenciales SNMPv3.

![snmpwalk a los tres equipos](images/13-snmpwalk.png)

### Evidencia de que los datos van cifrados

Captura del tráfico UDP 161 analizada con `tshark`: la versión es SNMPv3, las banderas muestran autenticación y cifrado (`Encrypted: Set`, `Authenticated: Set`) y el contenido viaja como `encryptedPDU`, sin datos legibles.

![Captura SNMPv3 cifrada](images/14-wireshark-cifrado.png)

Contenido crudo de la captura: los paquetes no son legibles y el nombre `R1-0682` no aparece en claro (cero coincidencias).

![Bytes crudos de la captura](images/14b-bytes-crudos.png)

---

<a id="zabbix"></a>
## 3. Zabbix

Los tres equipos se agregaron como hosts con una interfaz SNMP y las siguientes credenciales: SNMPv3, nivel `authPriv`, SHA1 y AES128.

| Host | IP | Plantilla |
|---|---|---|
| R1-0682 | 10.6.82.1 | Cisco IOS by SNMP |
| SW1-0682 | 10.6.82.2 | Cisco IOS by SNMP |
| FW1-0682 | 10.6.82.3 | Network Generic Device by SNMP |

**Hosts con la disponibilidad SNMP en verde**

![Hosts de Zabbix](images/20-zabbix-hosts.png)

**Configuración de la interfaz SNMPv3 de un host**

![Interfaz SNMPv3 en Zabbix](images/21-zabbix-interfaz-snmpv3.png)

### Datos reales

**R1-0682**

![Latest data de R1](images/22-latest-r1.png)

**SW1-0682**

![Latest data de SW1](images/23-latest-sw1.png)

**FW1-0682**

![Latest data del FortiGate](images/24-latest-fw1.png)

### Alerta por caída de interfaz

El trigger vigila el estado operativo de `Ethernet0/2` de R1, el enlace de prueba con SW1. Se dispara cuando el estado pasa a `down` (valor 2).

```
last(/R1-0682/net.if.status[ifOperStatus.3])=2
```

**Trigger creado**

![Trigger de caída de interfaz](images/25-trigger.png)

**Se apaga la interfaz en R1**

![Shutdown de Ethernet0/2](images/26-shutdown.png)

**Alerta en estado PROBLEM**

![Alerta disparada](images/27-problema.png)

**Alerta en estado RESOLVED** tras volver a encender la interfaz

![Alerta resuelta](images/28-resuelto.png)

---

<a id="syslog"></a>
## 4. Syslog centralizado

El servidor usa rsyslog escuchando en UDP 514 y guarda un archivo por cada equipo en `/var/log/remote/`, con el nombre de la IP de origen.

```
module(load="imudp")
input(type="imudp" port="514")
template(name="PorIP" type="string" string="/var/log/remote/%FROMHOST-IP%.log")
template(name="Linea" type="string" string="%timegenerated:::date-rfc3339% %FROMHOST-IP% %rawmsg-after-pri%\n")
if ($fromhost-ip != '127.0.0.1') then {
    action(type="omfile" dynaFile="PorIP" template="Linea")
    stop
}
```

**Configuración del receptor en el servidor**

![Configuración de rsyslog](images/30-rsyslog.png)

### Envío de logs desde los equipos

**R1-0682**

![Logging en R1](images/31-r1-logging.png)

**SW1-0682**

![Logging en SW1](images/32-sw1-logging.png)

**FW1-0682** (Log & Report > Log Settings)

![Log settings del FortiGate](images/33-fw1-log-settings.png)

### Un evento de cada equipo recibido en el servidor

**R1-0682**: cambio de estado de la interfaz `Ethernet0/2`.

![Syslog de R1](images/34-syslog-r1.png)

**SW1-0682**: mensaje `%SYS-5-CONFIG_I` por un cambio de configuración.

![Syslog de SW1](images/35-syslog-sw1.png)

**FW1-0682**: evento del sistema del FortiGate.

![Syslog del FortiGate](images/36-syslog-fw1.png)

**FW1-0682**: los mismos eventos en la GUI (Log & Report > System Events).

![System Events del FortiGate](images/37-fw1-system-events.png)

---

<a id="ntp"></a>
## 5. NTP autenticado y marcas de tiempo

R1 es el servidor NTP de la red (`ntp master 3`) y SW1 se sincroniza con él usando autenticación MD5 (key 1). El FortiGate se sincroniza con R1 como cliente.

```
! R1
ntp authentication-key 1 md5 ntp0682
ntp authenticate
ntp trusted-key 1
ntp master 3

! SW1
ntp authentication-key 1 md5 ntp0682
ntp authenticate
ntp trusted-key 1
ntp server 10.6.82.1 key 1
```

**R1-0682**: reloj sincronizado como servidor (stratum 3).

![NTP en R1](images/40-r1-ntp.png)

**SW1-0682**: sincronizado con R1 usando autenticación.

![NTP en SW1](images/41-sw1-ntp.png)

**FW1-0682**: sincronizado con `10.6.82.1`.

![NTP en el FortiGate](images/42-fw1-ntp.png)

**FW1-0682**: hora correcta en el Dashboard.

![Hora del FortiGate](images/43-fw1-dashboard-hora.png)

### Marcas de tiempo en los logs

Los equipos Cisco registran los logs con fecha completa, año, milisegundos y zona horaria (`service timestamps log datetime msec localtime show-timezone year`).

![Logs con marcas de tiempo](images/44-timestamps.png)

---

<a id="configuraciones"></a>
## Configuraciones de cada equipo

| Equipo | Archivo | Contenido |
|---|---|---|
| R1-0682 | [`configs/R1-0682.txt`](configs/R1-0682.txt) | `show running-config` |
| SW1-0682 | [`configs/SW1-0682.txt`](configs/SW1-0682.txt) | `show running-config` |
| FW1-0682 | [`configs/FW1-0682.txt`](configs/FW1-0682.txt) | Configuración por CLI (interfaces, política, NTP, SNMP, syslog) |
| SRV-MON-0682 | [`configs/SRV-MON-0682.txt`](configs/SRV-MON-0682.txt) | Hostname, red, netplan y rsyslog |

---

<a id="scripts"></a>
## Scripts utilizados

| Script | Descripción |
|---|---|
| [`scripts/R1-0682.txt`](scripts/R1-0682.txt) | Configuración completa del router |
| [`scripts/SW1-0682.txt`](scripts/SW1-0682.txt) | Configuración completa del switch |
| [`scripts/FW1-0682-cli.txt`](scripts/FW1-0682-cli.txt) | Equivalente en CLI de la configuración del FortiGate |
| [`scripts/servidor-config.sh`](scripts/servidor-config.sh) | Red, hostname y receptor syslog del servidor |
| [`scripts/probar-snmpv3.sh`](scripts/probar-snmpv3.sh) | Consulta SNMPv3 del nombre de los tres equipos |

---

<a id="estructura"></a>
## Estructura del repositorio

```
.
├── README.md
├── configs/
│   ├── R1-0682.txt
│   ├── SW1-0682.txt
│   ├── FW1-0682.txt
│   └── SRV-MON-0682.txt
├── scripts/
│   ├── R1-0682.txt
│   ├── SW1-0682.txt
│   ├── FW1-0682-cli.txt
│   ├── servidor-config.sh
│   └── probar-snmpv3.sh
└── images/
    └── (40 capturas de evidencia)
```
