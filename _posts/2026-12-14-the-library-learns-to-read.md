---
layout: post
title: 'The Library Learns to Read'
date: 2026-12-14 09:00:00 -0700
categories: [Agents, Year in Review]
tags: [ai-development, year-in-review, alexandria, adler, pgvector, hybrid-search, docling, pdf-extraction]
---

*A bookshelf that goes on forever, most of it unread. A terminal in front of it is answering a question about generators with a list of chapter headings*

{% chat %}
Me: Find me something on generators.
Claude: Top result: "Iteration Generators Closures Decorators."
Me: That's four words.
Claude: All four of them relevant.
@code-reviewer: Technically correct. The best kind of wrong.
{% endchat %}

[Last time]({% post_url 2026-12-13-worlds-take-two %}) was the worlds. This time it's the library. Alexandria has been in the background of this series from the start: in [the first post of this series]({% post_url 2026-12-05-previously-on-code-assisted %}) it was the library of technical books that Mnemosyne grew into a memory layer for, and in [the winter post]({% post_url 2026-12-05-the-winter-break %}) Adler started as an idea that would sit on top of it. This year it learned to read the books it holds, which turned out to be much harder than storing them.

It goes back to a chat with Opus in Claude Code, probably in late July 2025, the day we wrote [paper-organize]({% post_url 2025-07-31-first-week-ai-assisted-development %}). I asked for some books related to the work we were doing, and I already owned about half of them. If the books were already on my shelf, a model ought to be able to point me at them. Alexandria started a couple of weeks later.

## Where We Left It

Alexandria started on August 10, 2025, reading book metadata out of my Calibre database, and had an MCP server two days later. Like everything else that summer it grew too fast, and on October 5 it got a lean rebuild from 236 files down to 15. Then came PDF support, collections, and a way to describe each book in a YAML manifest with a schema per collection.

The manifests were the problem. PDFs often carry no usable title or author, so the fix was to write them down by hand before a book could go in. That's fine for ten books. It isn't fine for a collection of several hundred. In December I spent a few days on extracting structure from PDFs, and then the winter started and Alexandria sat untouched from December 11 to March 8.

## The Manifest Was a Workaround

When it came back in March, the first real decision was in the journal on March 17: "Drop the manifest YAML as a requirement for book ingestion. It was a workaround for PDF metadata quality problems, not an architectural requirement." A book is a file and an ID. Everything else, the title, the authors, the tags, is enrichment, and a missing title shouldn't keep a book out of the library.

The next day `alexandria scan` went in: point it at a directory and it ingests whatever is there, asking a local model for the title and authors when the PDF doesn't say. The rest of March was the unglamorous work of making that hold up on a real shelf. The journal's verdict on March 27 is one I agree with: "the moment we got `list_books` returning 302 books with proper titles was the real validation, not the test suite passing."

By March 29 the journal counts more than 408 books ingested, out of a collection of 589, and more than 109,000 chunks to search.

## Do We Need to Build This?

The other thing that came out of March was an embarrassing question. Alexandria stored its vectors in ChromaDB. I already ran PostgreSQL, which has pgvector. Why did we have two databases?

The journal entry from March 29 lists it as the first of three not-invented-here mistakes from our early work: "ChromaDB chosen without checking if pgvector (already in PostgreSQL) sufficed." The fix it proposes is a habit, not a library: stop "jumping to 'what should we build?' before asking 'do we need to build?'" The next day turned up a bug, too. The code said its scores were cosine similarity. ChromaDB was returning L2 distance, so the scores ran from 1 to -3 instead of 0 to 1.

The migration itself, on April 5, took one session and 13 commits, and ChromaDB went out of the picture entirely. The vector store went from about 815 lines to 293, and the test count went up. A book is now a few rows in a table I can query with SQL, and a collection is a column, not a separate store.

## The Eval That Couldn't Fail

With the library in Postgres, the next idea was hybrid search: combine the vector search with old-fashioned keyword search, because short queries kept getting answered by header chunks that happened to contain the words. The design went in on April 14, and two days later we ran an evaluation against the Python collection, 60 books and 16,348 chunks.

The result was a wash. Hybrid scored 0.791, vector scored 0.795. One of the plan's success criteria technically passed anyway. Then I asked the question that the journal wrote down: "what exactly are we trying to prove with this task?"

The answer was uncomfortable. The test set didn't contain the failure hybrid search was built to fix, short keyword queries losing to header chunks. We'd built a test that couldn't fail, so it couldn't tell us anything either. I called it inconclusive, and the journal kept the rule: any eval should include queries that reproduce the failure the feature was built to fix.

So we wrote those queries, and the next fix, leaving the one-line book summary chunks out of the results, failed all six of them. The top results were a bibliography, index entries, front matter, and a list of four headings: "Iteration Generators Closures Decorators." The real gap was that keyword plus vector search can tell you a passage mentions something, but not whether it answers the question. The textbook fix for that is a reranker, a small model that reads each candidate against the query. The agents found a pipeline for exactly this in qmd, a local search tool for markdown files, and in late April they ported its pattern onto Postgres.

Honesty note: the journal points out that no verdict was ever written for the reranker. Plain vector search is still the default, and hybrid is a setting.

## Adler

In July Alexandria had its biggest month by far: 596 commits. Adler started it, and tables took over the second half.

