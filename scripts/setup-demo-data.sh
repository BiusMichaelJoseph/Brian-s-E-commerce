#!/bin/bash

echo "📝 Setting up demo products..."

# Create product categories
wp wc product_cat create --name="Household Items" --allow-root
wp wc product_cat create --name="Kitchenware" --allow-root
wp wc product_cat create --name="Clothes" --allow-root
wp wc product_cat create --name="Shoes" --allow-root

# Create sample products
wp wc product create \
    --name="Premium Cooking Pan" \
    --type=simple \
    --regular_price="2500" \
    --description="High-quality non-stick cooking pan" \
    --categories=2 \
    --allow-root

wp wc product create \
    --name="Men's Running Shoes" \
    --type=simple \
    --regular_price="4500" \
    --description="Comfortable running shoes for men" \
    --categories=4 \
    --allow-root

wp wc product create \
    --name="Women's Handbag" \
    --type=simple \
    --regular_price="3200" \
    --description="Elegant leather handbag" \
    --categories=3 \
    --allow-root

echo "✅ Demo data created!"