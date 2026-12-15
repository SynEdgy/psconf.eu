document.querySelectorAll( '[data-psconf-krakow-carousel]' ).forEach( ( carousel ) => {
	const track = carousel.querySelector( '.psconf-krakow-page-images' );
	const controls = carousel.querySelector( '.psconf-krakow-carousel-controls' );
	const [ previous, next ] = controls.querySelectorAll( 'button' );
	const status = controls.querySelector( '[role="status"]' );
	const slides = [ ...track.children ];
	const count = slides.length;
	let requested;

	if ( count < 2 ) {
		return;
	}

	const duplicate = ( slide ) => {
		const copy = slide.cloneNode( true );
		copy.setAttribute( 'aria-hidden', 'true' );
		return copy;
	};

	// The duplicate slides let native scrolling cross each end before we jump to the original.
	track.prepend( duplicate( slides[count - 1] ) );
	track.append( duplicate( slides[0] ) );

	const current = () => Math.min( count + 1, Math.max( 0, Math.round( track.scrollLeft / track.clientWidth ) ) );
	const realSlide = ( index ) => index === 0 ? count : index === count + 1 ? 1 : index;
	const scrollTo = ( index, behavior = 'auto' ) => {
		track.scrollTo( { left: index * track.clientWidth, behavior } );
	};

	const update = () => {
		const index = current();
		const real = realSlide( index );
		requested = undefined;

		if ( real !== index ) {
			scrollTo( real, 'instant' );
		}

		const caption = slides[real - 1].querySelector( 'figcaption' ).textContent;
		if ( status.textContent !== caption ) {
			status.textContent = caption;
		}
	};

	const move = ( step ) => {
		const index = requested ?? current();
		const real = realSlide( index );

		if ( real !== index ) {
			scrollTo( real, 'instant' );
		}

		requested = real + step;
		scrollTo( requested );
	};

	carousel.classList.add( 'is-ready' );
	track.tabIndex = 0;
	scrollTo( 1, 'instant' );
	update();
	controls.hidden = false;

	previous.addEventListener( 'click', () => move( -1 ) );
	next.addEventListener( 'click', () => move( 1 ) );
	if ( 'onscrollend' in track ) {
		track.addEventListener( 'scrollend', update );
	} else {
		let timer;
		track.addEventListener( 'scroll', () => {
			window.clearTimeout( timer );
			timer = window.setTimeout( update, 150 );
		}, { passive: true } );
	}
	track.addEventListener( 'pointerdown', () => { requested = undefined; }, { passive: true } );
	track.addEventListener( 'wheel', ( event ) => {
		if ( event.deltaX || event.shiftKey ) {
			requested = undefined;
		}
	}, { passive: true } );

	carousel.addEventListener( 'keydown', ( event ) => {
		if ( event.altKey || event.ctrlKey || event.metaKey || event.shiftKey ) {
			return;
		}

		if ( event.key === 'ArrowLeft' || event.key === 'ArrowRight' ) {
			event.preventDefault();
			move( event.key === 'ArrowLeft' ? -1 : 1 );
		}
	} );
} );
