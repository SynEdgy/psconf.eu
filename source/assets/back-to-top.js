const backToTop = document.querySelector( '.psconf-back-to-top' );

if ( backToTop ) {
	const updateVisibility = () => {
		backToTop.classList.toggle( 'is-visible', window.scrollY > 500 );
	};

	updateVisibility();
	window.addEventListener( 'scroll', updateVisibility, { passive: true } );
}
