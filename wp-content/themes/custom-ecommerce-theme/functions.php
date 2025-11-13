<?php
/**
 * Custom E-Commerce Theme Functions
 */

function custom_ecommerce_setup() {
    add_theme_support('title-tag');
    add_theme_support('post-thumbnails');
    add_theme_support('woocommerce');
    add_theme_support('wc-product-gallery-zoom');
    add_theme_support('wc-product-gallery-lightbox');
    add_theme_support('wc-product-gallery-slider');
    
    // Register menus
    register_nav_menus(array(
        'primary' => 'Primary Menu',
        'footer' => 'Footer Menu'
    ));
}
add_action('after_setup_theme', 'custom_ecommerce_setup');

function custom_ecommerce_scripts() {
    // Enqueue styles
    wp_enqueue_style('custom-style', get_stylesheet_uri());
    
    // Enqueue scripts
    wp_enqueue_script('custom-main', get_template_directory_uri() . '/assets/js/main.js', array('jquery'), '1.0', true);
}
add_action('wp_enqueue_scripts', 'custom_ecommerce_scripts');

// Add custom WooCommerce functions
function custom_woocommerce_modifications() {
    // Remove WooCommerce sidebar from shop page
    remove_action('woocommerce_sidebar', 'woocommerce_get_sidebar');
}
add_action('wp', 'custom_woocommerce_modifications');

// Add WhatsApp chat button
function add_whatsapp_chat_button() {
    echo '<div class="whatsapp-chat">
        <a href="https://wa.me/254712345678" target="_blank" class="whatsapp-btn">
            <span>💬 Chat on WhatsApp</span>
        </a>
    </div>';
}
add_action('wp_footer', 'add_whatsapp_chat_button');

// Custom excerpt length
function custom_excerpt_length($length) {
    return 20;
}
add_filter('excerpt_length', 'custom_excerpt_length');

// Add custom body class
function add_custom_body_class($classes) {
    $classes[] = 'custom-ecommerce-theme';
    return $classes;
}
add_filter('body_class', 'add_custom_body_class');
?>