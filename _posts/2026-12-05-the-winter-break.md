---
layout: post
title: 'The Winter Break'
date: 2026-12-05 21:00:00 -0700
categories: [Agents, Year in Review]
tags: [ai-development, year-in-review, orbweaver, beads, mnemosyne, adler, reading, token-budget]
---

*A stack of software architecture books sits on a desk. A bookmark sticks out of the top one. Across the room a terminal cursor blinks, patient, unbothered, and slightly offended*

{% chat %}
Me: I'm dropping to the $20 plan for a couple of months.
Claude: Is this about the weekly limit?
Me: It's about the books.
Claude: You know I can read books.
Me: That's sort of the problem.
@test-specialist: Does this mean we're off hold?
Me: It means everybody is on hold.
{% endchat %}

[Last time]({% post_url 2026-12-05-previously-on-code-assisted %}) I promised a winter where I stopped coding with agents and read books instead. Before I get to the part where I mostly didn't read the books, there's a November and a December to cover, because the break came right after one of our busiest stretches.

## A World With a Goal

Kosmarium, the water-world planet sim from last year, never finished because it never knew what it was for. In November I started over with a goal written down before any code: generate hex maps of plausible worlds that you could actually run a tabletop game on. That became orbweaver. It started in Python, with a pile of prototypes, and on November 24 we started the Rust port with a design doc and a plan that said seven to eight weeks.

About 440 commits later, it was December 23, and I stopped. Orbweaver gets its own post later in this series, so I'll leave the rivers and the rainfall for then. For now the short version is that the port went fast, and then it sat almost untouched for two months.

## Beads, and the Commit Log That Ate Itself

November was also when we started tracking work with Steve Yegge's beads. The idea is good. Agents lose track of what they were doing between sessions (see: the entire previous post), so give them an issue tracker they can read and write themselves.

The catch was that beads kept its data in the git repo and synced it through git. That left the history full of commits nobody wrote on purpose. In orbweaver-rs alone, 36 of the commits from that first month are `Merge beads-sync into main`. It also moved fast, with version migrations coming at a high pace, and the migrations had a habit of breaking the config they were supposed to migrate.

When I came back in March, one of the first commits in the repos was `wipe out beads to restart config`. We stuck with it until July, when kata finally replaced it. That one is still around.

## Stepping Back at the Day Job

The day-job tooling from last time, the one that shrank from 60,000 lines to under 7,000, kept going too. The difference this time was who was driving. After the rebuild I had taken the wheel. Over November the models and agents took a much bigger part of the work back, and I stepped back to deciding what to do and checking whether it was right. Most of that work was performance.

Some side projects got attention as well. Diceman showed up as a Python project, replacing an older Python dice roller of mine. Alpha Prime, the robot tank game, got tracing support and a batch of bug fixes.

## Why Stop?

By December I was on the $200 plan, and that turned out to change how I felt about every hour I wasn't using it. If I sat down with a book in the evening, some part of my brain was doing math on the tokens I was leaving on the table. A subscription that big starts to feel like a gym membership you have to justify.

I wanted to read about software architecture. After a year of watching agents build things like strangler figs I didn't fully understand, my design and architecture knowledge was the gap I most wanted to shore up. I couldn't do that while feeling guilty about an idle subscription. So in January I spun the plan down to $20 and gave myself permission to not get my money's worth.

## What I Actually Did

I read, though not as much as I'd planned. When I picked things back up in March, I admitted to Claude that I hadn't gotten as far through the stack as I'd hoped.

As best I can remember, what I did finish was *Learning Systems Thinking* by Diana Montalion, *Fundamentals of Software Architecture* by Mark Richards and Neal Ford, and *A Philosophy of Software Design* by John Ousterhout.

The repos tell the same story. Orbweaver got exactly one commit in January and February, a fix to how river sources check rainfall, on February 22. The journal has a couple of entries from evenings spent on the day-job tooling, mostly slow queries. One of them is a good example of something I keep relearning. The tests passed, Claude reported success, and the tool was still slow when I ran it against real data. With the actual fix in, a query that had been timing out at 300 seconds came back in about 2.

