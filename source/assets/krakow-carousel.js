document.querySelectorAll( '[data-psconf-krakow-carousel]' ).forEach( ( carousel ) => {
	const track = carousel.querySelector( '.psconf-krakow-page-images' );
	const controls = carousel.querySelector( '.psconf-krakow-carousel-controls' );
	const [ previous, next ] = controls.querySelectorAll( 'button' );
	const status = controls.querySelector( '[role="status"]' );
	const last = track.children.length - 1;
	let requested;

	if ( last < 1 ) {
		return;
	}

	const current = () => Math.min( last, Math.max( 0, Math.round( track.scrollLeft / track.clientWidth ) ) );

	const update = () => {
		const index = current();
		const label = `Photo ${ index + 1 } of ${ last + 1 }`;

		if ( status.textContent !== label ) {
			status.textContent = label;
		}

		previous.setAttribute( 'aria-disabled', String( index === 0 ) );
		next.setAttribute( 'aria-disabled', String( index === last ) );

		if ( Math.abs( track.scrollLeft - requested * track.clientWidth ) < 1 ) {
			requested = undefined;
		}
	};

	const move = ( step ) => {
		const index = requested ?? current();
		const target = Math.min( last, Math.max( 0, index + step ) );

		if ( target !== index ) {
			requested = target;
			track.scrollTo( { left: target * track.clientWidth } );
		}
	};

	previous.addEventListener( 'click', () => move( -1 ) );
	next.addEventListener( 'click', () => move( 1 ) );
	track.addEventListener( 'scroll', update, { passive: true } );
	track.addEventListener( 'pointerdown', () => { requested = undefined; }, { passive: true } );
	track.addEventListener( 'wheel', () => { requested = undefined; }, { passive: true } );

	carousel.addEventListener( 'keydown', ( event ) => {
		if ( event.altKey || event.ctrlKey || event.metaKey || event.shiftKey ) {
			return;
		}

		if ( event.key === 'ArrowLeft' || event.key === 'ArrowRight' ) {
			event.preventDefault();
			move( event.key === 'ArrowLeft' ? -1 : 1 );
		}
	} );

	carousel.classList.add( 'is-ready' );
	track.tabIndex = 0;
	update();
	controls.hidden = false;
} );
