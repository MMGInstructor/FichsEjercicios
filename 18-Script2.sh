#!/bin/bash
### Script a ejecutar en control tras la instalación de postfix
# Last Update: 6-Nov-2026

postconf -e "smtpd_sasl_auth_enable = yes" &>/dev/null
postconf -e "smtpd_sasl_type = dovecot" &>/dev/null
postconf -e "smtpd_sasl_path = private/auth" &>/dev/null
postconf -e "smtpd_recipient_restrictions =  permit_mynetworks, permit_sasl_authenticated, reject_unauth_destination" &>/dev/null
postconf -e "smtpd_tls_security_level = may" &>/dev/null
postconf -e "smtpd_tls_cert_file = /etc/pki/tls/certs/postfix.pem" &>/dev/null
postconf -e "smtpd_tls_key_file = /etc/pki/tls/private/postfix.pem" &>/dev/null
(echo "submission inet n       -       n       -       -       smtpd" >> /etc/postfix/master.cf) &>/dev/null
echo "Generating new postfix certificates... "
mv /etc/pki/tls/certs/postfix.pem /etc/pki/postfix/certs/postfix.pem.backup &>/dev/null
mv /etc/pki/tls/private/postfix.pem /etc/pki/postfix/private/postfix.pem.backup &>/dev/null

cat > /etc/pki/tls/postfix-openssl.cnf  << EOF
[ req ]
default_bits = 1024
encrypt_key = yes
distinguished_name = req_dn
x509_extensions = cert_type
prompt = no

[ req_dn ]
# country (2 letter code)
#C=FI

# State or Province Name (full name)
#ST=

# Locality Name (eg. city)
#L=Helsinki
	
# Organization (eg. company)
#O=Dovecot

# Organizational Unit Name (eg. section)
OU=SMTP server

# Common Name (*.example.com is also possible)
CN=smtp${X}.example.com
	
# E-mail contact
emailAddress=postmaster@example.com

[ cert_type ]
nsCertType = server
EOF

openssl req -new -x509 -nodes -config /etc/pki/tls/postfix-openssl.cnf -out /etc/pki/tls/certs/postfix.pem -keyout /etc/pki/tls/private/postfix.pem -days 365 &>/dev/null
chown root:root /etc/pki/tls/certs/postfix.pem /etc/pki/tls/private/postfix.pem &>/dev/null
chmod 0600 /etc/pki/tls/certs/postfix.pem /etc/pki/tls/private/postfix.pem &>/dev/null
openssl x509 -subject -fingerprint -noout -in /etc/pki/tls/certs/postfix.pem &>/dev/null

echo "Setting up user student... "
usermod -aG mail student &>/dev/null
cp /etc/pki/dovecot/certs/dovecot.pem /var/www/html/ &>/dev/null
chmod 444 /var/www/html/dovecot.pem

systemctl restart postfix

exit

