document.querySelectorAll( '[data-psconf-organisers]' ).forEach( ( carousel ) => {
	const slides = [ ...carousel.querySelectorAll( '[data-organiser-slide]' ) ];
	const dots = [ ...carousel.querySelectorAll( '[data-organiser-dot]' ) ];
	const previous = carousel.querySelector( '[data-organiser-previous]' );
	const next = carousel.querySelector( '[data-organiser-next]' );
	const reduceMotion = window.matchMedia( '(prefers-reduced-motion: reduce)' ).matches;
	let current = 0;
	let timer;

	if ( slides.length < 2 || ! previous || ! next ) {
		return;
	}

	const show = ( index ) => {
		current = ( index + slides.length ) % slides.length;

		slides.forEach( ( slide, slideIndex ) => {
			slide.hidden = slideIndex !== current;
		} );

		dots.forEach( ( dot, dotIndex ) => {
			if ( dotIndex === current ) {
				dot.setAttribute( 'aria-current', 'true' );
			} else {
				dot.removeAttribute( 'aria-current' );
			}
		} );
	};

	const stop = () => {
		window.clearInterval( timer );
	};

	const start = () => {
		if ( reduceMotion ) {
			return;
		}

		stop();
		timer = window.setInterval( () => show( current + 1 ), 6500 );
	};

	previous.addEventListener( 'click', () => {
		show( current - 1 );
		start();
	} );

	next.addEventListener( 'click', () => {
		show( current + 1 );
		start();
	} );

	dots.forEach( ( dot ) => {
		dot.addEventListener( 'click', () => {
			show( Number( dot.dataset.organiserDot ) );
			start();
		} );
	} );

	carousel.addEventListener( 'pointerenter', stop );
	carousel.addEventListener( 'pointerleave', start );
	carousel.addEventListener( 'focusin', stop );
	carousel.addEventListener( 'focusout', ( event ) => {
		if ( ! carousel.contains( event.relatedTarget ) ) {
			start();
		}
	} );

	show( 0 );
	start();
} );

document.querySelectorAll( '[data-psconf-speakers]' ).forEach( ( carousel ) => {
	const slides = [ ...carousel.querySelectorAll( '[data-speaker-slide]' ) ];
	const dots = [ ...carousel.querySelectorAll( '[data-speaker-dot]' ) ];
	const previous = carousel.querySelector( '[data-speaker-previous]' );
	const next = carousel.querySelector( '[data-speaker-next]' );
	const reduceMotion = window.matchMedia( '(prefers-reduced-motion: reduce)' ).matches;
	let current = 0;
	let timer;

	if ( slides.length < 2 || ! previous || ! next ) {
		return;
	}

	const show = ( index ) => {
		current = ( index + slides.length ) % slides.length;

		slides.forEach( ( slide, slideIndex ) => {
			slide.hidden = slideIndex !== current;
		} );

		dots.forEach( ( dot, dotIndex ) => {
			if ( dotIndex === current ) {
				dot.setAttribute( 'aria-current', 'true' );
			} else {
				dot.removeAttribute( 'aria-current' );
			}
		} );
	};

	const stop = () => {
		window.clearInterval( timer );
	};

	const start = () => {
		if ( reduceMotion ) {
			return;
		}

		stop();
		timer = window.setInterval( () => show( current + 1 ), 6500 );
	};

	previous.addEventListener( 'click', () => {
		show( current - 1 );
		start();
	} );

	next.addEventListener( 'click', () => {
		show( current + 1 );
		start();
	} );

	dots.forEach( ( dot ) => {
		dot.addEventListener( 'click', () => {
			show( Number( dot.dataset.speakerDot ) );
			start();
		} );
	} );

	carousel.addEventListener( 'pointerenter', stop );
	carousel.addEventListener( 'pointerleave', start );
	carousel.addEventListener( 'focusin', stop );
	carousel.addEventListener( 'focusout', ( event ) => {
		if ( ! carousel.contains( event.relatedTarget ) ) {
			start();
		}
	} );

	show( 0 );
	start();
} );
