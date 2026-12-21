# Adapted from https://github.com/joseluisq/alpine-php-fpm/blob/master/8.2-fpm/Dockerfile

FROM ghcr.io/roadrunner-server/roadrunner:3.0.1 AS roadrunner
FROM composer:2.10.3 AS composer

FROM php:8.5-cli-alpine

# Install roadrunner - https://roadrunner.dev/
COPY --from=roadrunner /usr/bin/rr /usr/local/bin/rr

# Install composer
COPY --from=composer /usr/bin/composer /usr/local/bin/composer

# Accepted values: production | development
ARG APP_ENV=production

# Configure locales
ENV MUSL_LOCPATH=/usr/share/i18n/locales/musl

RUN set -eux \
    # Dependencies
    && apk add --no-cache \
    postgresql-client \
    supervisor \
    # Install supercronic
    supercronic \
    freetds \
    freetype \
    gmp \
    icu-libs \
    krb5-libs \
    libbz2 \
    libgmpxx \
    libintl \
    libjpeg-turbo \
    libpng \
    libpq \
    libgd \
    libtool \
    libwebp \
    libxpm \
    libxslt \
    libzip \
    c-client \
    ca-certificates \
    # Install locales
    musl-locales \
    musl-locales-lang \
    openssl \
    tzdata \
    \
    # Development dependencies
    && if [ "$APP_ENV" = "development" ]; then \
    apk add --no-cache \
    nodejs \
    pnpm \
    bash \
    ; fi \
    \
    # Build dependencies
    && apk add --no-cache --virtual .build-deps \
    $PHPIZE_DEPS \
    bzip2-dev \
    freetype-dev \
    imap-dev \
    krb5-dev \
    libjpeg-turbo-dev \
    libpng-dev \
    libwebp-dev \
    libxml2-dev \
    libzip-dev \
    linux-headers \
    openssl-dev \
    postgresql-dev \
    zlib-dev \
    \
    # Install gd
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" gd \
    \
    # Install bcmath
    && docker-php-ext-install -j"$(nproc)" bcmath \
    \
    # Install bz2
    && docker-php-ext-install -j"$(nproc)" bz2 \
    \
    # Install pdo_pgsql
    && docker-php-ext-install -j"$(nproc)" pdo_pgsql \
    \
    # Install pgsql
    && docker-php-ext-install -j"$(nproc)" pgsql \
    \
    # Install imap (PECL since PHP 8.4; unbundled from core)
    && printf '\n\n' | pecl install imap \
    && docker-php-ext-enable imap \
    \
    # Install ftp (PHP 8.4+: --with-ftp-ssl; docker-php-ext-install alone leaves FTPS off)
    && docker-php-ext-configure ftp --with-ftp-ssl \
    && docker-php-ext-install -j"$(nproc)" ftp \
    \
    # Install redis
    && pecl install redis-6.3.0 \
    && docker-php-ext-enable redis \
    \
    # Install soap
    && docker-php-ext-install -j"$(nproc)" soap \
    \
    # Install pcntl
    && docker-php-ext-install -j"$(nproc)" pcntl \
    \
    # Install sockets (needed by Octane)
    && CFLAGS="${CFLAGS:-$PHP_CFLAGS} -D_GNU_SOURCE" docker-php-ext-install -j"$(nproc)" sockets \
    \
    # Install zip
    && docker-php-ext-configure zip --with-zip \
    && docker-php-ext-install -j"$(nproc)" zip \
    \
    # Clean up build packages
    && docker-php-source delete \
    && apk del .build-deps \
    && rm -rf /tmp/pear

# Create rr config dir
RUN mkdir -p /etc/rr

WORKDIR /var/www/html

COPY deploy/$APP_ENV/.rr.yaml /etc/rr/.rr.yaml
COPY deploy/$APP_ENV/supervisord* /etc/supervisor/conf.d/
COPY deploy/docker-php-entrypoint /usr/local/bin/docker-php-entrypoint

RUN set -eux \
    # Set up entrypoint
    && chmod +x /usr/local/bin/docker-php-entrypoint \
    # Set up supercronic
    && mkdir -p /etc/supercronic \
    # Supervisor log fix
    && mkdir -p /var/log/supervisor

RUN set -eux \
    # Support to sail in development
    && if [ "$APP_ENV" = "development" ]; then \
    adduser -D -s /bin/bash -G www-data -u 1337 sail \
    ; fi

EXPOSE 80 6001

ENTRYPOINT ["docker-php-entrypoint"]

STOPSIGNAL SIGQUIT
