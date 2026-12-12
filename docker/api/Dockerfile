FROM composer:2.11 AS composer

FROM php:8.5-fpm

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        git \
        unzip \
        libicu-dev \
        libzip-dev \
        librabbitmq-dev \
    && docker-php-ext-install pdo_mysql intl zip \
    && pecl install redis amqp xdebug \
    && docker-php-ext-enable redis amqp xdebug \
    && rm -rf /var/lib/apt/lists/* /tmp/pear

# OPcache is compiled into PHP 8.5, no extra install needed

COPY php.ini /usr/local/etc/php/conf.d/zz-minelife.ini
COPY xdebug.ini /usr/local/etc/php/conf.d/zz-xdebug.ini
COPY --from=composer /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/api
