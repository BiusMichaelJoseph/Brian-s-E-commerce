<!DOCTYPE html>
<html <?php language_attributes(); ?>>
<head>
    <meta charset="<?php bloginfo('charset'); ?>">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <?php wp_head(); ?>
</head>
<body <?php body_class(); ?>>

<header class="site-header">
    <div class="container">
        <div class="header-content">
            <div class="site-logo">
                <a href="<?php echo home_url(); ?>">
                    <?php bloginfo('name'); ?>
                </a>
            </div>
            
            <nav class="main-navigation">
                <?php
                wp_nav_menu(array(
                    'theme_location' => 'primary',
                    'container' => false
                ));
                ?>
            </nav>
            
            <div class="header-actions">
                <?php if (function_exists('wc_get_cart_url')) : ?>
                    <a href="<?php echo wc_get_cart_url(); ?>" class="cart-btn">
                        🛒 Cart
                    </a>
                <?php endif; ?>
            </div>
        </div>
    </div>
</header>

<main>