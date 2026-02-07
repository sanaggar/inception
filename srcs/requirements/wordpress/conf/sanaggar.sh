#!/bin/sh

# Install necessary packages
apk add --no-cache php83 fcgi php83-cgi php83-mysqli php83-phar php83-mbstring php83-fpm netcat-openbsd vim

echo "Waiting for the MariaDB container..."
while ! nc -z mariadb 3306; do
    sleep 1
done
echo "The MariaDB container is ready."

# Check if WordPress is already installed
if [ ! -e "/var/www/html/wordpress/index.php" ]; then
    mkdir -p /var/www/html
    wget https://wordpress.org/latest.tar.gz
    tar xzf latest.tar.gz -C /var/www/html
    rm latest.tar.gz
    cd /var/www/html/wordpress
    wget "https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar" -O /usr/bin/wp
    chmod +x /usr/bin/wp
    ln -sf /usr/bin/php83 /usr/bin/php
fi

# Generate the wp-config.php file manually if it does not exist
if [ ! -f /var/www/html/wordpress/wp-config.php ]; then
    # Create the wp-config.php file
    wp config create --dbname="$MYSQL_DATABASE" --dbuser="$MYSQL_USER" --dbpass="$MYSQL_PASSWORD" --dbhost="$DB_HOST" --locale="fr_FR" --skip-check --extra-php

    # Install WordPress
    wp core install --url="$DOMAIN_NAME" --title="My WordPress Blog" --admin_user="$WP_ADMIN_USER" --admin_password="$WP_ADMIN_PASSWORD" --admin_email="$WP_ADMIN_EMAIL"

    wp user create $WP_USER $WP_USER_EMAIL --role=author --user_pass="$WP_USER_PASSWORD"

    # Install and activate a WordPress theme
    wp theme install twentytwenty --activate
fi

# Start php-fpm
php-fpm83 -F

