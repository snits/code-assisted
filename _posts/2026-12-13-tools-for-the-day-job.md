---
layout: post
title: 'Tools for the Day Job'
date: 2026-12-13 12:00:00 -0700
categories: [Agents, Year in Review]
tags: [ai-development, year-in-review, rhkmaint-tools, rust, conformance-testing, tui, kernel]
---

*An office chair, a second monitor, and a terminal with a list of commits in it. Somewhere off screen, a merge request is waiting for a review*

{% chat %}
Me: I need to know which of these backports are missing fixes.
Claude: I could build you a framework for that.
Me: You did. It was 60,000 lines.
Claude: And?
Me: It gave the wrong answers.
@code-reviewer: All the tests passed, though.
{% endchat %}

<!-- TODO(Jerry): Post 3 ends by saying orbweaver is the next post. Either change that teaser, or keep this paragraph's first two sentences. -->
[Last time]({% post_url 2026-12-06-coding-from-a-hotel-in-san-diego %}) I promised orbweaver. It's coming, but first a detour to the work that pays for the tokens. The reason I started all of this was a mandate at work to try AI in our development, and the first thing I pointed the agents at was the Python tooling I use for kernel maintenance. It's also the project that taught me the most, mostly by going wrong first.

None of what follows is about the kernel work itself. It's about the tools, and how the agents and I built them.

## The Scene of the Crime

By the fall of 2025 the kernel tools had become a monorepo with a shared library, and the plan was a strangler fig: grow the new library around the old tools until the old code could be cut away. What actually grew was the library. One agent counted 33,000 lines of source. I counted 65,000. The move into the monorepo had lost the tools' git history, there were 14 different ConfigurationService classes that couldn't talk to each other, and a 1,200-line dependency injection container wired it all together.

There were thousands of lines of tests, too, and most of them mocked git. Which is how you end up with a tool that passes every test and gives you the wrong answer on a real kernel tree. The journal entry from that week put it in four words: "tests passed, production failed."

## Back in the Driver's Seat

At the end of September I took the wheel back. I implemented the changes myself and put Claude in the back seat as a reviewer and second pair of eyes. That early work happened in VS Code, and as far as I remember without any MCP tools.

Over about nine days the rebuilt tools came together:

- Caching in config-check.
- Command line parsing moved to Click.
- pygit2 swapped out for plain git subprocess calls.
- Database support, with SQLAlchemy over sqlite3.
- find-fix deleted, since rhgit check-fixes already did the job.
- py-spy to find out where the time actually went.

Commands came back in a couple of seconds, and the full upstream status check ran in about 12. The main test was simple: run it against a real kernel repository, with millions of commits, and compare the output to what I knew was right. No mocks. The whole thing came in just under 7,000 lines.

The lessons I took from it were to stay engaged while the agents work, to test end to end against real repositories, and to go slow on the projects that matter.

## The Autopsy

In March, with a stack of architecture book summaries in context, we went back and reviewed the old 60,000-line version next to the new one with six agents in three tiers. Same functionality, an eighth of the code. The old one had the 1,202-line container for three command line tools, seven copies of a ConfigurationError class, about 40 percent of its tests doing nothing but checking the dependency wiring, zero tests of anything a user would actually do, and a few tests that couldn't fail, `assert True` included.

The line from that review that stuck with me: "The migration added complexity faster than it removed it."

My own diagnosis, looking back in June, was that I'd tried to teach the agents a process through their prompt files instead of through skills and an actual process. It was the blind leading the blind, and I was one of the blind.

## An Hour to a Few Minutes

From November on, the agents took more of the work and I stepped back to reviewing. The first big piece was the database sync, which took about an hour in Python. It got rewritten in Rust as rhk-sync, my first Rust in that codebase, and the hour dropped to a few minutes.

<!-- TODO(Jerry): The journal from June 10 has about 8 minutes on the laptop and under 3 on the desktop. Your notes say about 4 minutes, in May. Pick the figure and month you want here. -->

Because the Python tools still read what the Rust sync wrote, the two had to agree on the schema, so cross-language schema compatibility tests went in with it. By June the project was about 18,000 lines of Python and 2,600 of Rust.

## Two Weeks and an Oracle

In late August we ported the rest from Python to Rust. The safety net was a conformance suite: run both implementations, compare what they print, and treat the Python as the oracle.

The first port, check-commit, went in one session and 13 commits. The conformance suite was green on the first run, and 53 of 55 pairs from real data matched. Most of the interesting catches came before any code was written. A plan review before the work was handed out found claims in the brief that weren't true, which became the rule we wrote down a few days later: briefs are the highest-leverage place to be wrong.

A few other things turned up along the way:

- A test run filtered with `--exact` and bare test names ran zero tests and exited 0. Green, and vacuous.
- A reviewer asserted the input was always ASCII without checking. The implementer found the panic on a non-breaking space.
- The merge got blocked by a permission check, and Claude handed it to me rather than finding a way around it.

