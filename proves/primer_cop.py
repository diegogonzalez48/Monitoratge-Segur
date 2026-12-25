"""El que a la L1 es fa amb el navegador: canviar la contrasenya d'Admin i crear un testimoni."""
import secrets
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "exemples/zabbix"))
from zbx import SECRETS, Zabbix  # noqa: E402

z = Zabbix()
z.token = z("user.login", username="Admin", password="zabbix")
nova = secrets.token_urlsafe(16)
z("user.update", userid="1", passwd=nova, current_passwd="zabbix")
(SECRETS / "zabbix_admin_contrasenya").write_text(nova)
z.token = None                  # la sessió vella ja no serveix: el canvi de contrasenya la tanca
z.token = z("user.login", username="Admin", password=nova)
t = z("token.create", name="guions", userid="1")["tokenids"]
(SECRETS / "zabbix_admin").write_text(z.crida("token.generate", t)[0]["token"])
print("Admin sense la contrasenya per defecte i testimoni creat")
