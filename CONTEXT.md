# Pterodactyl Panel on Railway

The Pterodactyl web UI, plus private MariaDB and Redis. Game servers are not part of this context.

## Language

**Panel**:
The Pterodactyl web application that operators log into.
_Avoid_: Pterodactyl, app, site, dashboard

**Wings**:
The daemon that runs game servers on a separate machine. Out of scope here.
_Avoid_: node agent, worker, game node

**First admin**:
The root user created on first boot when the users table is empty.
_Avoid_: owner, superuser, default user

**Panel volume**:
The disk mounted at `/app/var` that keeps the generated `APP_KEY` and `HASHIDS_SALT`.
_Avoid_: storage, data disk, app disk
