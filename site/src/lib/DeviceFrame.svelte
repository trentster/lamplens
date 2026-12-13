<script lang="ts">
	let {
		src,
		alt,
		width,
		bezel = 4,
		screenRadius = 30,
		radius = screenRadius + bezel,
		shadow = 'var(--shadow-phone)',
		intrinsicWidth,
		intrinsicHeight,
		loading = 'lazy',
		decoding = 'async'
	}: {
		src: string;
		alt: string;
		width: string;
		radius?: number;
		bezel?: number;
		screenRadius?: number;
		shadow?: string;
		/** The file's own pixel size, so the browser reserves the space before it arrives. */
		intrinsicWidth?: number;
		intrinsicHeight?: number;
		/** "eager" for anything in the first screen; everything below stays lazy. */
		loading?: 'eager' | 'lazy';
		decoding?: 'async' | 'sync' | 'auto';
	} = $props();
</script>

<div class="frame" style:width style:border-radius="{radius}px" style:padding="{bezel}px" style:box-shadow={shadow}>
	<img
		{src}
		{alt}
		width={intrinsicWidth}
		height={intrinsicHeight}
		{loading}
		{decoding}
		style:border-radius="{screenRadius}px"
	/>
</div>

<style>
	.frame {
		max-width: 100%;
		/* Graphite rather than the text near-black: a slimmer bezel needs less weight behind it. */
		background: var(--frame);
		box-sizing: border-box;
	}

	img {
		display: block;
		width: 100%;
		height: auto;
		aspect-ratio: 9 / 19.5;
		background: var(--paper);
	}
</style>
