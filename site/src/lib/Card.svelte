<script lang="ts">
	import type { Snippet } from 'svelte';

	let { children }: { children: Snippet } = $props();
</script>

<!-- One card, everywhere: the home page's FeatureCard geometry, so a Support or Privacy card and a
     home card are the same object rather than two lookalikes. -->
<div class="card">
	{@render children()}
</div>

<style>
	.card {
		display: flex;
		flex-direction: column;
		gap: 10px;
		background: var(--card);
		border: 1px solid var(--card-border);
		border-radius: 22px;
		padding: 32px 30px 34px;
		box-shadow: var(--shadow-card);
	}

	/* Full card width: the card's own padding is the only measure these lines need. */
	.card :global(p) {
		max-width: none;
		color: var(--ink-soft);
	}
</style>