Adler is the reading companion from the winter, named after Mortimer Adler and *How to Read a Book*. It started in a chat with a GPT model, in January or February, about reading in general. I asked whether any readers tried to put Adler's ideas into practice, and we talked about what one might look like, and whether it should be a sidecar to Alexandria or its own thing. It ended up living in Alexandria's repository, with a web reader of its own. His second level of reading is inspectional reading: before you read a book properly, you skim it to learn how it's built and where the important parts are. Adler does that pass for me. A local model reads the book chapter by chapter, summarizes each one, classifies it as foundational, transitional or pivotal, and notes which chapters build on which. Then a ranking pass over the whole book decides which chapters really are pivotal.

One rule from the start, in the plan as a hard constraint: the inference for book content stays local. The library never leaves the machine. Everything Adler does runs on models I host myself.

The first surprise was the input. The plan, written on July 5, notes that only 31 of 481 books had chapter rows at all. Much of the first week's synthesis work was teaching it what a chapter is, grouping a book's sections into the logical chapters a reader would recognize, and five revisions of the prompt.

<!-- TODO(Jerry): check the three quotes attributed to you in this post ("what exactly are we trying to prove", "why do we keep running tests without the pipeline wired?", "I can't tell if we're converging"): they come from the agents' journal entries, not your own notes. -->
Then Adler got a face. Between July 11 and 12 a web reader went in, built from mockups Claude Design drew: a catalog of the library, a live progress page while a book is being analyzed, and for each book an Orientation page, a Chapter map, and a Reading view with notes in the margin beside each passage. In September it gained a notebook, my own notes tied to the passages they're about, and in the same month it was made to work with touch, so I can read on the iPad.
<!-- TODO(Jerry): images would help here. A screenshot of the Orientation page or the Chapter map for a book you've read, and the Reading view with the margin notes. -->

## The Table Detour

The other half of July went into tables, and it's the part I'd do differently.

Technical books and game books are full of tables, and the PDF extractor we had, built on PyMuPDF, mangled them. It could find a table and then glue the words in a cell together, so "Give each use case" came out as "giveeachusecase." So we built table recovery on top of it, a layer at a time: candidate tables, checks on the candidates, rebuilding cells from word positions, a vision model to transcribe the tables nothing else could read. The commit log for the middle of July reads like a parts list.

Two moments from that stretch stick with me. One was finding out that a gate meant to protect the pipeline was being tested without the pipeline wired up. I asked, as the journal has it, "why do we keep running tests without the pipeline wired?" The other was a watermark that the text checks kept stumbling over, which turned out to be my own name, stamped on every page by the store I'd bought the PDF from. By July 23 the journal says I was circling "have we overcomplicated this" from three directions, and that what I actually said was "I can't tell if we're converging."

We weren't. The next step was a bakeoff against docling, IBM's open-source document converter, on a frozen set of books. It ran for three weeks and started going in circles too. On August 15 I ended it. The harness had been running docling on Tesseract for OCR, not the way docling is set up to run, so the comparison we kept refining was never measuring what it claimed to. The ruling was to switch to docling, set it up the way it's meant to be run, and only then find out what actually needed fixing.

It was the default the next day. A 413-page book took about 13 minutes. A test over 35 PDFs and 15,305 pages in early September found plenty still wrong, most of all chapters: 19 of the 33 books came out as one long front-matter chapter. But those were problems in one place, not in a tower of patches. On September 7 the PyMuPDF route was deleted. One commit took out 36,296 lines, among them an 8,668-line extraction script and nearly 15,000 lines of table tests.

## Looking at the Page

The fix for the guessing came in November, and it's the same lesson as the maps.

On November 7 we built an extraction inspector: open a PDF page in the browser, draw every passage Alexandria stored on top of it as a box, and click a box to see what was stored. The reference design was Manuel Odendahl's OCR workbench, another of his interactive environments where you look at a problem with a model instead of reading reports about it. It went from brainstorm to merged in one session.

It found a bug on its first real book. A passage whose text started on page 58 was recorded as starting on page 59. Then it found a bigger one: on 16 of the 27 PDF books, every stored box was in the wrong place, because the pages had a crop margin the coordinates didn't account for. None of the tests had noticed. The journal's line about it: "A new instrument pays for itself immediately."

The inspector also showed why some books had silly chapters. Traveller5 had come out with chapters named after the labels on its charts. The PyMuPDF route had a step that read a book's printed table of contents, and it went out with that route in September. It came back on November 12, and Traveller5 has real chapters again.

## What the Year Taught Me

Alexandria's year had the same shape twice. In April we built an evaluation that couldn't fail, and in July we built table recovery we couldn't judge. Both times the work was careful, the tests were green, and I couldn't tell whether we were getting anywhere. Both times the fix was to stop and ask what we were actually measuring.

The first lesson is the one from March: ask "do we need to build this?" before "what should we build?" ChromaDB and the table recovery were both answered by something that already existed.

The second is the one the orbweaver post ended on, from the other side. With worlds, the map is the test. With books, the page is. A summary that says the extraction is fine is worth less than a box drawn on the page in the wrong place, and the most useful thing we built this year wasn't a feature. It was a way to look.

## Next Time, on Code Assisted

How we work now. The director with a team of amnesiacs from last year is gone, and what replaced it is closer to an actual collaboration, with a process I can mostly describe.

{% chat %}
Claude: Next post's about the process.
Me: Do you have a process?
Claude: We have several. Some of them have tests.
Me: Did you look at the page?
@code-reviewer: He's going to want the inspector open.
{% endchat %}
