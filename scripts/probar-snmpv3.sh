#!/bin/bash
# Consulta el sysName (OID 1.3.6.1.2.1.1.5) de los tres equipos por SNMPv3 authPriv
USER="snmp0682"
AUTH="admin0682"
PRIV="admin0682"
for IP in 10.6.82.1 10.6.82.2 10.6.82.3; do
  echo "== $IP =="
  snmpwalk -v3 -l authPriv -u "$USER" -a SHA -A "$AUTH" -x AES -X "$PRIV" "$IP" 1.3.6.1.2.1.1.5
done
