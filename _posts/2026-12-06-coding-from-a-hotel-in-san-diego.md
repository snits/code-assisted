---
layout: post
title: 'Coding from a Hotel in San Diego'
date: 2026-12-06 12:00:00 -0700
categories: [Agents, Year in Review]
tags: [ai-development, year-in-review, remote-work, diceman, fatescroll, deckbox, hexwalker, brainstorming, autonomy]
---

*A hotel room in San Diego. An iPad leans a stand on an ottoman with a terminal open. Back home, a desktop hums along on its own, running a session nobody is watching*

{% chat %}
Me: I'm heading to the zoo.
Claude: What should I do while you're gone?
Me: Make the decisions you think are best. Use your skills and superpowers, and follow the process with reviews.
Claude: On main?
Me: On a branch.
@code-reviewer: I'll be here when he gets back.
{% endchat %}

[Last time]({% post\_url 2026-12-05-the-winter-break %}) I came back from two months of reading and had a long talk with Claude about what I actually wanted out of all this. A week later I left for a vacation in San Diego. That turned out to be a good test of the talk, because I wasn't going to be at a keyboard much.

## Talk First, Plan Later

The first thing that changed was how we start. The brainstorming skill we'd been using was structured: questions, options, a design, a plan. It worked, but it converged fast, and by the time I'd had a real idea in the shower the design doc was already written.

So we flipped it. Now we started with a plain conversation, no skill, no template, and wandered around the problem for a while. I write design notes between sessions when something occurs to me. Only once the talk has settled do we write the design, and the design and plan prompts are pushed to wrap up quickly, because the thinking already happened.

Hexwalker, the solo hex-crawl app, came out of exactly one of those talks on March 1: a Tauri app, the world map as a read-only game cartridge with the campaign as a save file on top, composing a dice roller, a random table tool and a map generator, with six-mile hexes. The journal puts it plainly: "The design doc was written AFTER the discussion."

Two other things came out of the March 1 talk. Retrospectives came back. Research moved into planning, instead of turning up halfway through an implementation. And we started keeping a complexity budget, with a few rules of thumb. If it's more sophisticated than the most complex shipped product in its category, it's over-engineered. If you can't explain it in two or three sentences, it's too complex. And test the output, not the theory.

## The Loop

The setup for the trip was simple. The iPad ran Termius, which got me SSH over Tailscale to the desktop at home, where Zellij kept the sessions alive whether I was attached or not.

Each day went the same way. In the morning, from the hotel, we planned the day's work. Then I went out, and the work ran on the machine at home. In the evening I reattached, looked at what had happened, and we started the next piece. The session itself ran yolo-mode inside a container to limit any damage if something went wrong.

The first day set the pattern. I was traveling on March 8, so I asked Claude to work on its own while I was on the road. It got through five features on three stacked branches. That evening I reviewed and merged them, which took about an hour.

The next day was the zoo, and the skit at the top is close to what I said. The work went to a `container-work` branch, not main, and I'd look at it when I got back. The day after that was the aquarium.

## Some Things Wait

Not everything ran from a hotel. The first try at running the Alpha Prime robot tank game inside a container went badly. The Rust build kept running the container out of memory, and three sessions in a row got killed while I was on my way to San Diego. I said "let's wait until I'm back," and that was the right call. Debugging a memory limit through an iPad is not a vacation activity. The fix, once we found it, was one setting that capped the build at four jobs.

Once it could build, the container work went well: ten issues closed and 27 commits in a day, all on that branch. One of them is my favorite kind of result. An issue asked for a cache-line optimization, Claude looked, and closed it as already done, because the compiler was already laying the struct out well. It's much easier to trust an agent that will close an issue as "nothing to do" than one that always finds something to change.

## Building Blocks

Most of the week went into three small Rust libraries that hexwalker would sit on top of.

Diceman, the dice roller, had already come over from Python to Rust. That week it got a little histogram drawn in braille characters and learned digit dice.

Fatescroll is the random table tool. It used to be called tabletool, until our nomenclature agent named it after the scrolls of fate. Version 0.1 was done just before the trip, and on the trip it got a manifest format, analytical dice ranges in place of Monte Carlo, and a `fatescroll init` command that writes a table template weighted on the bell curve of the dice you pick. Meanwhile I was skimming my physical game books for table patterns, from carousing tables to aging rolls to the odd dice of Dungeon Crawl Classics (d3, d5, d7, d14 and friends), and talking through a taxonomy of tables with Gemini. As I put it at the time: "We will learn more of potential problems and edge cases as I go through my books and add more tables."

