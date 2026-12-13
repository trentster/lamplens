<script lang="ts">
	import type { Snippet } from 'svelte';

	let { title, children, icon }: { title: string; children: Snippet; icon: Snippet } = $props();
</script>

<div class="card">
	<div class="head">
		<span class="ico">{@render icon()}</span>
		<h3>{title}</h3>
	</div>
	<p>{@render children()}</p>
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

	/* The icon sits on the heading's own line, level with the text: no tile behind it. */
	.head {
		display: flex;
		align-items: center;
		gap: 10px;
	}

	.ico {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		color: var(--accent);
		flex: none;
	}

	.ico :global(svg) {
		width: 20px;
		height: 20px;
		/* The page draws these with a fixed stroke; they take the accent from here. */
		stroke: currentColor;
	}

	h3 {
		font-size: 22px;
		color: var(--ink);
	}

	/* Full card width: the card's own padding is the only measure these lines need. */
	p {
		max-width: none;
		color: var(--ink-soft);
	}
</style>
