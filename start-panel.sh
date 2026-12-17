#!/bin/sh
# Runs as the image CMD after the official entrypoint has waited for
# MariaDB, migrated, and seeded. Do not reimplement that setup.

cd /app

create_first_admin() {
  if [ -z "${ADMIN_EMAIL:-}" ] || [ -z "${ADMIN_PASSWORD:-}" ]; then
    echo "ADMIN_EMAIL or ADMIN_PASSWORD is unset. No first admin will be created." >&2
    return 0
  fi

  users=$(php artisan tinker --execute="echo 'users=' . \\Pterodactyl\\Models\\User::count();" 2>/dev/null | grep -o 'users=[0-9][0-9]*' | tail -n 1)
  users=${users#users=}

  if [ -z "$users" ]; then
    echo "Could not count Panel users. No first admin will be created." >&2
    return 0
  fi

  if [ "$users" != "0" ]; then
    echo "Users already exist ($users). Leaving the account list alone."
    return 0
  fi

  echo "Creating the first admin."
  if php artisan p:user:make \
    --email="$ADMIN_EMAIL" \
    --username="${ADMIN_USERNAME:-admin}" \
    --name-first="${ADMIN_FIRST_NAME:-Panel}" \
    --name-last="${ADMIN_LAST_NAME:-Administrator}" \
    --password="$ADMIN_PASSWORD" \
    --admin=1 \
    --no-interaction
  then
    echo "First admin created: $ADMIN_EMAIL"
  else
    echo "First admin creation failed. The Panel will still start." >&2
  fi
}

listen_on_platform_port() {
  listen_port="${PORT:-80}"
  conf=/etc/nginx/http.d/panel.conf
  if [ -f "$conf" ]; then
    sed -i "s/listen  *80;/listen ${listen_port};/" "$conf"
    echo "nginx listening on ${listen_port}"
  else
    echo "nginx Panel config missing at $conf" >&2
  fi
}

create_first_admin
listen_on_platform_port

exec supervisord -n -c /etc/supervisord.conf
