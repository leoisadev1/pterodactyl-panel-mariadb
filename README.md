# Deploy and Host Pterodactyl Panel + MariaDB on Railway

Run the Pterodactyl Panel on Railway with private MariaDB, Redis, a Panel volume, and a first admin on boot.

This is the Panel only. It does not run Wings or game servers.

## About Hosting Pterodactyl Panel + MariaDB

- `panel`: public [Pterodactyl Panel](https://github.com/pterodactyl/panel), pinned to `v1.15.3` by digest
- `MariaDB`: private MariaDB 11.8 with a volume at `/var/lib/mysql`
- `Redis`: private cache, session, and queue store
- Panel volume at `/app/var` so `APP_KEY` survives redeploys
- First admin created on first boot
- reCAPTCHA off, because the shipped keys 500 the login page

## After deploy

1. Open the Panel public URL.
2. Log in as `admin@example.com`.
3. The password is the Panel service variable `ADMIN_PASSWORD` (same value as the MariaDB password).
4. Change that password.
5. Add Wings nodes on machines that can run Docker and game ports.

## Common Use Cases

- Pterodactyl Panel hosting
- Game-server admin dashboards
- External Wings node management

## Dependencies for Pterodactyl Panel + MariaDB Hosting

The Panel needs MariaDB, Redis, the Panel volume, and Wings nodes you run yourself.

### Deployment Dependencies

- `APP_URL`: public Panel URL
- `DB_*`: private MariaDB
- `REDIS_*`: private Redis
- `ADMIN_PASSWORD`: first-admin password, generated

## Support checklist

If a deploy fails, include `panel`, `MariaDB`, and `Redis` deployment IDs, the Panel URL, and the first log lines about database, Redis, or admin creation.
