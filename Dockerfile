ARG PHP_VERSION=8.5.14
FROM ghcr.io/mlocati/install-php-extensions:latest AS install-php-extensions
FROM dunglas/frankenphp:php${PHP_VERSION}-alpine

# Install system dependencies
RUN apk update && apk upgrade --no-cache && \
    apk add --no-cache \
    acl \
    file \
    gettext \
    git \
    postgresql-dev \
    freetype-dev \
    libjpeg-turbo-dev \
    libpng-dev \
    && docker-php-ext-install \
    pdo \
    pdo_pgsql

# Install PHP extensions
RUN set -eux; \
    install-php-extensions \
    @composer \
    pdo_mysql \
    pdo_pgsql \
    apcu \
    exif \
    gd \
    intl \
    opcache \
    zip \
    bcmath \
    ;

# docker-php-extension-installer (shipped with the FrankenPHP image) is discontinued. It answers the
# configure prompts of PECL packages by position, which broke every build that installs redis 6.4.0
# while PECL's metadata still listed 6.3.0 as stable. Its successor passes the options by name.
# It comes after the step above, because it understands @composer only temporarily.
COPY --chmod=755 --from=install-php-extensions \
    /usr/bin/install-php-extensions /usr/local/bin/install-php-extensions

# https://getcomposer.org/doc/03-cli.md#composer-allow-superuser
ENV COMPOSER_ALLOW_SUPERUSER=1