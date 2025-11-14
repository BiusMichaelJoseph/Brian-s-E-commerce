#!/bin/bash

echo "📝 Creating demo products..."

# Create categories
wp wc product_cat create --name="Household Items" --allow-root
wp wc product_cat create --name="Kitchenware" --allow-root
wp wc product_cat create --name="Clothes" --allow-root
wp wc product_cat create --name="Shoes" --allow-root

# Create sample products
wp wc product create \
    --name="Non-Stick Cooking Pan" \
    --type=simple \
    --regular_price="2500" \
    --description="High-quality non-stick cooking pan for modern kitchens" \
    --categories=2 \
    --allow-root

wp wc product create \
    --name="Men's Running Shoes" \
    --type=simple \
    --regular_price="4500" \
    --description="Comfortable running shoes for men, perfect for sports" \
    --categories=4 \
    --allow-root

wp wc product create \
    --name="Ceramic Dinner Set" \
    --type=simple \
    --regular_price="6800" \
    --description="Elegant 16-piece ceramic dinner set" \
    --categories=2 \
    --allow-root

echo "✅ Demo products created!"