#!/bin/bash

echo "🚀 Setting up WordPress E-Commerce Development Environment..."
echo "=============================================================="

# Update system
echo "📦 Updating system packages..."
apt-get update
apt-get upgrade -y

# Install dependencies
echo "📥 Installing dependencies..."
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
    php-intl \
    curl \
    wget \
    unzip \
    git

# Start services
echo "🔧 Starting MySQL and Apache..."
service mysql start
service apache2 start

# Install WP-CLI
echo "📥 Installing WP-CLI..."
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
chmod +x wp-cli.phar
mv wp-cli.phar /usr/local/bin/wp
echo "✅ WP-CLI installed"

# Verify WP-CLI
if ! command -v wp &> /dev/null; then
    echo "❌ WP-CLI installation failed - using PHP method"
    alias wp="php wp-cli.phar"
fi

# Setup MySQL
echo "🗄️ Setting up MySQL database..."
mysql -e "CREATE DATABASE IF NOT EXISTS wordpress;"
mysql -e "CREATE USER IF NOT EXISTS 'wpuser'@'localhost' IDENTIFIED BY 'wppass';"
mysql -e "GRANT ALL PRIVILEGES ON wordpress.* TO 'wpuser'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"
echo "✅ MySQL database configured"

# Download WordPress
echo "📥 Downloading WordPress..."
wp core download --allow-root
echo "✅ WordPress downloaded"

# Create wp-config.php
echo "⚙️ Creating WordPress configuration..."
wp config create \
    --dbname=wordpress \
    --dbuser=wpuser \
    --dbpass=wppass \
    --dbhost=127.0.0.1 \
    --allow-root \
    --extra-php <<PHP
define('WP_DEBUG', true);
define('WP_DEBUG_LOG', true);
define('WP_DEBUG_DISPLAY', false);
define('WP_ENVIRONMENT_TYPE', 'development');
define('FS_METHOD', 'direct');
PHP
echo "✅ WordPress configuration created"

# Install WordPress
echo "🔧 Installing WordPress..."
CODESPACE_URL="https://\${CODESPACE_NAME}-8080.preview.app.github.dev"
wp core install \
    --url="\$CODESPACE_URL" \
    --title="Client E-Commerce Store" \
    --admin_user="admin" \
    --admin_password="admin" \
    --admin_email="admin@example.com" \
    --skip-email \
    --allow-root
echo "✅ WordPress installed"

# Configure Apache
echo "🌐 Configuring Apache..."
cat > /etc/apache2/sites-available/000-default.conf << 'EOF'
<VirtualHost *:80>
    DocumentRoot /workspaces/client-ecommerce-website
    <Directory /workspaces/client-ecommerce-website>
        Options Indexes FollowSymLinks MultiViews
        AllowOverride All
        Require all granted
    </Directory>
    ErrorLog \${APACHE_LOG_DIR}/error.log
    CustomLog \${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
EOF

# Enable modules and restart
a2enmod rewrite
service apache2 restart

echo "=============================================================="
echo "🎉 SETUP COMPLETE!"
echo "=============================================================="
echo "🌐 Website: https://\${CODESPACE_NAME}-8080.preview.app.github.dev"
echo "🔧 Admin: https://\${CODESPACE_NAME}-8080.preview.app.github.dev/wp-admin"
echo "👤 Username: admin"
echo "🔐 Password: admin"
echo "=============================================================="