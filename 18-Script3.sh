#!/bin/bash
#### Script a ejecutar en server1 antes de empezar
#Last Update: 6-Nov-2026

dnf -y install mutt &>/dev/null
mkdir -p /home/student/Mail &>/dev/null
chown student:student /home/student/Mail &>/dev/null
wget -O /home/student/.mutt_certificates http://control.example.com/dovecot.pem &>/dev/null
chown student:student /home/student/.mutt_certificates &>/dev/null
chmod 600 /home/student/.mutt_certificates &>/dev/null
