FROM php:8.2-apache

# Habilitar mod_rewrite de Apache
RUN a2enmod rewrite

# Instalar extensiones PDO MySQL y MySQLi
RUN docker-php-ext-install pdo pdo_mysql mysqli

# Permitir que require_once 'conexion.php' funcione desde cualquier subcarpeta de Backend/
RUN echo 'include_path = ".:/var/www/html:/var/www/html/Backend"' > /usr/local/etc/php/conf.d/include-path.ini

# Copiar el codigo del proyecto al directorio publico de Apache
COPY . /var/www/html/

# Dar permisos correctos a Apache
RUN chown -R www-data:www-data /var/www/html/

EXPOSE 80
