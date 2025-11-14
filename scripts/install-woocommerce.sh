#!/bin/bash

echo "🛒 Installing WooCommerce and plugins..."

# Install WooCommerce
wp plugin install woocommerce --activate --allow-root

# Install essential free plugins
wp plugin install \
    astra \
    ti-woocommerce-wishlist \
    woocommerce-pdf-invoices \
    wordfence \
    google-site-kit \
    polylang \
    contact-form-7 \
    wp-mail-smtp \
    --activate --allow-root

# Create WooCommerce pages
wp wc tool run create_pages --user=1 --allow-root

# Configure store settings
wp option update woocommerce_store_address "123 Main Street" --allow-root
wp option update woocommerce_store_city "Nairobi" --allow-root
wp option update woocommerce_default_country "KE:001" --allow-root
wp option update woocommerce_currency "KES" --allow-root
wp option update woocommerce_price_num_decimals "0" --allow-root

echo "✅ WooCommerce setup complete!"