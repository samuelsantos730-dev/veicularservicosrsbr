
FROM php:8.3-apache

# Instala extensões PHP comuns
RUN docker-php-ext-install mysqli pdo pdo_mysql

# Habilita mod_rewrite do Apache
RUN a2enmod rewrite

# Define a pasta do projeto
WORKDIR /var/www/html

# Copia todos os arquivos e pastas do projeto
COPY . /var/www/html/

# Configura permissões
RUN chown -R www-data:www-data /var/www/html \
    && find /var/www/html -type d -exec chmod 755 {} \; \
    && find /var/www/html -type f -exec chmod 644 {} \;

# Configura Apache para usar index.php
RUN printf '<Directory /var/www/html>\n\
    AllowOverride All\n\
    Require all granted\n\
    DirectoryIndex index.php index.html\n\
</Directory>\n' > /etc/apache2/conf-available/site.conf \
    && a2enconf site

# Porta utilizada pela Render
EXPOSE 10000

# Configura Apache para escutar na porta 10000
RUN sed -i 's/Listen 80/Listen 10000/' /etc/apache2/ports.conf \
    && sed -i 's/:80>/:10000>/' /etc/apache2/sites-available/000-default.conf

CMD ["apache2-foreground"]
