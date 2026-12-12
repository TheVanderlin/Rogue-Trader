document.addEventListener('DOMContentLoaded', function () {
	const id = document.querySelector('meta[name="character-window"]').content;
	const header = document.querySelector('.uiTitle');
	if (!header) return;
	function setWindow(property, value) {
		window.location.href = 'byond://winset?' + encodeURIComponent(id + '.' + property) + '=' + encodeURIComponent(value);
	}
	header.classList.add('character-window-title');
	if (document.querySelector('meta[name="character-window-close"]').content === '1') {
		const close = document.createElement('button');
		close.type = 'button';
		close.className = 'character-window-close';
		close.setAttribute('aria-label', 'Close window');
		close.textContent = '×';
		close.addEventListener('click', function () { setWindow('is-visible', 'false'); });
		header.appendChild(close);
	}
	let drag = null;
	let pendingPosition = null;
	let frame = null;
	function flushPosition() {
		frame = null;
		if (pendingPosition === null) return;
		setWindow('pos', pendingPosition);
		pendingPosition = null;
	}
	header.addEventListener('pointerdown', function (event) {
		if (event.button !== 0 || event.target.closest('button')) return;
		drag = {
			x: event.screenX - window.screenLeft,
			y: event.screenY - window.screenTop
		};
		header.setPointerCapture(event.pointerId);
		event.preventDefault();
	});
	header.addEventListener('pointermove', function (event) {
		if (!drag) return;
		const ratio = window.devicePixelRatio || 1;
		pendingPosition = Math.round((event.screenX - drag.x) * ratio) + ',' + Math.round((event.screenY - drag.y) * ratio);
		if (frame === null) frame = requestAnimationFrame(flushPosition);
	});
	header.addEventListener('lostpointercapture', function () { drag = null; });
	header.addEventListener('pointerup', function () { drag = null; });
});
