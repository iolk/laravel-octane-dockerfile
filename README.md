Laravel Octane Dockerfile
===

Multi-Arch Docker Images (amd64/arm64) based on `php:8.5-cli-alpine`, ready for Laravel served by Octane and RoadRunner 3.0.1.

## Extensions & Packages

The image includes Composer 2.10.3, Supervisor, Supercronic, the PostgreSQL client, and musl locales.

Additional PHP extensions: `bcmath`, `bz2`, `gd` (FreeType, JPEG, WebP), `imap` (PECL, SSL and Kerberos), `pcntl`, `pdo_pgsql`, `pgsql`, `redis` 6.3.0, `soap`, `sockets`, and `zip`.

Development builds also include Bash, Node.js, pnpm, and the `sail` user (UID 1337).

`iolk/laravel-cad:8.5` adds FreeCAD, `py3-scipy`, `mysqli`, and `pdo_mysql` on top of `iolk/laravel-octane:8.5`.

## Building

```bash
# PHP 8.5 tagged images
docker buildx build --pull --platform linux/amd64 --build-arg APP_ENV=production -t iolk/laravel-octane:8.5 --push .
docker buildx build --pull --platform linux/amd64 --build-arg APP_ENV=development -t iolk/laravel-octane:8.5-dev --push .
docker buildx build --pull --platform linux/amd64 -f laravel-cad-dockerfile/Dockerfile -t iolk/laravel-cad:8.5 --push .

# Optional: also move :latest
docker buildx build --pull --platform linux/amd64 --build-arg APP_ENV=production -t iolk/laravel-octane:latest -t iolk/laravel-octane:8.5 --push .
docker buildx build --pull --platform linux/amd64 --build-arg APP_ENV=development -t iolk/laravel-octane:dev -t iolk/laravel-octane:8.5-dev --push .
docker buildx build --pull --platform linux/amd64 -f laravel-cad-dockerfile/Dockerfile -t iolk/laravel-cad:latest -t iolk/laravel-cad:8.5 --push .
```

Use `--pull` to receive updates to the `php:8.5-cli-alpine` tag when rebuilding. Build and push `laravel-octane:8.5` before `laravel-cad:8.5`.

The included RoadRunner configurations preserve the previous middleware execution order. When supplying a custom configuration, follow the [RoadRunner 3 migration guide](https://github.com/roadrunner-server/docs/blob/release/v3/intro/v3-migration.md), including reversing the middleware list used with earlier versions.

## Replacing sail image in dev

First install [sail](https://laravel.com/docs/master/sail).

Then install [octane](https://laravel.com/docs/master/octane) with-out roadrunner binary (already included within the container)

```bash
composer require laravel/octane
php artisan octane:install

# Required to run --watch
pnpm add --save-dev chokidar
```

Finally in `docker-compose.yml` change `laravel.test` with:

```yaml
laravel.test:
    image: 'iolk/laravel-octane:dev'
    ports:
        - '${APP_PORT:-80}:80'
    env_file:
        - .env
    volumes:
        - '.:/var/www/html'
    networks:
        - sail
```
