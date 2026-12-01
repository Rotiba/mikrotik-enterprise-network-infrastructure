#!/bin/bash

# ==================================================
# ENTERPRISE MAIL SERVER INSTALLATION
# Heritage Worldwide Synergy Ltd
# Author: Rotiba Oluwafemi David
# Platform: Ubuntu Server 24.04 LTS
# Environment: Isolated Reference Lab
# ==================================================

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "Run this script using sudo."
    exit 1
fi

MAIL_DOMAIN="corp.example.test"
MAIL_HOSTNAME="mail01.corp.example.test"

# 1. Configure server hostname

hostnamectl set-hostname "$MAIL_HOSTNAME"

# 2. Update package information

apt-get update

# 3. Configure Postfix installation defaults

echo "postfix postfix/mailname string $MAIL_DOMAIN" \
    | debconf-set-selections

echo "postfix postfix/main_mailer_type select Internet Site" \
    | debconf-set-selections

# 4. Install enterprise mail packages

DEBIAN_FRONTEND=noninteractive apt-get install -y \
    postfix \
    dovecot-core \
    dovecot-imapd \
    mailutils \
    openssl \
    dnsutils \
    ufw

# 5. Stop mail services pending secure configuration

systemctl stop postfix dovecot

# 6. Enable services for future startup

systemctl enable postfix
systemctl enable dovecot

# 7. Verify installed packages

dpkg -l | grep -E 'postfix|dovecot'

echo "Mail server packages installed."
echo "Configure TLS, authentication and firewall next."
echo "Do not expose this reference server to the internet."

# END OF INSTALLATION SCRIPT
Ubuntu enterprise mail server installation script
