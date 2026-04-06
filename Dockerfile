FROM php:8.2-apache

# Instalamos extensiones para conectar PHP con la Base de Datos
RUN docker-php-ext-install mysqli pdo pdo_mysql


# Activamos mod_rewrite (necesario si usas URLs amigables o .htaccess)
RUN a2enmod rewrite


