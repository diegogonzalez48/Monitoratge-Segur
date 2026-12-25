FROM ubuntu:26.04
RUN apt-get update -q \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends \
      nagios4 nagios4-cgi monitoring-plugins-basic monitoring-plugins-standard apache2 \
 && rm -rf /var/lib/apt/lists/* \
 && a2enmod -q cgi auth_digest authz_groupfile >/dev/null \
 && printf 'Listen 80\nServerName nagios\n' > /etc/apache2/ports.conf
COPY engega.sh /engega.sh
CMD ["bash", "/engega.sh"]
