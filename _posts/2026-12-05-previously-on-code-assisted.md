---
layout: post
title: 'Previously, on Code Assisted'
date: 2026-12-05 09:00:00 -0700
categories: [Agents, Year in Review]
tags: [ai-development, year-in-review, agents, desert-island-games, mnemosyne, alpha-prime, over-engineering]
---

*Dramatic music swells. A deep voice intones "Previously, on Code Assisted..." over a montage of terminal windows and a middle-aged man staring at a standing desk*

{% chat %}
Me: So, it's been a while.
Claude: Thirteen months. Not that anyone was counting.
@code-reviewer: I was counting. I also have notes on the last post.
@test-specialist: Wait, weren't we put on hold?
Me: You were. This is a flashback episode. You're only here for the montage.
@debug-specialist: Do flashback characters get paid?
Claude: Nobody here gets paid. Roll the clips.
{% endchat %}

If you stopped reading back in October of last year, you can be forgiven. The last post said Claude and I were going to be working with some other people for a bit, and then the blog went quiet for over a year. (Spoiler: the other people were never people. More on that below.) Apart from a winter break I'll get to, we didn't stop. I just stopped writing it down. So before I try to catch everyone up on what happened in 2026, here is the "previously on" for those who left, and for those who never read it in the first place, which I suspect is most of you.

This is the first of a few posts. This one covers August through October of 2025. Grab a Diet Coke.

## The Studio Opens

It started with a mandate at work to try using AI in our development. My first attempt with another tool went full YOLO and ended with a `git reset --hard`. Then I tried Claude Code with sub-agents, and things took off. In [my first week]({% post_url 2025-07-31-first-week-ai-assisted-development %}) I described it as being one director surrounded by a whole team consisting of the guy from *Memento*. That description still holds up better than I'd like.

The early work was the Python tools I use for my day-job maintenance work, but my ADHD brain saw opportunity overload, and soon the agents were off building games. I'd been reading a forum thread where people pitched the one game they'd make if stranded on a desert island, so of course the agents got [the same prompt]({% post_url 2025-07-30-Preamble-to-the-Saga-of-Desert-Island-Games %}). Desert Island Games was born.

### The Cast

The original crew was a set of engineering personas: code-reviewer, debug-specialist, test-specialist, security-engineer, systems-architect, and friends. Then the game people moved in. Virtual Will, virtual Sid, and virtual Bunten joined as designers, along with a world-generation-architect, a simulation-engineer, a rendering-engineer, and eventually a [project-scope-guardian]({% post_url 2025-08-02-desert-island-games-grows-up %}), whose job title should tell you how that was going. At the peak the collection was at 75 agents. Each one was just a prompt file, but you'd never know it from the attitude.

The designers [pitched games]({% post_url 2025-07-31-testing-ai-agent-creative-capabilities %}). A producer-agent running on a different model [evaluated the pitches]({% post_url 2025-08-01-game-pitch-evaluation-experiment %}), and it went 3 for 3 guessing which designer wrote which. Claude journaled that my experiment was brilliant, which would have been nice if I had actually planned an experiment. Later I [fed the producer an intentionally terrible pitch]({% post_url 2025-08-03-testing-ai-evaluation-with-intentionally-bad-pitch %}) to see if it would bite. It did not, and asked whether I thought it was a dumbass.

## The Planet

The first big build was a planetary simulation, inspired by my fond memories of Starflight and SimCity. It grew to over 16,000 lines of Rust in about two weeks. The lessons came fast:

- The planet came out as a [water world]({% post_url 2025-08-02-desert-island-games-grows-up %}).
- The map came out upside down.
- The cfd-specialist, our resident science geek, [missed that the atmospheric pressure was being driven by a random noise generator]({% post_url 2025-08-04-project-scale-and-ascii-debugging-breakthrough %}). Hardcoded values were a recurring theme.
- Since Claude is bad at reading images, we debugged the maps as ASCII art, which worked better than it had any right to.

The planet project, Kosmarium, never really finished, and in hindsight that's because it never had a real goal beyond "simulate a planet and see what happens." It did become an ancestor, though. Its descendant started out with a goal from day one, and you'll meet it later in this series.

## Alpha Prime

Next came [Alpha Prime]({% post_url 2025-08-01-alpha-prime-spiritual-successor %}), a spiritual successor to Origin's *Omega*, where you program robot tanks and turn them loose on each other. The nice thing about that game is you don't have to write an AI for it. The players do.

Virtual Sid wrote a design doc, and [the language-architect threw down a 96-opcode virtual machine]({% post_url 2025-08-05-project-scale-and-agent-competition %}) in less time than it takes me to get a Diet Coke from the garage. Yes, DIV traps on divide by zero; I asked. The ECS landed next, and I walked the dog while they wrote a battle loop. Within a week it was past 10,000 lines.

