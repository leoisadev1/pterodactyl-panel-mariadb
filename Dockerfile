# Pin the Panel by tag and digest. :latest made two deploys a month apart
# different apps. v1.15.3 includes the v1.15.2 php2shell fixes.
FROM ghcr.io/pterodactyl/panel:v1.15.3@sha256:c097d0989a21a1b453950b1544c670405976069fb6ecdbd45fddf8a2af4aaa9e

# Constants belong in the image. Railway templateGenerate drops literal
# service variables, which is why the marketplace copy had a 0% health score.
ENV APP_ENV=production \
    APP_DEBUG=false \
    APP_ENVIRONMENT_ONLY=false \
    APP_TIMEZONE=UTC \
    APP_LOCALE=en \
    DB_CONNECTION=mysql \
    DB_PORT=3306 \
    DB_DATABASE=panel \
    DB_USERNAME=pterodactyl \
    REDIS_PORT=6379 \
    CACHE_DRIVER=redis \
    CACHE_STORE=redis \
    SESSION_DRIVER=redis \
    QUEUE_CONNECTION=redis \
    QUEUE_DRIVER=redis \
    MAIL_MAILER=log \
    MAIL_DRIVER=log \
    MAIL_FROM_ADDRESS=no-reply@localhost \
    MAIL_FROM_NAME="Pterodactyl Panel" \
    HASHIDS_LENGTH=8 \
    LOG_CHANNEL=stderr \
    TRUSTED_PROXIES="*" \
    RECAPTCHA_ENABLED=false \
    APP_SERVICE_AUTHOR=noreply@localhost \
    ADMIN_USERNAME=admin \
    ADMIN_EMAIL=admin@example.com \
    ADMIN_FIRST_NAME=Panel \
    ADMIN_LAST_NAME=Administrator

COPY start-panel.sh /usr/local/bin/start-panel.sh
RUN chmod +x /usr/local/bin/start-panel.sh

# The image entrypoint ends with `exec "$@"`. This command runs after
# migrations, which is when the first admin can be created.
CMD ["/usr/local/bin/start-panel.sh"]
