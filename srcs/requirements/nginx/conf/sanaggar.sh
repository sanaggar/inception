#!/bin/sh

# Wait for WordPress to be ready
echo "Waiting for WordPress"
while nc -z wordpress 9000 &>/dev/null; [ $? != 0 ]; do
	sleep 1
done
echo "Done waiting for WordPress"

# Start nginx
nginx -g "daemon off;"
