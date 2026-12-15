<?php
/**
 * PSConfEU Block theme functions.
 *
 * @package PSConfEU_Block
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

/**
 * Register the theme stylesheet.
 *
 * @return void
 */
function psconfeu_block_enqueue_styles() {
	wp_enqueue_style(
		'psconfeu-block',
		get_stylesheet_uri(),
		array(),
		wp_get_theme()->get( 'Version' )
	);

	wp_enqueue_script(
		'psconfeu-back-to-top',
		get_theme_file_uri( 'assets/back-to-top.js' ),
		array(),
		wp_get_theme()->get( 'Version' ),
		true
	);

	if ( is_front_page() ) {
		wp_enqueue_script(
			'psconfeu-countdown',
			get_theme_file_uri( 'assets/countdown.js' ),
			array(),
			wp_get_theme()->get( 'Version' ),
			true
		);

		wp_enqueue_script(
			'psconfeu-videos',
			get_theme_file_uri( 'assets/videos.js' ),
			array(),
			wp_get_theme()->get( 'Version' ),
			true
		);

		wp_enqueue_script(
			'psconfeu-organisers',
			get_theme_file_uri( 'assets/organisers.js' ),
			array(),
			wp_get_theme()->get( 'Version' ),
			true
		);
	}

	if ( is_page( 'our-venue' ) ) {
		wp_enqueue_script(
			'psconfeu-krakow-carousel',
			get_theme_file_uri( 'assets/krakow-carousel.js' ),
			array(),
			wp_get_theme()->get( 'Version' ),
			true
		);
	}

	if ( is_page() ) {
		$page = get_queried_object();

		if (
			$page instanceof WP_Post
			&& str_starts_with( get_page_uri( $page ), 'recordings' )
		) {
			wp_enqueue_script(
				'psconfeu-recordings',
				get_theme_file_uri( 'assets/recordings.js' ),
				array(),
				wp_get_theme()->get( 'Version' ),
				true
			);
		}
	}
}
add_action( 'wp_enqueue_scripts', 'psconfeu_block_enqueue_styles' );

/**
 * Remove plugin assets that the modern homepage does not use.
 *
 * @return void
 */
function psconfeu_block_remove_unused_homepage_assets() {
	if ( ! is_front_page() ) {
		return;
	}

	$scripts = wp_scripts();
	$styles  = wp_styles();
	$is_woocommerce_page = function_exists( 'is_woocommerce' )
		&& (
			is_woocommerce()
			|| is_cart()
			|| is_checkout()
			|| is_account_page()
		);

	foreach ( $scripts->registered as $handle => $asset ) {
		$source = isset( $asset->src ) ? (string) $asset->src : '';

		if (
			str_contains( $source, '/plugins/sessionize/assets/scripts/block.js' )
			|| str_contains( $source, '/plugins/revslider/' )
			|| str_contains( $source, '/plugins/coblocks/dist/js/coblocks-animation.js' )
		) {
			wp_dequeue_script( $handle );
		}
	}

	foreach ( $styles->registered as $handle => $asset ) {
		$source = isset( $asset->src ) ? (string) $asset->src : '';

		if ( str_contains( $source, '/plugins/revslider/' ) ) {
			wp_dequeue_style( $handle );
		}

		if (
			str_contains( $source, '/plugins/woocommerce/' )
			&& ! $is_woocommerce_page
		) {
			wp_dequeue_style( $handle );
		}
	}

	if ( ! $is_woocommerce_page ) {
		foreach (
			array(
				'wc-add-to-cart',
				'wc-cart-fragments',
				'wc-jquery-blockui',
				'wc-js-cookie',
				'woocommerce',
			) as $handle
		) {
			wp_dequeue_script( $handle );
		}

		if ( function_exists( 'wp_dequeue_script_module' ) ) {
			wp_dequeue_script_module( 'woocommerce/customer-account' );
			wp_dequeue_script_module( 'woocommerce/mini-cart' );
		}
	}
}
add_action(
	'wp_enqueue_scripts',
	'psconfeu_block_remove_unused_homepage_assets',
	1000
);
add_action(
	'wp_footer',
	'psconfeu_block_remove_unused_homepage_assets',
	1
);
add_action(
	'wp_print_scripts',
	'psconfeu_block_remove_unused_homepage_assets',
	1000
);
add_action(
	'wp_print_styles',
	'psconfeu_block_remove_unused_homepage_assets',
	1000
);

/**
 * Prevent late WooCommerce script output on the modern homepage.
 *
 * @param string $tag Script element.
 * @param string $handle Script handle.
 * @return string
 */
