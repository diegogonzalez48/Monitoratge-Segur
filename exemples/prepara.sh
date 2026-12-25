#!/usr/bin/env bash
# Crea les contrasenyes, les claus i els certificats del laboratori. Es pot repetir: no trepitja res.
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p secrets/{web,web01,agent} dades/{copies,web01,textfile} copies
# Qui no sigui el propietari no pot entrar a la carpeta. A dins, els fitxers es poden llegir
# perquè cada contenidor els obre amb el seu propi usuari.
chmod 700 secrets copies

nova() { [ -s "secrets/$1" ] || openssl rand -hex "$2" | tr -d '\n' > "secrets/$1"; }
nova bd 24
nova grafana 12
nova snmp_auth 12
nova snmp_priv 12
nova agent/psk 32          # 256 bits: la clau que comparteixen el servidor i l'agent
nova clau_copies 32
[ -e secrets/zabbix_lectura ] || : > secrets/zabbix_lectura     # l'omple la L6

[ -s secrets/checkmk.env ] || printf 'CMK_PASSWORD=%s\n' "$(openssl rand -hex 12)" > secrets/checkmk.env
if [ ! -s secrets/pandora.env ]; then
  p=$(openssl rand -hex 12)
  printf 'DBPASS=%s\nMARIADB_PASSWORD=%s\nMARIADB_ROOT_PASSWORD=%s\nMARIADB_DATABASE=pandora\nMARIADB_USER=pandora\n' \
    "$p" "$p" "$(openssl rand -hex 12)" > secrets/pandora.env
fi

# Una CA de laboratori i un certificat per a cada web
if [ ! -s secrets/ca.crt ]; then
  openssl req -x509 -newkey rsa:3072 -nodes -days 825 -subj "/CN=CA del laboratori" \
    -addext "keyUsage=critical,keyCertSign,cRLSign" \
    -keyout secrets/ca.key -out secrets/ca.crt 2>/dev/null
fi
certificat() { # carpeta nom dies altres-noms
  openssl req -newkey rsa:2048 -nodes -subj "/CN=$2" -keyout "secrets/$1/ssl.key" -out secrets/peticio.csr 2>/dev/null
  openssl x509 -req -in secrets/peticio.csr -CA secrets/ca.crt -CAkey secrets/ca.key -CAcreateserial -days "$3" \
    -extfile <(printf 'subjectAltName=%s\nauthorityKeyIdentifier=keyid\nkeyUsage=critical,digitalSignature\nextendedKeyUsage=serverAuth\n' "$4") -out "secrets/$1/ssl.crt" 2>/dev/null
  rm secrets/peticio.csr
}
if [ "${1:-}" = "--web01" ]; then            # torna a fer el de web01 amb els dies que diguis
  certificat web01 web01.empresa.lab "${2:?Quants dies?}" "DNS:web01.empresa.lab,IP:172.30.60.21"
  echo "Certificat de web01: $2 dies"; chmod 644 secrets/web01/*; exit
fi
[ -s secrets/web/ssl.crt ] || certificat web mon01.empresa.lab 397 "DNS:mon01.empresa.lab,DNS:localhost,DNS:web,DNS:grafana,IP:127.0.0.1"
[ -s secrets/web01/ssl.crt ] || certificat web01 web01.empresa.lab 90 "DNS:web01.empresa.lab,IP:172.30.60.21"
[ -s secrets/web/dhparam.pem ] || openssl dhparam -dsaparam -out secrets/web/dhparam.pem 2048 2>/dev/null

find secrets -type f -exec chmod 644 {} +
chmod 600 secrets/ca.key secrets/clau_copies

# La còpia d'avui: el fitxer que vigilaran totes les eines
[ -n "$(ls dades/copies)" ] || head -c 200000 /dev/urandom > "dades/copies/copia-$(date +%F).tar.gz"
echo "Fet. Les contrasenyes són a $(pwd)/secrets"
