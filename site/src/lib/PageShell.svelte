<script lang="ts">
	import type { Snippet } from 'svelte';
	import Card from '#lib/Card.svelte';

	let {
		eyebrow,
		title,
		lead,
		contactTitle,
		contactLine,
		lastUpdated,
		children
	}: {
		eyebrow: string;
		title: string;
		lead: string;
		contactTitle: string;
		contactLine: string;
		lastUpdated: string;
		children: Snippet;
	} = $props();
</script>

<!-- Support and Privacy differ only in their middle: the hero, the contact card and the date are
     the same on both, so they live here once. -->
<main>
	<section class="hero">
		<p class="eyebrow">{eyebrow}</p>
		<h1>{title}</h1>
		<p class="lead">{lead}</p>
	</section>

	<div class="blocks">
		{@render children()}
	</div>

	<section class="contact">
		<Card>
			<div class="ask">
				<div class="ask-copy">
					<h2>{contactTitle}</h2>
					<p>{contactLine}</p>
				</div>
				<a class="pill" href="mailto:support@lamplens.app">Email support@lamplens.app</a>
			</div>
		</Card>
		<p class="updated">{lastUpdated}</p>
	</section>
</main>

<style>
	/* The hero's own rhythm: 56 px above on a desktop, 40 px below. No flex gap: the eyebrow's 12 px
	   and the lead's 18 px are the whole of the spacing between them (a gap would stack on top and
	   turn "18 px" into 30). */
	.hero {
		max-width: var(--container);
		margin: 0 auto;
		padding: var(--section) var(--gutter) 40px;
	}

	.lead {
		font-size: var(--lead);
		line-height: 1.55;
		color: var(--ink-soft);
		max-width: 30em;
		margin-top: var(--below-heading);
	}

	.blocks {
		max-width: var(--container);
		margin: 0 auto;
		padding: 0 var(--gutter);
		display: flex;
		flex-direction: column;
		gap: var(--section);
	}

	/* 56 px between a page's last block and the contact card. */
	.contact {
		max-width: var(--container);
		margin: var(--section) auto 0;
		padding: 0 var(--gutter) clamp(56px, 8vw, 96px);
	}

	.ask {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: 20px;
	}

	.ask-copy {
		flex: 1 1 340px;
		min-width: 0;
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	/* The in-page heading scale, not the full section 44 px: this is a card heading. */
	h2 {
		font-size: var(--h2-text);
		margin-bottom: 0;
	}

	/* The header's "Get the app", so the two calls to action read as one family. */
	.pill {
		flex: none;
		border-radius: 999px;
		background: var(--ink);
		color: #ffffff;
		text-decoration: none;
		font-size: 16px;
		font-weight: 500;
		padding: 14px 24px;
	}

	.pill:hover {
		color: #ffffff;
		background: var(--button);
	}

	.updated {
		margin-top: 12px;
		font-size: 15px;
		color: var(--ink-faint);
	}
</style>