function psconfeu_block_filter_homepage_script_tag( $tag, $handle ) {
	if (
		is_front_page()
		&& in_array(
			$handle,
			array(
				'wc-add-to-cart',
				'wc-jquery-blockui',
			),
			true
		)
	) {
		return '';
	}

	return $tag;
}
add_filter(
	'script_loader_tag',
	'psconfeu_block_filter_homepage_script_tag',
	10,
	2
);

/**
 * Remove unsuitable Jetpack sharing services from news articles.
 *
 * @param array $services Enabled sharing services grouped by visibility.
 * @return array
 */
function psconfeu_block_filter_article_sharing_services( $services ) {
	if ( ! is_singular( 'post' ) ) {
		return $services;
	}

	foreach ( array( 'facebook', 'telegram', 'email', 'print' ) as $service ) {
		unset( $services['visible'][ $service ] );
		unset( $services['hidden'][ $service ] );
	}

	return $services;
}
add_filter(
	'sharing_services_enabled',
	'psconfeu_block_filter_article_sharing_services'
);

/**
 * Suppress obsolete commerce controls retained in a saved header revision.
 *
 * @param string $block_content Rendered block content.
 * @param array  $block Parsed block.
 * @return string
 */
function psconfeu_block_remove_obsolete_header_blocks( $block_content, $block ) {
	if (
		is_front_page()
		&& isset( $block['blockName'] )
		&& in_array(
			$block['blockName'],
			array(
				'woocommerce/customer-account',
				'woocommerce/mini-cart',
			),
			true
		)
	) {
		return '';
	}

	return $block_content;
}
add_filter(
	'render_block',
	'psconfeu_block_remove_obsolete_header_blocks',
	10,
	2
);

/**
 * Redirect legacy standalone pages to their current homepage sections.
 *
 * @return void
 */
function psconfeu_block_redirect_legacy_sections() {
	$request_uri = isset( $_SERVER['REQUEST_URI'] )
		? wp_unslash( $_SERVER['REQUEST_URI'] )
		: '';
	$path        = trim(
		(string) wp_parse_url( $request_uri, PHP_URL_PATH ),
		'/'
	);
	$redirects = array(
		'cart'                              => '/#tickets',
		'checkout'                          => '/#tickets',
		'get-in-touch'                      => '/#contact',
		'home-2'                            => '/',
		'home-2/call-for-speakers'          => '/aspiring-speakers/',
		'home-2/countdown-2'                => '/',
		'home-2/get-in-touch'               => '/#contact',
		'home-2/latest-news'                => '/news/',
		'home-2/organisers'                 => '/#organisers',
		'home-2/our-venue'                  => '/our-venue/',
		'home-2/participants-worldwide'     => '/what-to-expect/',
		'home-2/psconfeu-2024-was-a-blast'  => '/recordings/videos-2024/',
		'home-2/psconfeu-speakers'          => '/aspiring-speakers/',
		'home-2/sessions-schedule'          => '/recordings/videos-2026/',
		'home-2/sponsors'                   => '/sponsors/',
		'home-2/tickets'                    => '/#tickets',
		'my-account'                        => '/#tickets',
		'organisers'                        => '/#organisers',
		'refund_returns'                    => '/terms-and-conditions/',
		'session-formats-for-psconfeu-2024' => '/session-formats/',
		'shop'                              => '/#tickets',
		'tickets'                           => '/#tickets',
	);

	if ( isset( $redirects[ $path ] ) ) {
		wp_safe_redirect( home_url( $redirects[ $path ] ), 301 );
		exit;
	}
}
add_action(
	'template_redirect',
	'psconfeu_block_redirect_legacy_sections',
	0
);

/**
 * Register the theme's pattern category.
 *
 * @return void
 */
function psconfeu_block_register_pattern_categories() {
	register_block_pattern_category(
		'psconfeu',
		array(
			'label' => __( 'PSConfEU', 'psconfeu-block' ),
		)
	);
}
add_action( 'init', 'psconfeu_block_register_pattern_categories' );

/**
 * Use saved Yoast fields directly when its non-production indexable cache is stale.
 *
 * @param string $value Existing generated value.
 * @param string $meta_key Yoast post meta key.
 * @return string
 */
function psconfeu_block_get_yoast_post_meta( $value, $meta_key ) {
	if ( ! is_singular() ) {
		return $value;
	}

	$saved_value = get_post_meta( get_queried_object_id(), $meta_key, true );

	return '' !== $saved_value ? $saved_value : $value;
}

