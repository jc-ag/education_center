#!/bin/bash
set -e

# Optionally generate config.php from environment variables.
# If you want to auto-generate config.php at container startup, set GENERATE_CONFIG=1.

CONFIG_FILE="/var/www/html/config.php"

if [ "${GENERATE_CONFIG:-0}" = "1" ] && [ ! -f "$CONFIG_FILE" ]; then
  echo "Generating config.php from environment variables"

  if [ -z "$DB_SERVER" ] || [ -z "$DB_USERNAME" ] || [ -z "$DB_PASSWORD" ] || [ -z "$DB_DATABASE" ]; then
    echo "ERROR: Missing required env vars. Please set DB_SERVER, DB_USERNAME, DB_PASSWORD, DB_DATABASE." >&2
    exit 1
  fi

  ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
  ADMIN_PASSWORD=${ADMIN_PASSWORD:-admin}
  ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}

  cat > "$CONFIG_FILE" <<EOF
<?php
	\$dbServer = '${DB_SERVER}';
	\$dbUsername = '${DB_USERNAME}';
	\$dbPassword = '${DB_PASSWORD}';
	\$dbDatabase = '${DB_DATABASE}';

	\$adminConfig = array(
		'adminUsername' => '${ADMIN_USERNAME}',
		'adminPassword' => md5('${ADMIN_PASSWORD}'),
		'notifyAdminNewMembers' => false,
		'defaultSignUp' => 1,
		'anonymousGroup' => 'anonymous',
		'anonymousMember' => 'guest',
		'groupsPerPage' => 10,
		'membersPerPage' => 10,
		'recordsPerPage' => 10,
		'custom1' => 'Full Name',
		'custom2' => 'Address',
		'custom3' => 'City',
		'custom4' => 'State',
		'MySQLDateFormat' => '%d.%m.%Y',
		'PHPDateFormat' => 'j.n.Y',
		'PHPDateTimeFormat' => 'd.m.Y, h:i a',
		'senderName' => 'Membership management',
		'senderEmail' => '${ADMIN_EMAIL}',
		'approvalSubject' => 'Your membership is now approved',
		'approvalMessage' => "Dear member,\n\nYour membership is now approved by the admin. You can log in to your account here:\nhttp://\\$_SERVER['HTTP_HOST']\n\nRegards,\nAdmin",
		'hide_twitter_feed' => false,
		'maintenance_mode_message' => '<b>Our website is currently down for maintenance</b><br>\r\nWe expect to be back in a couple hours. Thanks for your patience.',
		'mail_function' => 'mail',
		'smtp_server' => '',
		'smtp_encryption' => '',
		'smtp_port' => 25,
		'smtp_user' => '',
		'smtp_pass' => ''
	);
EOF

  chown www-data:www-data "$CONFIG_FILE"
fi

# Ensure webroot is owned by www-data (useful when mounting volumes)
chown -R www-data:www-data /var/www/html

exec "$@"
