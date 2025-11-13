#!/bin/bash

echo "🛒 Installing WooCommerce and essential plugins..."

# Install and activate WooCommerce
wp plugin install woocommerce --activate --allow-root

# Install free essential plugins
wp plugin install \
    astra \
    ti-woocommerce-wishlist \
    woocommerce-pdf-invoices \
    wordfence \
    google-analytics-for-wordpress \
    polylang \
    contact-form-7 \
    wp-mail-smtp \
    --activate --allow-root

# Create WooCommerce pages
wp wc tool run create_pages --user=1 --allow-root

# Set up basic WooCommerce settings
wp option update woocommerce_store_address "123 Main Street" --allow-root
wp option update woocommerce_store_city "Nairobi" --allow-root
wp option update woocommerce_default_country "KE" --allow-root
wp option update woocommerce_currency "KES" --allow-root
wp option update woocommerce_price_num_decimals "0" --allow-root

echo "✅ WooCommerce setup complete!"
echo "📦 Plugins installed: WooCommerce, Astra, Wishlist, PDF Invoices, Security, Analytics"