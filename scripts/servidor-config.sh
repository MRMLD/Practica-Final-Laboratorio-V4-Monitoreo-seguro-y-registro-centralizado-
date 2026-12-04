#!/bin/bash
# Ejecutar como root en SRV-MON-0682
hostnamectl set-hostname SRV-MON-0682

cat > /etc/netplan/01-ens4.yaml <<'NETPLAN'
network:
  version: 2
  ethernets:
    ens3:
      dhcp4: false
      addresses: [10.6.82.10/24]
    ens4:
      dhcp4: true
NETPLAN
netplan apply

mkdir -p /var/log/remote
cat > /etc/rsyslog.d/10-remote.conf <<'RSYSLOG'
module(load="imudp")
input(type="imudp" port="514")
template(name="PorIP" type="string" string="/var/log/remote/%FROMHOST-IP%.log")
template(name="Linea" type="string" string="%timegenerated:::date-rfc3339% %FROMHOST-IP% %rawmsg-after-pri%\n")
if ($fromhost-ip != '127.0.0.1') then {
    action(type="omfile" dynaFile="PorIP" template="Linea")
    stop
}
RSYSLOG
systemctl restart rsyslog
ss -ulnp | grep 514
