# Jhang Elite Club — Docker image for Railway (temporary deployment).
# php:8.3-apache with pdo_mysql + gd. Apache serves the site root.
FROM php:8.3-apache

# GD needs libpng / libjpeg / libwebp at build time.
# mariadb-client is needed so the entrypoint can run the first-boot
# database import with the mysql CLI.
RUN apt-get update && apt-get install -y --no-install-recommends \
        libpng-dev \
        libjpeg-dev \
        libwebp-dev \
        mariadb-client \
    && docker-php-ext-configure gd --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" pdo_mysql gd \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Apache listens on $PORT (Railway) or 80 (local).
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

WORKDIR /var/www/html
COPY . /var/www/html

# Binary images are stored as base64 text in the repo (assets/img/*.b64)
# because the GitHub connector cannot push binary files. Decode them
# into real images at build time.
RUN sh scripts/decode-assets.sh

# Uploads (and the logo, which Settings can replace) must be writable.
RUN chown -R www-data:www-data /var/www/html/uploads /var/www/html/assets/img \
    && chmod -R 775 /var/www/html/uploads /var/www/html/assets/img

EXPOSE 80
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["apache2-foreground"]