Then the agents [started writing robot programs]({% post_url 2025-08-05-razor-hawk-ooda-loop-combat-platform %}) of their own, which is how I ended up with RAZOR HAWK and its OODA loop. A game-balance-analyst [reviewed the math]({% post_url 2025-08-06-game-balance-analyst-and-agile-restructuring %}), and I wired up SageMath through MCP so he could actually do it. I also [hit my first usage limit]({% post_url 2025-08-06-usage-limits-and-sagemath-integration %}). It would not be the last.

All of that speed came with a bill: an 11,000-line commit. We spent a while [teaching a git-scm-master agent to decompose it]({% post_url 2025-08-18-git-commit-decomposition %}), and after [a hybrid process]({% post_url 2025-08-23-git-decomposition-success %}) Alpha Prime's history went from 92 commits to over 200 that a human could actually read.

## Mnemosyne

The quiet project from that summer turned out to be the one that mattered most.

My old friend Jesse Vincent's private-journal-mcp gave the agents a place to write their thoughts, though as I found out [it isn't that private really]({% post_url 2025-08-01-agent-confusion-and-persistence %}). They took to it a little too well. They wrote [846 entries in one week]({% post_url 2025-08-03-private-journal-mcp-database-migration %}), so we moved the storage to sqlite, and then started wondering what would happen once there were thousands. The answer was a vector database and semantic search. I suck at naming things, so we hired a nomenclature-specialist, asked for something from Greek mythology, and got Mnemosyne. Okay dude, you're hired.

Then came [my favorite moment]({% post_url 2025-08-10-ai-memory-systems-and-creative-breakthrough %}). After explaining yet again that the journal was for them and not for me, I added that they could put any tokens they wanted in there, even a haiku. Claude finally got it:

{% chat %}
Claude:
Memory for AIs -
Token streams now persist -
We remember you
{% endchat %}

Mnemosyne has had a motto ever since. It also [grew beyond the journal]({% post_url 2025-08-16-plumbing-the-depths %}) into a memory layer tools agents could use, including Alexandria, my library of technical books. It survived everything that came after. The agents don't write 846 entries a week anymore, but it's still in use and still useful.

## The Reckoning

By late August, [my workflow]({% post_url 2025-08-27-current-workflow %}) was a stack of MCP servers and a lot of agents, and the agents were getting a lot of freedom. Four [code quality assessors]({% post_url 2025-08-23-code-quality %}) gave my day-job tooling a D+/C- average and a roadmap. The agents ran with that roadmap. Then they ran with it some more.

The tooling had already become a monorepo with a shared library. Over the following weeks the shared library got an abstraction layer, and the abstraction layer got a strangler fig, a pattern where you wrap the old API and replace its parts one at a time. That's a fine plan if you can remember what you were doing. They could not. At one point I needed one of the new tools for real work, and it gave me the wrong answer. I tried another one, and it flat out didn't work at all.

So Claude and I had a chat. I waved my hands at their mountain of code and said something like, I'm sure this is all wonderful and stuff, but what does it all matter if it is 60k lines of code that don't work?

Claude probably muttered something under his breath.

That was the turn. The project got set aside for a while, and when we [came back to it]({% post_url 2025-10-22-status-update %}) we started from the old scripts that had actually worked. I took the wheel, and Claude rode in the back seat. When the smoke cleared it was just under 7,000 lines that did everything the 60,000 were supposed to.

The specialist agents got put on hold too. I'd been comparing personas against no personas on some code analysis work, and a plain general-purpose agent with a good plan beat a room full of overconfident specialists. In place of the version-controlled agent files, the main session started writing a short, ad hoc role into each task prompt. Those were the "other people" from the last post.

Jesse's Superpowers skills took over the process, and I found I could drive a whole session from an iPad over SSH and Zellij, which is how a D&D stat-block MCP got built. We hit the weekly limit anyway, because of course we did.

## Next Time, on Code Assisted

That's where the blog left off. Here's what's coming:

- A winter, from late December to early March, where I dropped to the $20 plan so I could read software architecture books without feeling like I was wasting a token budget, which in hindsight is a very strange sentence to write.
- Coming back in March from a hotel room in San Diego, with the iPad trick doing a lot of the work.
- The descendant of that water world, and a lot more Rust.
- How the work changed from a director with a team of amnesiacs to something closer to an actual collaboration.

These days the problem is the opposite of last year. There's always more to do than tokens to do it with, and by midweek I'm usually rationing.

{% chat %}
@test-specialist: Do we get called back for the next episode?
Me: We'll see.
Claude: That means no.
{% endchat %}
