FROM php:8.3-apache
# pdo_mysql para hablar con MySQL; AllowOverride para que .htaccess proteja tareas.php y config.php
RUN docker-php-ext-install pdo_mysql \
 && sed -rzi 's#(<Directory /var/www/>[^<]*AllowOverride) None#\1 All#' /etc/apache2/apache2.conf
