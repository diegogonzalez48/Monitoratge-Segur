#!/usr/bin/env bash
# Un «agent» de Pandora fet a mà: un XML amb una dada, deixat on el servidor el recull.
set -euo pipefail
cd "$(dirname "$0")/.."
hores=$(comprovacio/check_copia.sh --hores dades/copies)
fitxer="srv01.$(date +%s).data"
cat > "/tmp/$fitxer" <<FI
<?xml version='1.0' encoding='UTF-8'?>
<agent_data agent_name='srv01' agent_alias='srv01' interval='300' os_name='Linux' os_version='Laboratori' version='1.0' timestamp='AUTO' address='172.30.60.11' group='Servers'>
  <module>
    <name><![CDATA[Hores des de l'ultima copia]]></name>
    <type><![CDATA[generic_data]]></type>
    <data><![CDATA[$hores]]></data>
    <min_warning>26</min_warning><max_warning>50</max_warning>
    <min_critical>50</min_critical><max_critical>0</max_critical>
  </module>
</agent_data>
FI
docker compose cp "/tmp/$fitxer" "pandora:/var/spool/pandora/data_in/$fitxer" 2>/dev/null
docker compose exec -T pandora sh -c "chown pandora: /var/spool/pandora/data_in/$fitxer 2>/dev/null || chmod 666 /var/spool/pandora/data_in/$fitxer"
rm "/tmp/$fitxer"
echo "Enviat: $hores h"
