# Dockerfile for AppGini Online Training Center (OTCM)
# Builds a PHP/Apache image with the app files from education_center/

FROM php:7.4-apache

# Install mysqli extension and other useful extensions
RUN docker-php-ext-install mysqli pdo pdo_mysql && \
    a2enmod rewrite headers

# Copy application files
# NOTE: the app is stored under raw_app/education_center after reorganizing the repo.
COPY raw_app/education_center/ /var/www/html/

# Ensure proper ownership
RUN chown -R www-data:www-data /var/www/html

# Add entrypoint script to generate config.php from environment variables
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["apache2-foreground"]
