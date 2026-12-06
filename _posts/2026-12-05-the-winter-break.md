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

I'd been on the $200 a month Max 20 plan since July or the beginning of August. Getting there went something like this: day one on $20, day two on $100, and $200 before the first week was out. The goal every week was to get as close to 100% of that token budget as I could, and to make good use of the tokens. That worked fine, right up until I wanted to do something else.

By the end of the year I knew there were things I needed to spend some time learning more about, things we don't focus on that much while working in the kernel. Software architecture was at the top of that list. But an idle prompt, with a Max 20 budget sitting there potentially not doing anything, would always pull me back to work on one more thing. I'd sit down to read and end up starting a session instead.

So in January I spun the plan back down to $20, where it had all started that summer. With no big budget sitting idle, there was no "one more thing" pulling me back to the terminal, and the books finally got a turn.

It's also something Manuel Odendahl talked about in [a talk he gave a few years ago](https://www.youtube.com/watch?v=Z7t9RJGomK8&t=2037s), "Go Go Golems: Computers Should Compute." He makes a point of dedicating time to practice and thinking. Every Saturday he goes to a coffee shop, and, as he put it, "I'm not looking for results, it's just time that I reserve to do this stuff." He calls it creative practice. Earlier in the same talk he warns that grinding through boilerplate under pressure keeps you from thinking about the software you're writing. A Max 20 budget that wants to be used every week can do that too. My two months off were a long Saturday at the coffee shop.

## What I Actually Did

I read, though not as much as I'd planned. When I picked things back up in March, I admitted to Claude that I hadn't gotten as far through the stack as I'd hoped.

As best I can remember, what I did finish was *Learning Systems Thinking* by Diana Montalion, *Fundamentals of Software Architecture* by Mark Richards and Neal Ford, and *A Philosophy of Software Design* by John Ousterhout.

Manuel has advice for that part as well. In the same talk he says "reading is great, not reading books is even greater": keep a shelf of books ready for when you need them, and read the tables of contents. I did some of both.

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

## Reading Now

Looking back, the break was the right call, and today I wouldn't need it. Now there's Duet and a much more model-directed way of working, so I can sit down with a book related to what we're building while the agents get on with things, and it doesn't feel like I'm wasting a subscription. And there's always more to do than tokens to do it with. By the middle of the week I'm usually slowing down and switching to other models and providers until the reset. An idle plan is not my problem anymore.

## Next Time, on Code Assisted

March, a hotel room in San Diego, and an iPad. We planned the day's work in the morning, let it run on the machine at home while I was out, and checked in from the hotel at night. Diceman got rewritten in Rust, fatescroll and deckbox showed up, and a dog app got designed over breakfast.

{% chat %}
Claude: So how many of the books did you finish?
Me: Three.
Claude: Out of?
Me: Next question.
@code-reviewer: I have notes on that answer.
{% endchat %}
