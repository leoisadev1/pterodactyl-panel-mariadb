import {
  defineRailway,
  github,
  image,
  project,
  redis,
  service,
  volume,
} from "railway/iac";

const MARIADB_BOOT =
  '/bin/bash -lc \'export MARIADB_USER="${MARIADB_USER:-pterodactyl}"; export MARIADB_DATABASE="${MARIADB_DATABASE:-panel}"; exec docker-entrypoint.sh mariadbd\'';

export default defineRailway(() => {
  const cache = redis("Redis");

  const mariadbData = volume("mariadb-data");
  const panelData = volume("panel-data");

  const mariadb = service("MariaDB", {
    source: image("mariadb:11.8.8"),
    start: MARIADB_BOOT,
    deploy: {
      restartPolicyType: "ON_FAILURE",
      restartPolicyMaxRetries: 10,
    },
    volumeMounts: {
      "/var/lib/mysql": mariadbData,
    },
    env: {
      MARIADB_PASSWORD: cache.env.REDIS_PASSWORD,
      MARIADB_ROOT_PASSWORD: cache.env.REDIS_PASSWORD,
    },
  });

  const panel = service("panel", {
    source: github("leoisadev1/pterodactyl-panel-mariadb", { branch: "main" }),
    build: {
      builder: "DOCKERFILE",
    },
    healthcheck: "/auth/login",
    healthcheckTimeout: 300,
    deploy: {
      restartPolicyType: "ON_FAILURE",
      restartPolicyMaxRetries: 10,
    },
    networking: {
      serviceDomains: {
        "<hasDomain>": {},
      },
    },
    volumeMounts: {
      "/app/var": panelData,
    },
    env: {
      APP_URL: "https://${{RAILWAY_PUBLIC_DOMAIN}}",
      DB_HOST: mariadb.env.RAILWAY_PRIVATE_DOMAIN,
      DB_PASSWORD: mariadb.env.MARIADB_PASSWORD,
      REDIS_HOST: cache.env.RAILWAY_PRIVATE_DOMAIN,
      REDIS_PASSWORD: cache.env.REDIS_PASSWORD,
      ADMIN_PASSWORD: mariadb.env.MARIADB_PASSWORD,
    },
  });

  return project("Pterodactyl Panel + MariaDB", {
    resources: [cache, mariadb, mariadbData, panel, panelData],
  });
});
