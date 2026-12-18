FROM iolk/laravel-octane:8.5

RUN set -eux \
    && apk add --no-cache \
    py3-scipy \
    freecad \
    \
    # Build deps for mysqli / pdo_mysql
    && apk add --no-cache --virtual .build-deps \
    $PHPIZE_DEPS \
    mariadb-dev \
    \
    # Install MySQL
    && docker-php-ext-configure mysqli --with-mysqli=mysqlnd \
    && docker-php-ext-install -j$(nproc) mysqli \
    && docker-php-ext-configure pdo_mysql --with-pdo-mysql=mysqlnd \
    && docker-php-ext-install -j$(nproc) pdo_mysql \
    \
    # Clean up build packages
    && docker-php-source delete \
    && apk del .build-deps \
    && rm -rf /tmp/pear \
    \
    # Shrink binaries
    && (find /usr/local/bin -type f -print0 | xargs -n1 -0 strip --strip-all -p 2>/dev/null || true) \
    && (find /usr/local/lib -type f -print0 | xargs -n1 -0 strip --strip-all -p 2>/dev/null || true) \
    && (find /usr/local/sbin -type f -print0 | xargs -n1 -0 strip --strip-all -p 2>/dev/null || true)

EXPOSE 80 6001

ENTRYPOINT ["docker-php-entrypoint"]

STOPSIGNAL SIGQUIT
