<script lang="ts">
	import AppStoreButton from '#lib/AppStoreButton.svelte';
	import DeviceFrame from '#lib/DeviceFrame.svelte';
	import FeatureCard from '#lib/FeatureCard.svelte';
	import PaperPanel from '#lib/PaperPanel.svelte';

	const cards = [
		{
			title: 'Behind every word',
			body:
				'Press and hold any word for its meaning, then go deeper: the Hebrew or Greek word in the verse, how to say it, and what it means.'
		},
		{
			title: 'Seven translations',
			body:
				'King James (KJV), World English (WEB), Berean Standard (BSB), American Standard (ASV), Young’s Literal (YLT), Darby and Webster. All in the public domain, one tap apart.'
		},
		{
			title: 'Lightning fast',
			body:
				'Opens straight to your page and searches the whole Bible as fast as you can type. Every word is stored on your phone, so there is never anything to load.'
		}
	];

	const shots = [
		{
			src: '/screenshots/read.webp',
			w: 640,
			h: 1386,
			alt: 'John 3 in the King James Version, typeset on sepia paper',
			title: 'Read',
			body: 'Typeset like a printed Bible.'
		},
		{
			src: '/screenshots/listen.webp',
			w: 640,
			h: 1386,
			alt: 'Read Aloud playing John 3 in sepia, with the Listening bar and its timer',
			title: 'Listen',
			body: 'A natural voice reads to you.'
		},
		{
			src: '/screenshots/dig-deeper.webp',
			w: 640,
			h: 1386,
			alt: 'The Hebrew words of Genesis 1:1 in sepia, each with its pronunciation and meaning',
			title: 'Dig deeper',
			body: 'Any word, back to its Hebrew or Greek.'
		}
	];
</script>

<svelte:head>
	<title>Lamplens</title>
	<meta
		name="description"
		content="A natural voice that reads aloud, seven translations, and the Hebrew and Greek behind every word. All on your phone: no signal, no account, no cost."
	/>
	<meta property="og:title" content="Lamplens" />
	<meta
		property="og:description"
		content="A natural voice that reads aloud, seven translations, and the Hebrew and Greek behind every word. All on your phone: no signal, no account, no cost."
	/>
	<meta property="og:type" content="website" />
	<meta property="og:url" content="https://lamplens.app/" />
	<meta property="og:image" content="https://lamplens.app/og-card.png" />
	<meta property="og:image:width" content="1200" />
	<meta property="og:image:height" content="630" />
	<meta
		property="og:image:alt"
		content="A link card: the Lamplens app reading John 3 in sepia with the playback bar running, beside the lamp logo and the words Free forever, 100% offline, Instant search, and a Download on the App Store badge."
	/>
	<meta name="twitter:card" content="summary_large_image" />
	<meta name="twitter:image" content="https://lamplens.app/og-card.png" />
	<meta
		name="twitter:image:alt"
		content="A link card: the Lamplens app reading John 3 in sepia with the playback bar running, beside the lamp logo and the words Free forever, 100% offline, Instant search, and a Download on the App Store badge."
	/>
</svelte:head>

