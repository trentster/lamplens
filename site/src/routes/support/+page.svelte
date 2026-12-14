<script lang="ts">
	import PageShell from '#lib/PageShell.svelte';
	import Card from '#lib/Card.svelte';

	const cards = [
		{
			title: 'Back up or move your notes',
			body: 'In Settings, under Your notes, choose Export as text (Markdown) or Export for other apps (JSON). Your iCloud or computer backups include them too.'
		},
		{
			title: 'Make the text bigger or smaller',
			body: 'In Settings, under Reading, use Text size. Lamplens also follows your iPhone’s own text size.'
		},
		{
			title: 'Change the reading voice',
			body: 'In Settings, under Read aloud, choose from four natural voices. Tap play beside each to hear it first.'
		},
		{
			title: 'Translations',
			body: 'KJV, WEB, BSB, ASV, Young’s Literal, Darby and Webster are built in and work offline. All are in the public domain.'
		},
		{
			title: 'Find your app version',
			body: 'In Settings, choose About and licences.'
		}
	];
</script>

<svelte:head>
	<title>Support · Lamplens</title>
	<meta
		name="description"
		content="Questions or problems with Lamplens? Email us at support@lamplens.app, or use Send feedback in the app."
	/>
</svelte:head>

<PageShell
	eyebrow="Support"
	title="How can we help?"
	lead="Quick answers to common questions. If yours isn’t here, write to us and a real person will reply."
	contactTitle="Still need help?"
	contactLine="Use Send feedback in Settings: it writes the email for you, with your device and app version filled in."
	lastUpdated="Last updated 14 December 2026."
>
	<div class="grid">
		{#each cards as card (card.title)}
			<Card>
				<h3>{card.title}</h3>
				<p>{card.body}</p>
			</Card>
		{/each}
		<Card>
			<h3>Privacy</h3>
			<p>Lamplens collects no data and never goes online. Read the <a href="/privacy/">privacy policy</a>.</p>
		</Card>
	</div>
</PageShell>

<style>
	/* Three across on a desktop, one on a phone: the floor is what makes the phone stack, so no
	   media query is needed. */
	.grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(min(300px, 100%), 1fr));
		gap: 20px;
	}

	p :global(a) {
		text-underline-offset: 4px;
	}
</style>
