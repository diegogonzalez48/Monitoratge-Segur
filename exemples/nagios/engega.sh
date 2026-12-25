#!/usr/bin/env bash
set -e
grep -q '^cfg_dir=/etc/nagios4/conf.d' /etc/nagios4/nagios.cfg || echo 'cfg_dir=/etc/nagios4/conf.d' >> /etc/nagios4/nagios.cfg
nagios4 -v /etc/nagios4/nagios.cfg | tail -5
apachectl start
exec nagios4 /etc/nagios4/nagios.cfg
