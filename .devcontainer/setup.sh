#!/bin/bash

echo "🚀 Setting up WordPress E-Commerce Development Environment..."

# Update and install packages
sudo apt-get update
sudo apt-get install -y \
    software-properties-common \
    curl \
    wget \
    git \
    unzip

# Add PHP repository and install PHP
sudo add-apt-repository -y ppa:ondrej/php
sudo apt-get update
sudo apt-get install -y \
    php8.2 \
    php8.2-cli \
    php8.2-mysql \
    php8.2-curl \
    php8.2-gd \
    php8.2-mbstring \
    php8.2-xml \
    php8.2-zip \
    php8.2-json

# Install Apache and MySQL
sudo apt-get install -y \
    apache2 \
    mysql-server

# Start services
sudo service mysql start
sudo service apache2 start

# Install WP-CLI
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
sudo chmod +x wp-cli.phar
sudo mv wp-cli.phar /usr/local/bin/wp

# Setup MySQL database
sudo mysql -e "CREATE DATABASE IF NOT EXISTS wordpress;" || true
sudo mysql -e "CREATE USER IF NOT EXISTS 'wpuser'@'localhost' IDENTIFIED BY 'wppass';" || true
sudo mysql -e "GRANT ALL PRIVILEGES ON wordpress.* TO 'wpuser'@'localhost';" || true
sudo mysql -e "FLUSH PRIVILEGES;" || true

# Configure Apache
sudo cat > /etc/apache2/sites-available/000-default.conf << 'EOF'
<VirtualHost *:80>
    DocumentRoot /workspaces/Brian-s-E-commerce
    <Directory /workspaces/Brian-s-E-commerce>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
EOF

sudo a2enmod rewrite
sudo service apache2 restart

echo "✅ Environment setup complete!"
echo "PHP version: $(php --version | head -1)"