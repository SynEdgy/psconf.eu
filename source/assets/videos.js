document.querySelectorAll( '[data-psconf-video]' ).forEach( ( card ) => {
	const player = card.querySelector( '.psconf-video-player' );
	const trigger = card.querySelector( '.psconf-video-trigger' );
	const videoId = card.dataset.psconfVideo;

	if ( ! player || ! trigger || ! videoId ) {
		return;
	}

	const thumbnail = player.innerHTML;

	const restoreThumbnail = () => {
		player.innerHTML = thumbnail;
		const restoredTrigger = player.querySelector( '.psconf-video-trigger' );

		if ( restoredTrigger ) {
			restoredTrigger.addEventListener( 'click', playVideo );
			restoredTrigger.focus();
		}
	};

	const handleKeydown = ( event ) => {
		if ( event.key === 'Escape' && player.querySelector( 'iframe' ) ) {
			restoreThumbnail();
			document.removeEventListener( 'keydown', handleKeydown );
		}
	};

	function playVideo() {
		const iframe = document.createElement( 'iframe' );
		const closeButton = document.createElement( 'button' );

		iframe.src = `https://www.youtube-nocookie.com/embed/${ encodeURIComponent( videoId ) }?autoplay=1&rel=0`;
		iframe.title = trigger.getAttribute( 'aria-label' ).replace( /^Play /, '' );
		iframe.allow = 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share';
		iframe.allowFullscreen = true;

		closeButton.className = 'psconf-video-close';
		closeButton.type = 'button';
		closeButton.setAttribute( 'aria-label', 'Close video' );
		closeButton.textContent = '×';
		closeButton.addEventListener( 'click', () => {
			restoreThumbnail();
			document.removeEventListener( 'keydown', handleKeydown );
		} );

		player.replaceChildren( iframe, closeButton );
		closeButton.focus();
		document.addEventListener( 'keydown', handleKeydown );
	}

	trigger.addEventListener( 'click', playVideo );
} );
