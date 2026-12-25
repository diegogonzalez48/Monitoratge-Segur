#!/bin/sh
# Un commutador de mentida: dos ports i SNMPv3 amb autenticació i xifratge. Res de v1 ni v2c.
set -e
ip link show gi0-1 >/dev/null 2>&1 || ip link add gi0-1 type veth peer name equip1
ip link show gi0-2 >/dev/null 2>&1 || ip link add gi0-2 type veth peer name equip2
for p in gi0-1 gi0-2 equip1 equip2; do ip link set "$p" up; done

cat > /etc/snmp/snmpd.conf <<FI
agentaddress udp:161
sysName sw01
sysLocation Armari de laboratori
sysContact monitoratge@empresa.lab
createUser monitor SHA-256 "$(cat /run/secrets/snmp_auth)" AES "$(cat /run/secrets/snmp_priv)"
rouser monitor authpriv
FI
exec snmpd -f -Lo -C -c /etc/snmp/snmpd.conf
