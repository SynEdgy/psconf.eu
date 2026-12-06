(() => {
	'use strict';

	const replacements = [
		{
			pattern: /## Untouched demo video\s*<br\s*\/?>\s*<a[^>]+href=["']https:\/\/vimeo\.com\/721974571\/6ee5affca1["'][^>]*>.*?<\/a>\s*<br\s*\/?>\s*(?:<br\s*\/?>)?/gi,
			value: '',
		},
		{
			pattern: /Slides and demos for this session:\s*<br\s*\/?>\s*<a[^>]+href=["']https:\/\/github\.com\/thorstenbutz\/conferences\/tree\/master\/2022\.PSConf\.eu\/about_VideoProcessing["'][^>]*>.*?<\/a>\s*<br\s*\/?>\s*(?:<br\s*\/?>)?/gi,
			value: '',
		},
		{
			pattern: /Community:\s*<a[^>]+href=["']http:\/\/(?:www\.)?psusers\.eu\/?["'][^>]*>.*?<\/a>\s*(?:<br\s*\/?>)?/gi,
			value: '',
		},
	];

	const cleanDescriptions = (root) => {
		const descriptions = [
			...(root.matches?.('.ayg-thumbnail-description, .ayg-player-description') ? [root] : []),
			...root.querySelectorAll('.ayg-thumbnail-description, .ayg-player-description'),
		];

		descriptions.forEach((description) => {
			let content = description.innerHTML;

			replacements.forEach(({ pattern, value }) => {
				content = content.replace(pattern, value);
			});

			if (content !== description.innerHTML) {
				description.innerHTML = content;
			}
		});
	};

	const observer = new MutationObserver((mutations) => {
		mutations.forEach(({ addedNodes }) => {
			addedNodes.forEach((node) => {
				if (node instanceof Element) {
					cleanDescriptions(node);
				}
			});
		});
	});

	cleanDescriptions(document);
	observer.observe(document.body, { childList: true, subtree: true });
})();