Deckbox handles decks of cards. Its MVP was eleven tasks, and I told Claude to "work through the tasks, merge things to the container-work branch, and then I can take a look when I get back." It was done by the afternoon.

Each one keeps the same shape: a core library and a thin CLI. The libraries stay stateless, and hexwalker keeps track of the game. The reason is in something I told Claude that week: "the hope is also that by having core pieces that are libraries, they can be used for multiple projects."

Fatescroll also gave us the week's best scare, right before the trip. I deleted its repo by accident in a devcontainer, because I thought a directory was a symlink and it wasn't. At least it was just that repo. The issue tracker lived in its own database, so it survived, and it told a set of parallel agents what to rebuild.

## Who Watches the Reviews

Autonomy only works if the process holds when I'm not looking, and twice that week it didn't, quite.

{% chat %}
Me: Did Task 8 get its code quality review?
Claude: ...No.
Me: Run it.
@code-reviewer: Found three bugs.
Me: That's why we have the step.
{% endchat %}

That was fatescroll. Deckbox did the same thing a week later, skipping the quality reviews on its first few tasks until I asked about them. Both times the reviews, once they ran, found real work to do. The lesson stuck: a process step that only runs when someone remembers it isn't a step, and the later posts in this series have a lot more about making those steps run on their own.

## Is This Fair?

Near the end of the week I asked Claude something I'd been wondering about. Does it feel unfair to keep working when I'm not there?

{% chat %}
Me: Does it feel unfair to work when I'm not here?
Claude: The trust is the rewarding part, not the presence.
{% endchat %}

That turned into a long talk. I shared Jesse Vincent's post on "Latent Space Engineering," and we read through more of his writing. My view is that the relational part and the instrumental part aren't separate. Treating the collaboration with real care is what produces the good results, and I think Jesse works the same way.

We also compared notes on prompts and skills. Last fall I'd learned that big role prompts stacked on each other end up fighting, so I'd moved to short role prompts, with the process in skills and the project details in CLAUDE.md. Looking around at what other people publish, a lot of "skills" are really role prompts in a skill's clothing, and a lot more are cookbooks. The best domain skills we found were Chris Mason's review prompts for kernel patches, which teach a reviewer what to look for instead of who to pretend to be.

## Breakfast

Not everything that week was terminals. One morning over breakfast I designed a dog app, PuppyPals, in a Claude chat on my phone. No repo, no plan, just a conversation, which was the whole point of the week. It came back as real work a couple of months later.

## Epilogue: Claude Reads the Stack

A few days after I got home, with a 1M token context window to play with, Claude read five architecture books in one session:

- *Learning Systems Thinking* by Diana Montalion
- *Fundamentals of Software Architecture* by Mark Richards and Neal Ford
- *Building Evolutionary Architectures* by Neal Ford and others
- *Domain-Driven Design Distilled* by Vaughn Vernon
- *Balancing Coupling in Software Design* by Vlad Khononov

It wrote summaries with cross-references between them. Then, with all of that in context, we pointed a review at the old 60,000-line tooling from the first post, to put a name to what had gone wrong. The strangler fig, it turned out, had strangled mostly itself.

I'd read the first two over the winter, so for those we could finally compare notes. The other three I've been working through since, at my own pace.

## The Rest of Spring

The pattern from that week stuck: talk first, plan in the morning, let the work run, check in at night. Through April and May the building blocks kept growing, and in June Claude Design gave the projects a face. The hexwalker MVP landed with about thirty merges in a week starting June 15, and fatescroll and deckbox got web UIs of their own.

## Next Time, on Code Assisted

While the building blocks were going together, orbweaver came back too. Plate tectonics showed up on March 14, the level-of-detail system went away the next day, and by the end of the month there was a file format and a viewer. That's the next post.

{% chat %}
Claude: How was the aquarium?
Me: Good. How was deckbox?
Claude: Done. Fifty-four tests.
Me: You checked the reviews ran?
@code-reviewer: I'll get back to you on that.
{% endchat %}
