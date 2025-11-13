#!/bin/bash

echo "🎯 Setting up complete e-commerce project..."

# Run WordPress setup
bash .devcontainer/setup.sh

# Install WooCommerce and plugins
bash scripts/install-woocommerce.sh

# Create demo data
bash scripts/setup-demo-data.sh

echo "🎉 Project setup complete!"
echo ""
echo "🌐 Your development site: https://${CODESPACE_NAME}-8080.app.github.dev"
echo "🔧 Admin dashboard: https://${CODESPACE_NAME}-8080.app.github.dev/wp-admin"
echo "👤 Admin username: admin"
echo "🔐 Admin password: admin"
echo ""
echo "Next steps:"
echo "1. Configure the M-Pesa gateway in WooCommerce settings"
echo "2. Customize the theme in Appearance > Customize"
echo "3. Add your real products"