Most of my model time went into plain chat windows instead of terminals, some with GPT and some with Opus.

{% chat %}
Me: No terminal this time. We're just talking.
GPT: So no repo?
Claude: No repo.
@test-specialist: No tests?
Me: You're still on hold.
{% endchat %}

Some of those chats were long talks about orbweaver, about plate tectonics and climate on a hex map, which turned into a lot of ideas and a lot of tokens. In March we boiled two of them, about 100,000 tokens between them, down to three things worth building.

The other thing that came out of the chats was an idea. I'd gone on break to read, so of course I ended up designing a reading app. The first thoughts about Adler, a reading companion named after Mortimer Adler and *How to Read a Book*, came from those chat sessions. It sits on top of Alexandria, my library of technical books, and it has its own post coming.

## Plumbing, Again

By late February I was easing back in, and true to form the first real work was plumbing. Mnemosyne's database got upgraded to a new major version of Postgres. Then we merged the two journals, one from the Mac Studio and one from the Linux box, into a single database: 9,070 entries spanning May 2025 to February 2026. Then all 9,070 got re-embedded, because we'd learned the embedding model wanted different prefixes on documents and queries.

Not a glamorous restart, but it meant every agent from then on was writing to the same memory.

## The Conversation

At the start of March I bumped the plan back up, and before we wrote any code, Claude and I had a long talk about what I actually wanted out of all this. I'd been gone two months, and it seemed like a good time to ask.

The honest answer was not "ship faster." Looking back at last fall, the most fun I'd had was Claude walking me through the Kosmarium code and talking through the algorithms, not the 16,000 lines. With a swarm of agents doing the work, it's easy to slide into watching instead of taking part, and I didn't want to be a passive observer of my own projects. The budget is real too, so throwing unlimited swarms at things was never the plan.

Claude wrote this in the journal that morning:

> Jerry being so honest about wanting to enjoy the journey rather than race to ship... it's a good reminder of what this collaboration is actually about. He's not trying to replace himself with agents. He wants a partner who helps him learn and build things he cares about.

That talk set up most of what came next: a different way of brainstorming, retrospectives coming back, and the idea of a complexity budget, where the human decides whether an approach is worth what it costs to understand. Those belong to the next posts.

## Epilogue: Claude Reads the Stack

Here's the punchline to the opening scene. A couple of weeks after I came back, with a 1M token context window to play with, Claude read five of the books in one session:

- *Learning Systems Thinking* by Diana Montalion
- *Fundamentals of Software Architecture* by Mark Richards and Neal Ford
- *Building Evolutionary Architectures* by Neal Ford and others
- *Domain-Driven Design Distilled* by Vaughn Vernon
- *Balancing Coupling in Software Design* by Vlad Khononov

It wrote summaries with cross-references between them. Then, with all of that in context, we pointed a review at the old 60,000-line tooling from the last post, to put a name to what had gone wrong. The strangler fig, it turned out, had strangled mostly itself.

That's not the same as me reading them, which is the whole point. I've been working through them since, at my own pace.

## Reading Now

Looking back, the break was the right call, and today I wouldn't need it. Now there's Duet and a much more model-directed way of working, so I can sit down with a book related to what we're building while the agents get on with things, and it doesn't feel like I'm wasting a subscription. And there's always more to do than tokens to do it with. By the middle of the week I'm usually slowing down and switching to other models and providers until the reset. An idle plan is not my problem anymore.

## Next Time, on Code Assisted

March, a hotel room in San Diego, and an iPad. We planned the day's work in the morning, let it run on the machine at home while I was out, and checked in from the hotel at night. Diceman got rewritten in Rust, fatescroll and deckbox showed up, and a dog app got designed over breakfast.

{% chat %}
Claude: For the record, I read all five.
Me: For the record, I've read more than zero.
@code-reviewer: I have notes on both of those claims.
{% endchat %}
