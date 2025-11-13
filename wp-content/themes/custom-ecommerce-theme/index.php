<?php
/**
 * Main template file
 */
get_header(); ?>

<div class="container">
    <main id="main-content">
        <?php if (have_posts()) : ?>
            <div class="products-grid">
                <?php while (have_posts()) : the_post(); ?>
                    <article class="product-card">
                        <div class="product-image">
                            <?php if (has_post_thumbnail()) : ?>
                                <?php the_post_thumbnail('medium'); ?>
                            <?php else : ?>
                                <span>Product Image</span>
                            <?php endif; ?>
                        </div>
                        <h3><a href="<?php the_permalink(); ?>"><?php the_title(); ?></a></h3>
                        <div class="product-price">KES <?php echo get_post_meta(get_the_ID(), '_price', true) ?: '0'; ?></div>
                        <button class="add-to-cart">Add to Cart</button>
                    </article>
                <?php endwhile; ?>
            </div>
            
            <?php the_posts_navigation(); ?>
            
        <?php else : ?>
            <p>No products found.</p>
        <?php endif; ?>
    </main>
</div>

<?php get_footer(); ?>