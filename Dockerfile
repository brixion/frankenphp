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

# docker-php-extension-installer (shipped with the FrankenPHP image) is discontinued: it answers the
# configure prompts of PECL packages by position, so redis 6.4.0 (one prompt more) broke the build
# of every app. Its successor passes the options by name. It comes after the step above, because it
# only understands @composer temporarily.
COPY --chmod=755 --from=install-php-extensions \
    /usr/bin/install-php-extensions /usr/local/bin/install-php-extensions

# Extension shared by nearly all apps, so they don't compile it in their own builds.
# ^6 follows every 6.x release; move to a new major deliberately.
RUN install-php-extensions redis:^6

# https://getcomposer.org/doc/03-cli.md#composer-allow-superuser
ENV COMPOSER_ALLOW_SUPERUSER=1