/**
 * Return the saved Yoast SEO title.
 *
 * @param string $title Generated title.
 * @return string
 */
function psconfeu_block_yoast_title( $title ) {
	return psconfeu_block_get_yoast_post_meta( $title, '_yoast_wpseo_title' );
}
add_filter( 'wpseo_title', 'psconfeu_block_yoast_title', 99 );

/**
 * Return the saved Yoast meta description.
 *
 * @param string $description Generated description.
 * @return string
 */
function psconfeu_block_yoast_description( $description ) {
	$description = psconfeu_block_get_yoast_post_meta(
		$description,
		'_yoast_wpseo_metadesc'
	);

	if (
		is_singular( 'post' )
		&& '' === get_post_meta(
			get_queried_object_id(),
			'_yoast_wpseo_metadesc',
			true
		)
	) {
		$excerpt = get_the_excerpt( get_queried_object_id() );

		if ( '' !== $excerpt ) {
			return wp_trim_words( wp_strip_all_tags( $excerpt ), 28, '' );
		}
	}

	return $description;
}
add_filter( 'wpseo_metadesc', 'psconfeu_block_yoast_description', 99 );

/**
 * Return the saved social title.
 *
 * @param string $title Generated social title.
 * @return string
 */
function psconfeu_block_yoast_social_title( $title ) {
	$meta_key = 'wpseo_opengraph_title' === current_filter()
		? '_yoast_wpseo_opengraph-title'
		: '_yoast_wpseo_twitter-title';

	return psconfeu_block_get_yoast_post_meta( $title, $meta_key );
}
add_filter( 'wpseo_opengraph_title', 'psconfeu_block_yoast_social_title', 99 );
add_filter( 'wpseo_twitter_title', 'psconfeu_block_yoast_social_title', 99 );

/**
 * Return the saved social description.
 *
 * @param string $description Generated social description.
 * @return string
 */
function psconfeu_block_yoast_social_description( $description ) {
	$meta_key = 'wpseo_opengraph_desc' === current_filter()
		? '_yoast_wpseo_opengraph-description'
		: '_yoast_wpseo_twitter-description';

	$description = psconfeu_block_get_yoast_post_meta( $description, $meta_key );

	if (
		is_singular( 'post' )
		&& '' === get_post_meta( get_queried_object_id(), $meta_key, true )
	) {
		return psconfeu_block_yoast_description( $description );
	}

	return $description;
}
add_filter( 'wpseo_opengraph_desc', 'psconfeu_block_yoast_social_description', 99 );
add_filter( 'wpseo_twitter_description', 'psconfeu_block_yoast_social_description', 99 );

/**
 * Return the saved social image.
 *
 * @param string $image Generated social image URL.
 * @return string
 */
function psconfeu_block_yoast_social_image( $image ) {
	$meta_key = 'wpseo_opengraph_image' === current_filter()
		? '_yoast_wpseo_opengraph-image'
		: '_yoast_wpseo_twitter-image';

	$image = psconfeu_block_get_yoast_post_meta( $image, $meta_key );

	if (
		'' === $image
		&& is_singular( 'post' )
		&& has_post_thumbnail( get_queried_object_id() )
	) {
		return get_the_post_thumbnail_url( get_queried_object_id(), 'full' );
	}

	return $image;
}
add_filter( 'wpseo_opengraph_image', 'psconfeu_block_yoast_social_image', 99 );
add_filter( 'wpseo_twitter_image', 'psconfeu_block_yoast_social_image', 99 );

/**
 * Register saved social images with Yoast's Open Graph image container.
 *
 * @param object $image_container Yoast Open Graph image container.
 * @return void
 */
function psconfeu_block_yoast_opengraph_images( $image_container ) {
	if ( ! is_singular() ) {
		return;
	}

	$image = get_post_meta(
		get_queried_object_id(),
		'_yoast_wpseo_opengraph-image',
		true
	);

	if ( '' !== $image && method_exists( $image_container, 'add_image_by_url' ) ) {
		$image_container->add_image_by_url( $image );
	}
}
add_action(
	'wpseo_add_opengraph_images',
	'psconfeu_block_yoast_opengraph_images'
);

/**
 * Use the current site URL for canonical and Open Graph URLs.
 *
 * @param string $url Generated URL.
 * @return string
 */
