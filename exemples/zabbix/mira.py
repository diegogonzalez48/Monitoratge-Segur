#!/usr/bin/env python3
"""Els problemes que Zabbix veu ara mateix, de més greu a menys."""
from zbx import amb_token

GRAVETAT = ["Sense", "Informació", "Avís", "Mitjana", "Alta", "Desastre"]
z = amb_token()
problemes = z("trigger.get", output=["description", "priority"], filter={"value": 1}, monitored=True, skipDependent=True,
              expandDescription=True, selectHosts=["host"], group="Laboratori", sortfield="priority", sortorder="DESC")
for p in problemes:
    print(f"{GRAVETAT[int(p['priority'])]:<11} {p['hosts'][0]['host']:<6} {p['description']}")
print(f"{len(problemes)} problemes")
