document.querySelectorAll( '[data-psconf-countdown]' ).forEach( ( countdown ) => {
	const target = new Date( countdown.dataset.psconfCountdown ).getTime();
	const days = countdown.querySelector( '[data-countdown-days]' );
	const hours = countdown.querySelector( '[data-countdown-hours]' );
	const minutes = countdown.querySelector( '[data-countdown-minutes]' );
	const seconds = countdown.querySelector( '[data-countdown-seconds]' );

	const update = () => {
		const remaining = Math.max( 0, target - Date.now() );
		const totalSeconds = Math.floor( remaining / 1000 );

		days.textContent = Math.floor( totalSeconds / 86400 );
		hours.textContent = String( Math.floor( totalSeconds / 3600 ) % 24 ).padStart( 2, '0' );
		minutes.textContent = String( Math.floor( totalSeconds / 60 ) % 60 ).padStart( 2, '0' );
		seconds.textContent = String( totalSeconds % 60 ).padStart( 2, '0' );
	};

	update();
	window.setInterval( update, 1000 );
} );