function psconfeu_block_yoast_url( $url ) {
	if ( is_front_page() ) {
		return home_url( '/' );
	}

	if ( is_singular() ) {
		return get_permalink( get_queried_object_id() );
	}

	return $url;
}
add_filter( 'wpseo_canonical', 'psconfeu_block_yoast_url', 99 );
add_filter( 'wpseo_opengraph_url', 'psconfeu_block_yoast_url', 99 );

/**
 * Honour saved noindex settings even when Yoast's staging cache is stale.
 *
 * @param string $robots Existing robots directive.
 * @return string
 */
function psconfeu_block_yoast_robots( $robots ) {
	if (
		is_singular()
		&& '1' === get_post_meta(
			get_queried_object_id(),
			'_yoast_wpseo_meta-robots-noindex',
			true
		)
	) {
		return 'noindex, follow';
	}

	return $robots;
}
add_filter( 'wpseo_robots', 'psconfeu_block_yoast_robots', 99 );

/**
 * Exclude pages explicitly marked noindex from Yoast XML sitemaps.
 *
 * @param int[] $excluded_post_ids Existing excluded post IDs.
 * @return int[]
 */
function psconfeu_block_yoast_sitemap_exclusions( $excluded_post_ids ) {
	$noindex_post_ids = get_posts(
		array(
			'fields'         => 'ids',
			'meta_key'       => '_yoast_wpseo_meta-robots-noindex',
			'meta_value'     => '1',
			'post_status'    => 'publish',
			'post_type'      => 'any',
			'posts_per_page' => -1,
		)
	);

	return array_values(
		array_unique(
			array_merge( $excluded_post_ids, $noindex_post_ids )
		)
	);
}
add_filter(
	'wpseo_exclude_from_sitemap_by_post_ids',
	'psconfeu_block_yoast_sitemap_exclusions'
);

/**
 * Keep the organisation's public social profiles complete in schema output.
 *
 * @param array[] $graph Yoast schema graph.
 * @return array[]
 */
function psconfeu_block_yoast_schema_social_profiles( $graph ) {
	$profiles = array(
		'https://www.linkedin.com/showcase/psconfeu',
		'https://www.youtube.com/@PowerShellConferenceEU',
		'https://bsky.app/profile/psconf.eu',
		'https://x.com/PSConfEU',
	);

	foreach ( $graph as &$piece ) {
		if (
			isset( $piece['@type'] )
			&& 'Organization' === $piece['@type']
		) {
			$piece['sameAs'] = $profiles;
		}
	}
	unset( $piece );

	return $graph;
}
add_filter(
	'wpseo_schema_graph',
	'psconfeu_block_yoast_schema_social_profiles',
	99
);

/**
 * Add current conference Event structured data to the homepage.
 *
 * @return void
 */
function psconfeu_block_event_schema() {
	if ( ! is_front_page() ) {
		return;
	}

	$event = array(
		'@context'            => 'https://schema.org',
		'@type'               => 'Event',
		'@id'                 => home_url( '/#psconfeu-2027' ),
		'name'                => 'PowerShell Conference Europe 2027',
		'description'         => 'Four days of expert-led PowerShell sessions, practical learning and community connection in Kraków.',
		'startDate'           => '2027-06-21T09:00:00+02:00',
		'endDate'             => '2027-06-24',
		'eventStatus'         => 'https://schema.org/EventScheduled',
		'eventAttendanceMode' => 'https://schema.org/OfflineEventAttendanceMode',
		'url'                 => home_url( '/' ),
		'image'               => array(
			get_theme_file_uri( 'assets/krakow-hero.jpg' ),
			get_theme_file_uri( 'assets/conference/expect-hero.jpg' ),
		),
		'location'            => array(
			'@type'   => 'Place',
			'name'    => 'CKF 13',
			'address' => array(
				'@type'           => 'PostalAddress',
				'streetAddress'   => 'Fabryczna 13',
				'addressLocality' => 'Kraków',
				'postalCode'      => '31-553',
				'addressCountry'  => 'PL',
			),
		),
		'organizer'           => array(
			'@type' => 'Organization',
			'name'  => 'SynEdgy SAS',
			'url'   => 'https://synedgy.com/',
		),
		'offers'              => array(
			'@type'         => 'Offer',
			'url'           => home_url( '/#tickets' ),
			'price'         => '1850',
			'priceCurrency' => 'EUR',
			'availability'  => 'https://schema.org/InStock',
		),
	);

	printf(
		'<script type="application/ld+json" id="psconfeu-event-schema">%s</script>',
		wp_json_encode( $event, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE )
	);
}
add_action( 'wp_head', 'psconfeu_block_event_schema', 20 );
