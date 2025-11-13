#!/bin/bash

echo "🚀 Setting up WordPress E-Commerce Development Environment..."

# Update and install dependencies
apt-get update
apt-get install -y \
    apache2 \
    mysql-server \
    php \
    libapache2-mod-php \
    php-mysql \
    php-curl \
    php-gd \
    php-mbstring \
    php-xml \
    php-xmlrpc \
    php-zip \
    php-json \
    php-intl

# Install WP-CLI
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
chmod +x wp-cli.phar
mv wp-cli.phar /usr/local/bin/wp

# Start MySQL and Apache
service mysql start
service apache2 start

# Configure MySQL
mysql -e "CREATE DATABASE IF NOT EXISTS wordpress;"
mysql -e "CREATE USER IF NOT EXISTS 'wpuser'@'localhost' IDENTIFIED BY 'wppass';"
mysql -e "GRANT ALL PRIVILEGES ON wordpress.* TO 'wpuser'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"

# Download WordPress if not exists
if [ ! -f "wp-config.php" ]; then
    echo "📦 Downloading WordPress..."
    wp core download --allow-root
    wp config create \
        --dbname=wordpress \
        --dbuser=wpuser \
        --dbpass=wppass \
        --dbhost=127.0.0.1 \
        --allow-root \
        --extra-php <<PHP
define('WP_DEBUG', true);
define('WP_DEBUG_LOG', true);
define('WP_ENVIRONMENT_TYPE', 'development');
define('FS_METHOD', 'direct');
PHP
fi

# Configure Apache
cat > /etc/apache2/sites-available/000-default.conf << 'EOF'
<VirtualHost *:80>
    DocumentRoot /workspaces/client-ecommerce
    <Directory /workspaces/client-ecommerce>
        Options Indexes FollowSymLinks MultiViews
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
EOF

# Enable mod_rewrite
a2enmod rewrite
service apache2 restart

# Install WordPress if not installed
if ! wp core is-installed --allow-root; then
    echo "🔧 Installing WordPress..."
    wp core install \
        --url="https://${CODESPACE_NAME}-8080.app.github.dev" \
        --title="Client E-Commerce Store" \
        --admin_user="admin" \
        --admin_password="admin" \
        --admin_email="admin@example.com" \
        --allow-root
fi

echo "✅ Basic WordPress setup complete!"
echo "🌐 Your development site: https://${CODESPACE_NAME}-8080.app.github.dev"
echo "🔧 Admin dashboard: https://${CODESPACE_NAME}-8080.app.github.dev/wp-admin"
echo "👤 Admin credentials: admin / admin"