The rhgit command line was all Rust by August 26, and config-check followed the next day with a byte-for-byte conformance oracle. Then we checked the definition of done, and it turned out the port wasn't done. All 25 child issues were closed, but the project still sent commands to Python, the conformance suite still tested Python by default, and the test harness imported the Python implementation. Delete the Python source and you'd delete the oracle. No Rust test touched the golden database, and the 53-of-55 comparison had never been committed.

I made two calls there. The Rust side doesn't owe byte-exact parity with the Python, and it gets its own golden database tier. The port merges finished in the first week of September, under two weeks from the start.

It still wasn't perfect. In October a bug from the Python days turned up, having survived the port, and two mutants survived a suite of 1,560 tests. The same week, a summary from the lead agent claimed more than the evidence showed, and the note we took from it was: "The lead is most exposed when writing the synthesis."

## The TUI

The Rust port also brought a terminal UI. The first version went from a 12-task plan to merged in one go, and I looked at it within the hour. My screenshot was the acceptance test: five issues, and a second round of fixes in the same session. The lesson from that one was that the evidence is the artifact, not the summary of it.

<!-- TODO(Jerry): Your notes name the releases you've used the TUI for. I left the release names out. Add them only if they are public. -->
I've been using the TUI for my release work since.

## Review-Merge

In November we started on review-merge: a per-commit review of a branch that hasn't merged yet, TUI first. I use it two ways, to review someone's merge request and to check my own branch before I push. It went in slices. The first landed on November 13. The next checked the commit messages, things like the Signed-off-by and the upstream commit reference. Then a diff of each commit against its upstream original, tried out on a 287-commit branch, and then a check for fixes that were missing.

Two of those slices were done by OpenCode agents, not Claude, and reviews came from more than one model too. Not every review finding was right. One of them was settled by counting NUL bytes.

My favorite trick from those sessions: to let an agent check a TUI change, render the TUI in a detached tmux pane, 200 by 340, and let it look. Next to review-merge is a side-by-side view of a backport against its upstream commit, also TUI first, with a command line version later.

## The Little Tools

Around April most of my work-focused agent sessions moved to the work laptop, so the record for these is thinner. They're small, and they get used.

- **jig** takes YAML definitions of platforms, modes, and tests, and turns them into a Beaker job file.
- **jira-tools** pulls the information on the Jira issues I handle.
- **pcitopo** is a Go tool that takes a snapshot of a machine's PCI topology and draws it, resource address windows included. It renders a graph, an address map, a list of findings, and a single-file HTML page. The look came from Claude Design, following Tufte's principles.

<!-- TODO(Jerry): Anything to add on jig or jira-tools, like when they came about or what changed for you once you had them? -->

## Reading the Wreckage

When a kernel crashes it can leave behind a vmcore, a dump of memory from the moment things went wrong. Working out what happened from one is slow detective work, lining up one clue against the next.

Back in September 2025, in the persona days, there was a kernel-crash-analyst agent. We got its prompt down from 285 lines to 182 and moved the emergency triage steps to the top. In March I started looking at letting Claude drive the `crash` utility itself through a terminal, instead of me pasting output back and forth.

In April the question was whether this should be one agent or several. Cognition's "Don't Build Multi-Agents" argues that every handoff loses context. For crash forensics I think that's the right trade: each kernel subsystem expert needs its attention pointed at different things in the same dump. The shape we landed on is an initial diagnosis, with me as the domain expert checking it, and reports that cite the evidence for each claim.

In July we surveyed what already existed before designing anything. There were public MCP servers wrapping drgn and crash, but no frontend for drgn of any kind. The idea on record is a workbench, "like Pernosco's notebook fused with incident.io's investigation ledger, for vmcores," with drgn as the probe and Claude Code as the driver. The design review found a hard limit: putting an MCP server in the middle caps how much output comes back, so the plan is to drive drgn directly. One rule went in on day one, too. At home I only use vmcores I generated myself. Real ones stay on the work machine.

The workbench itself hasn't been designed yet. It's waiting on a few decisions from me first.

<!-- TODO(Jerry): Do you want to say where the vmcore triage stands at work now, and should the post name or link the public drgn MCP server and its author? -->

## Who Signs the Commit

The last thing from the day job isn't a tool. It's a policy. AI commit attributions are no longer wanted in the kernel. The human is responsible for the submission, and the model is a tool. Other projects may still want them.

<!-- TODO(Jerry): Do you want to name or link the kernel guidance here, and say anything about how you handle attribution in your own repos? -->

That matches how the work feels to me now. I make the calls and I answer for what goes out. The agents do a lot of the typing, and a lot of the checking, and some of the catching. They don't sign.

## Next Time, on Code Assisted

<!-- TODO(Jerry): This assumes the orbweaver post comes next. -->
Back to the worlds. Plate tectonics showed up in orbweaver on March 14, the level-of-detail system went away the next day, and by the end of the month there was a file format and a viewer.

{% chat %}
Claude: The port is done.
Me: Is the Python still the oracle?
Claude: ...The port is almost done.
@code-reviewer: I'd like to see the screenshot.
{% endchat %}