<main id="top">
	<section class="hero">
		<div class="hero-copy">
			<h1>Let the Bible speak to you</h1>
			<p class="lead">
				A natural voice that reads aloud, seven translations, and the Hebrew and Greek behind every
				word. All on your phone: no signal, no account, no cost.
			</p>
			<div class="buy">
				<AppStoreButton />
				<span class="free"><strong>Free forever</strong> · iPhone</span>
			</div>
		</div>
		<div class="hero-shot">
			<DeviceFrame
				src="/screenshots/hero-read-aloud.webp"
				alt="Lamplens in sepia, reading John 3 aloud, with a bar in the margin beside the highlighted verse being read"
				width="min(290px, 68vw)"
				bezel={5}
				screenRadius={35}
				shadow="var(--shadow-hero)"
				intrinsicWidth={560}
				intrinsicHeight={1212}
				loading="eager"
				decoding="async"
			/>
		</div>
	</section>

	<section aria-labelledby="see-title" class="see">
		<p class="eyebrow">At a glance</p>
		<h2 id="see-title">Read. Listen. Dig deeper.</h2>
		<div class="row" tabindex="0" role="group" aria-label="App screenshots">
			{#each shots as shot (shot.title)}
				<figure>
					<DeviceFrame
						src={shot.src}
						alt={shot.alt}
						width="100%"
						intrinsicWidth={shot.w}
						intrinsicHeight={shot.h}
					/>
					<figcaption>
						<strong>{shot.title}</strong>
						<span>{shot.body}</span>
					</figcaption>
				</figure>
			{/each}
		</div>
	</section>

	<section aria-labelledby="go-title" class="pair">
		<div class="copy">
			<p class="eyebrow">Works anywhere</p>
			<h2 id="go-title">Your Bible goes where you go</h2>
			<p class="lead tight">
				Every translation, voice and dictionary lives on your phone. Leave the city and the signal
				behind, and Lamplens keeps reading.
			</p>
		</div>
		<div class="side art">
			<img
				src="/illustrations/nature-1.0.svg"
				alt="A hiker walks a trail away from a distant city, listening to Lamplens through an earbud while the phone plays from his backpack."
				width="800"
				height="500"
				loading="lazy"
			/>
		</div>
	</section>

	<section aria-labelledby="sleep-title" class="pair reversed">
		<div class="copy">
			<p class="eyebrow">Sleep timer</p>
			<h2 id="sleep-title">Fall asleep to Scripture</h2>
			<p class="lead tight">
				Set a timer and put your phone down. Lamplens reads on, chapter after chapter, then fades out
				gently when the time is up. The lock screen shows the time left, with no need to unlock.
			</p>
		</div>
		<div class="side art">
			<img
				src="/illustrations/sleep-2.0.svg"
				alt="Someone asleep in bed at night as Lamplens reads aloud from the nightstand, dreaming of three crosses on a hill."
				width="800"
				height="500"
				loading="lazy"
			/>
		</div>
	</section>

	<section aria-labelledby="voices-title" class="pair">
		<div class="copy">
			<p class="eyebrow">Read aloud</p>
			<h2 id="voices-title">Four natural voices</h2>
			<p class="lead tight">
				Freya and Spencer are British, Harper and Russell are American. Every voice is built in and
				reads right on your phone, so it works with no signal. Change it whenever you like.
			</p>
			<div class="points">
				<p><strong>Keep your place</strong>A thin bar in the margin marks the verse being read.</p>
				<p><strong>From the lock screen</strong>Play, pause, or skip back and ahead a verse at a time from the lock screen or your headphones.</p>
			</div>
		</div>
		<div class="side">
			<DeviceFrame
				src="/screenshots/voices.webp"
				alt="The four voices in sepia: Freya, Spencer, Harper and Russell, each with how it sounds"
				width="260px"
				screenRadius={32}
				intrinsicWidth={500}
				intrinsicHeight={1083}
			/>
		</div>
	</section>

	<section aria-labelledby="private-title" class="pair reversed">
		<div class="copy">
			<p class="eyebrow">Private</p>
			<h2 id="private-title">Nothing leaves your phone</h2>
			<p class="lead tight">
				Lamplens never connects to the internet, not even once. Your highlights, notes and bookmarks
				stay on your phone, and they’re yours for good.
			</p>
		</div>
		<div class="side art">
			<img
				src="/illustrations/nature-2.0.svg"
				alt="A woman explores a tropical island beach, a yacht anchored in the cove, listening to Lamplens from her backpack."
				width="800"
				height="500"
				loading="lazy"
			/>
		</div>
	</section>

	<section aria-labelledby="notes-title" class="pair reversed">
		<div class="copy">
			<p class="eyebrow">Your study</p>
			<h2 id="notes-title">Highlight, note and bookmark</h2>
			<p class="lead tight">
				Tap a verse to highlight it in one of six colours, write a note on it, or save it as a
				bookmark.
			</p>
			<div class="points">
				<p><strong>All in one place</strong>Your bookmarks, highlights and notes are gathered in one list. Tap any of them to jump straight back to the verse.</p>
				<p><strong>Yours to keep</strong>Everything stays on your phone and is included in its normal backup. You can export it whenever you like.</p>
			</div>
		</div>
		<div class="side">
			<DeviceFrame
				src="/screenshots/notes.webp"
				alt="A verse in sepia, tapped, offering six highlight colours, a note and a bookmark"
				width="260px"
				screenRadius={32}
				intrinsicWidth={500}
				intrinsicHeight={1083}
			/>
		</div>
	</section>

	<section aria-labelledby="share-title" class="pair">
		<div class="copy">
			<p class="eyebrow">Sharing</p>
			<h2 id="share-title">Share a verse</h2>
			<p class="lead tight">
				When a verse lands, send it to someone who needs it. It arrives as a clean text, with the
				reference included.
			</p>
		</div>
		<div class="side art">
			<img
				src="/illustrations/share-1.2.svg"
				alt="A text conversation: a note to a friend, then a shared verse, 'A friend loves at all times; and a brother is born for adversity. — Proverbs 17:17 (WEB)', and the friend's grateful reply."
				width="800"
				height="500"
				loading="lazy"
			/>
		</div>
	</section>

	<section aria-labelledby="why-title" class="why">
		<p class="eyebrow">The details</p>
		<h2 id="why-title">Made for unhurried reading</h2>
		<div class="grid">
			<FeatureCard title={cards[0].title}>
				{#snippet icon()}
					<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#3A2E22" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="10.5" cy="10.5" r="6" /><path d="M15 15 L20 20" /></svg>
				{/snippet}
				{cards[0].body}
			</FeatureCard>
			<FeatureCard title={cards[1].title}>
				{#snippet icon()}
					<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#3A2E22" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 5 L10 5 A2 2 0 0 1 12 7 L12 20 A2 2 0 0 0 10 18 L4 18 Z" /><path d="M20 5 L14 5 A2 2 0 0 0 12 7 L12 20 A2 2 0 0 1 14 18 L20 18 Z" /></svg>
				{/snippet}
				{cards[1].body}
			</FeatureCard>
			<FeatureCard title={cards[2].title}>
				{#snippet icon()}
					<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#3A2E22" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M13 3 L5 13.5 L11.5 13.5 L10.5 21 L19 10 L12.5 10 Z" /></svg>
				{/snippet}
				{cards[2].body}
			</FeatureCard>
		</div>
	</section>

	<section aria-labelledby="belief-title" class="belief">
		<PaperPanel>
			<div class="belief-inner">
				<div class="belief-quote">
					<p class="eyebrow">Why it’s free</p>
					<h2 id="belief-title">What we believe</h2>
					<blockquote>
						<p>“The word of God is not bound.”</p>
						<footer>2 Timothy 2:9</footer>
					</blockquote>
				</div>
				<p class="belief-body">
					We believe Scripture belongs to everyone. It shouldn’t sit behind licences, paywalls,
					sign-ins or usage rules. So Lamplens carries only translations that are free for anyone to
					read, copy and share, and it needs no servers, no subscriptions and no one’s permission.
					Nothing stands between you and the Word, and nothing ever will. Every translation is in the
					public domain: free to read, copy and share, with no one’s permission needed.
				</p>
			</div>
		</PaperPanel>
	</section>

	<section id="download" aria-labelledby="get-title" class="closing">
		<h2 id="get-title">Free forever</h2>
		<p class="lead center">
			For iPhone. No ads, no purchases, no subscription. Ever.
		</p>
		<AppStoreButton />
		<p class="verse">
			<span class="scripture">“Freely ye have received, freely give.”</span>
			<span class="scripture-ref">Matthew 10:8</span>
		</p>
	</section>
</main>

<style>
	.hero {
		max-width: var(--container);
		margin: 0 auto;
		/* A short bottom, so the top of "At a glance" peeks into a laptop screen. */
		padding: clamp(24px, 4vw, 48px) var(--gutter) clamp(16px, 2vw, 24px);
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 32px 40px;
	}

	.hero-copy {
		flex: 1 1 380px;
		min-width: 0;
		display: flex;
		flex-direction: column;
		gap: 24px;
	}

	h1 {
		font-size: var(--h1);
	}

	.lead {
		font-size: var(--lead);
		line-height: 1.55;
		color: var(--ink-soft);
		max-width: 30em;
	}

	.buy {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 16px;
		margin-top: 8px;
	}

	.free {
		font-size: 20px;
		line-height: 1.3;
		color: var(--ink-soft);
	}

	.free strong {
		font-weight: 700;
		color: var(--ink);
	}

	.hero-shot {
		flex: 1 1 300px;
		display: flex;
		justify-content: center;
	}

	.see {
		padding: var(--section) 0;
	}

	.see h2,
	.see .eyebrow {
		max-width: 1128px;
		margin: 0 auto;
		padding: 0 var(--gutter);
		text-align: center;
	}

	.see .eyebrow {
		margin-bottom: var(--below-eyebrow);
	}

	/* Read, Listen, Dig deeper. A fluid grid that wraps itself: one column on a phone, three across
	   once there is room for three 240 px columns. Before this it was a horizontal scroller, so a
	   phone showed the first shot and half the second and the third was off screen. */
	.row {
		max-width: 1128px;
		margin: 0 auto;
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(min(240px, 100%), 1fr));
		justify-items: center;
		gap: clamp(20px, 3vw, 40px);
		/* The heading's 18 px is the gap; this only adds the page gutter either side. */
		padding: 18px var(--gutter) 0;
	}

	figure {
		margin: 0;
		min-width: 0;
		max-width: 100%;
		display: flex;
		flex-direction: column;
		align-items: center;
		/* The caption carries its own 28 px and 6 px; no flex gap on top of them. */
		gap: 0;
	}

	figure img {
		max-width: 100%;
		height: auto;
	}

	figcaption {
		text-align: center;
	}

	figcaption strong {
		display: block;
		font-size: 20px;
		font-weight: 600;
		letter-spacing: -0.01em;
		color: var(--ink);
		text-wrap: balance;
		margin-top: 28px;
		margin-bottom: 6px;
	}

	figcaption span {
		/* Block, so its top edge lands where the 6 px margin says: an inline box sits inside the
		   figcaption's inherited 1.55 line box, which added 4–5 px of half-leading above it. */
		display: block;
		font-size: 16px;
		line-height: 1.45;
		color: #7a6f62;
		text-wrap: balance;
	}

	.pair {
		max-width: var(--container);
		margin: 0 auto;
		padding: var(--section) var(--gutter);
		display: grid;
		grid-template-columns: 1fr;
		gap: 32px;
		align-items: center;
	}

	/* Stacked on a phone in the same order every time: words, then the picture. */
	.pair .side {
		order: 2;
	}

	/* The one media query on the site: the design asks for a 1fr / 1.15fr split with the text level
	   with the middle of the picture, which a clamp cannot express. */
	@media (min-width: 760px) {
		.pair {
			grid-template-columns: minmax(0, 1fr) minmax(0, 1.15fr);
			gap: 72px;
		}

		.pair.reversed .copy {
			order: 2;
		}

		.pair.reversed .side {
			order: 1;
		}
	}

	.copy {
		flex: 1 1 380px;
		min-width: 0;
		display: flex;
		flex-direction: column;
		/* No gap: the eyebrow's 12 px and the heading's 18 px are the whole of the spacing, rather
		   than a flex gap added on top of them. */
		gap: 0;
	}

	.lead.tight {
		max-width: 520px;
	}

	.points {
		margin-top: 8px;
		max-width: 520px;
		display: flex;
		flex-direction: column;
		border-top: 1px solid var(--rule);
	}

	.points p {
		padding: 18px 0;
		border-bottom: 1px solid var(--rule);
		color: var(--ink-soft);
	}

	.points strong {
		display: block;
		font-weight: 600;
		font-size: 20px;
		letter-spacing: -0.01em;
		color: var(--ink);
	}

	.side {
		flex: 1 1 260px;
		min-width: 0;
		display: flex;
		justify-content: center;
	}

	/* The illustrations are 800 x 500, so they need a wider column than a 260 px phone: full content
	   width on a phone, capped beside the text on a desktop. Their corners are rounded in the artwork
	   itself (rx 28 in the SVG), so no clip is added here. */
	.side.art {
		flex: 1 1 400px;
	}

	.side.art img {
		width: 100%;
		max-width: 520px;
		height: auto;
		border-radius: 24px;
	}

	.why {
		max-width: var(--container);
		margin: 0 auto;
		padding: var(--section) var(--gutter);
	}

	.why h2 {
		margin-bottom: var(--below-heading);
	}

	.grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(min(300px, 100%), 1fr));
		gap: 20px;
		margin-top: var(--below-heading);
	}

	.belief {
		max-width: var(--container);
		margin: 0 auto;
		padding: var(--section) var(--gutter);
	}

	.belief-inner {
		padding: clamp(24px, 4vw, 48px);
		display: flex;
		flex-wrap: wrap;
		align-items: flex-start;
		gap: 28px 56px;
	}

	.belief-quote {
		flex: 1 1 280px;
		min-width: 0;
		display: flex;
		flex-direction: column;
		gap: 0;
	}

	.belief-quote h2 {
		margin-bottom: var(--below-heading);
	}

	blockquote {
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	blockquote p {
		font-style: italic;
		font-size: var(--quote);
		line-height: 1.3;
		text-wrap: balance;
		max-width: 24ch;
	}

	blockquote footer {
		font-size: 16px;
		color: var(--paper-ink-soft);
	}

	.belief-body {
		flex: 1 1 300px;
		min-width: 0;
		font-size: var(--body);
		line-height: 1.65;
		color: var(--paper-ink);
	}

	.closing {
		max-width: var(--container);
		margin: 0 auto;
		padding: var(--section) var(--gutter);
		display: flex;
		flex-direction: column;
		align-items: center;
		text-align: center;
		/* 18 px between the heading, the line and the badge. */
		gap: 18px;
	}

	.closing h2 {
		margin-bottom: 0;
	}

	.closing h2 {
		font-size: var(--h1);
		line-height: 1.1;
	}

	.lead.center {
		max-width: 520px;
	}

	.verse {
		margin-top: 8px;
		color: var(--ink-soft);
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: 0 0.4em;
		max-width: none;
	}

	.verse .scripture {
		font-style: italic;
	}
</style>
