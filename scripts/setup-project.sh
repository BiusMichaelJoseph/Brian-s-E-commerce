#!/bin/bash

echo "🎯 Setting up complete e-commerce project..."

# Run WooCommerce setup
bash scripts/install-woocommerce.sh

# Create demo data
bash scripts/setup-demo-data.sh

echo "🎉 Project setup complete!"
echo ""
echo "Next steps:"
echo "1. Visit your site: https://${CODESPACE_NAME}-8080.preview.app.github.dev"
echo "2. Login to admin: https://${CODESPACE_NAME}-8080.preview.app.github.dev/wp-admin"
echo "3. Configure your theme and plugins"
echo "4. Add your custom M-Pesa gateway"