<script lang="ts">
	import PageShell from '#lib/PageShell.svelte';
	import Card from '#lib/Card.svelte';

	const facts = [
		{ title: 'No account', body: 'Nothing to sign up for or sign in to.' },
		{ title: 'No tracking', body: 'No analytics, no ads, no data collected.' },
		{ title: 'Never online', body: 'Every translation and voice is built in.' }
	];

	// The policy itself, in its own words: one row per section.
	const sections = [
		{
			title: 'Lamplens collects no data',
			body: 'There’s no account, no analytics, no ads and no tracking. Your highlights, notes, bookmarks, searches and reading history are never sent to anyone.'
		},
		{
			title: 'What stays on your device',
			body: 'The app keeps your highlights, notes, bookmarks, reading position and settings on your device. They leave it only when you export or share them. Your iCloud or computer backups include them, as they do for any app.'
		},
		{
			title: 'The app never goes online',
			body: 'Everything is built in, including every translation and the reading voice. Lamplens works the same in flight mode as anywhere else.'
		},
		{
			title: 'Sharing and crash reports',
			body: 'When you share a verse or export your notes, it goes only where you send it. Apple passes crash reports to developers only if you’ve turned that on in your device’s settings, and they describe the crash, not your notes.'
		},
		{ title: 'Children', body: 'The app collects nothing from anyone, children included.' },
		{
			title: 'This website',
			body: 'This website sets no cookies and runs no analytics. It’s hosted on GitHub Pages, which keeps standard server logs, including IP addresses, for security, as described in GitHub’s privacy statement.'
		}
	];
</script>

<svelte:head>
	<title>Privacy · Lamplens</title>
	<meta
		name="description"
		content="Lamplens never connects to the internet, not even once. There's nothing to sign in to, nothing to opt out of, and no one watching what you read."
	/>
</svelte:head>

<PageShell
	eyebrow="Privacy"
	title="Nothing leaves your phone"
	lead="Lamplens never connects to the internet, not even once. There’s nothing to sign in to, nothing to opt out of, and no one watching what you read."
	contactTitle="Questions about privacy?"
	contactLine="We’re happy to explain anything here."
	lastUpdated="Last updated 14 December 2026. Changes to this policy appear on this page with a new date."
>
	<div class="facts">
		{#each facts as fact (fact.title)}
			<Card>
				<h3>{fact.title}</h3>
				<p>{fact.body}</p>
			</Card>
		{/each}
	</div>

	<section aria-labelledby="details-title" class="details">
		<h2 id="details-title">The details</h2>
		<Card>
			<div class="rows">
				{#each sections as section (section.title)}
					<div class="row">
						<h3>{section.title}</h3>
						<p>{section.body}</p>
					</div>
				{/each}
			</div>
		</Card>
	</section>
</PageShell>

<style>
	.facts {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(min(300px, 100%), 1fr));
		gap: 20px;
	}

	.rows {
		display: flex;
		flex-direction: column;
	}

	/* A heading column and a text column: the only two-column prose on the site, so the only rule
	   that needs a breakpoint to stack on a phone. */
	.row {
		display: grid;
		grid-template-columns: 280px minmax(0, 34em);
		gap: 8px 40px;
		padding: 24px 0;
		border-top: 1px solid var(--card-border);
	}

	.row:first-child {
		padding-top: 0;
		border-top: 0;
	}

	.row:last-child {
		padding-bottom: 0;
	}

	@media (max-width: 700px) {
		.row {
			grid-template-columns: 1fr;
			gap: 6px;
			padding: 20px 0;
		}
	}
</style>
