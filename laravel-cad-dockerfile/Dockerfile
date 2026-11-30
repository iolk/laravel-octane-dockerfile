FROM iolk/laravel-octane

RUN set -eux \
    && echo "@edge http://dl-cdn.alpinelinux.org/alpine/edge/main" >> /etc/apk/repositories \
    && echo "@testing https://dl-cdn.alpinelinux.org/alpine/edge/testing" >> /etc/apk/repositories  \
    && cat /etc/apk/repositories \
    && apk update \
    # Dependencies
    && apk add --no-cache \
    py3-scipy \
    fmt@edge \
    freecad@testing \
    mysql \
    && true \
    \
    # Install MySQL
    && docker-php-ext-configure mysqli --with-mysqli=mysqlnd \
    && docker-php-ext-install -j$(nproc) mysqli \
    && docker-php-ext-configure pdo_mysql --with-pdo-mysql=mysqlnd \
    && docker-php-ext-install -j$(nproc) pdo_mysql \
    && true \
    \
    # Clean up build packages
    && docker-php-source delete \
    && rm -rf /tmp/pear \
    && true \
    \
    # Shrink binaries
    && (find /usr/local/bin -type f -print0 | xargs -n1 -0 strip --strip-all -p 2>/dev/null || true) \
    && (find /usr/local/lib -type f -print0 | xargs -n1 -0 strip --strip-all -p 2>/dev/null || true) \
    && (find /usr/local/sbin -type f -print0 | xargs -n1 -0 strip --strip-all -p 2>/dev/null || true) \
    && true

EXPOSE 80 6001

ENTRYPOINT ["docker-php-entrypoint"]

STOPSIGNAL SIGQUIT