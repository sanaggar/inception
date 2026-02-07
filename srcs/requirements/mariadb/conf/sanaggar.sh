#!/bin/sh

apk add --no-cache mariadb mariadb-client gettext

# Prepare the data directory
if [ ! -d "/run/mysqld" ]; then
    mkdir -p /run/mysqld
    chown -R mysql:mysql /run/mysqld
fi

# Initialize MariaDB if necessary
if [ ! -d "/var/lib/mysql/mysql" ]; then
    mkdir -p "/var/lib/mysql/"
    chown -R mysql:mysql /var/lib/mysql
    mysql_install_db --user=mysql --ldata=/var/lib/mysql
fi

# Start MariaDB in the background to run SQL commands
/usr/bin/mysqld --user=mysql --skip-networking &

# Wait for MariaDB to start
until mysqladmin ping --silent; do
    echo "Waiting for MariaDB to start..."
    sleep 2
done

# Run the initialization SQL script
echo "Executing initialization SQL script..."
envsubst < /docker-entrypoint-initdb.d/init.sql | mysql -u root

# Stop the MariaDB server started in the background
mysqladmin -u root shutdown

# Start the MariaDB server
echo "Starting MariaDB..."
exec /usr/bin/mysqld --user=mysql --console --skip-name-resolve