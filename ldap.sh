#!/bin/bash

# ===========================================
# CONFIGURE LIBRENMS LDAP
# ===========================================

set -e

echo "=========================================="
echo "Configuring LibreNMS LDAP Integration"
echo "=========================================="

# Backup config
sudo cp /opt/librenms/config.php /opt/librenms/config.php.backup.$(date +%Y%m%d_%H%M%S)

# LDAP Configuration
LDAP_SERVER="192.168.1.10"  # GANTI dengan IP LDAP server Anda
LDAP_ADMIN_PASS="YourStrongPassword123!"  # GANTI dengan password admin LDAP
LDAP_BASE_DN="dc=example,dc=com"

echo "Adding LDAP configuration..."

sudo tee -a /opt/librenms/config.php > /dev/null <<EOF

// ==========================================
// LDAP Authentication
// ==========================================
\$config['auth_mechanism'] = 'ldap';

\$config['auth_ldap_version'] = 3;
\$config['auth_ldap_server'] = 'ldap://$LDAP_SERVER';
\$config['auth_ldap_port'] = 389;
\$config['auth_ldap_starttls'] = false;

// Bind user
\$config['auth_ldap_binduser'] = 'cn=admin,$LDAP_BASE_DN';
\$config['auth_ldap_bindpassword'] = '$LDAP_ADMIN_PASS';

// User search
\$config['auth_ldap_basedn'] = '$LDAP_BASE_DN';
\$config['auth_ldap_prefix'] = 'uid=';
\$config['auth_ldap_suffix'] = ',ou=People,$LDAP_BASE_DN';

// Group for admin
\$config['auth_ldap_groupbase'] = 'ou=Groups,$LDAP_BASE_DN';
\$config['auth_ldap_groups']['librenms-admins']['level'] = 10;
\$config['auth_ldap_groups']['librenms-admins']['groupdn'] = 'cn=librenms-admins,ou=Groups,$LDAP_BASE_DN';
\$config['auth_ldap_groupmemberattr'] = 'member';
\$config['auth_ldap_groupmembertype'] = 'fulldn';

// Settings
\$config['auth_ldap_timeout'] = 5;
\$config['auth_ldap_debug'] = true;
\$config['auth_ldap_wildcardusers'] = true;

EOF

sudo chown librenms:librenms /opt/librenms/config.php
sudo chmod 660 /opt/librenms/config.php

echo "Clearing cache..."
sudo su - librenms -c "cd /opt/librenms && php artisan config:cache"

echo "Restarting services..."
PHP_VERSION=$(php -v | head -n1 | cut -d' ' -f2 | cut -d'.' -f1,2)
sudo systemctl restart php$PHP_VERSION-fpm
sudo systemctl restart nginx

echo
echo "=========================================="
echo "✅ LDAP Configuration Complete!"
echo "=========================================="
echo
echo "🔐 Test Login:"
echo "   URL: http://$(hostname -I | awk '{print $1}')"
echo "   Username: agil"
echo "   Password: agilpassword"
echo
echo "📝 Troubleshooting:"
echo "   tail -f /opt/librenms/logs/librenms.log | grep -i ldap"
echo "=========================================="

exit 0