---
layout: post
title: 'Worlds, Take Two'
date: 2026-12-13 13:00:00 -0700
categories: [Agents, Year in Review]
tags: [ai-development, year-in-review, orbweaver, hexweave, world-forge, plate-tectonics, climate, procedural-generation]
---

*A hex map fills the screen, mostly blue, with a long brown continent down the middle. Somewhere near the equator, a band of desert that has no business being there*

{% chat %}
Me: Something seems wrong.
Claude: The gates are green.
Me: There's a desert on the equator.
Claude: ...There's a desert on the equator.
@code-reviewer: To be fair, the gates didn't ask about the equator.
{% endchat %}
<!-- TODO(Jerry): post 4 must be on main before this one, or this post_url breaks the build. -->

[Last time]({% post_url 2026-12-13-tools-for-the-day-job %}) was the day job. This time it's the worlds. Back in the first post of this series I said the water-world sim had a descendant that started out with a goal. That's orbweaver, and it's where most of the commits of the last year went: close to 7,000 of them in orbweaver-rs alone.

## Where We Left It

The goal, written down before any code, was hex maps of plausible worlds that you could actually run a tabletop game on. The Rust port started on November 24, 2025, and by the time I stopped on December 23 it had a generator pipeline, rainfall from a Hadley cell model, rivers with Strahler orders, biomes along the rivers, and a level-of-detail system that cut the world into chunks at several resolutions.

![Hexmap Viewer, November 2025](/assets/img/posts/2026-12-13/hexmap-viewer-2025-11-03.jpeg)
_The hexmap viewer on November 3, 2025, three weeks before the Rust port started, at about 90 km (56 miles) a hex._

Then it sat. One commit in January and February, a fix to how river sources check rainfall.

![Rivers and lakes, February 2026](/assets/img/posts/2026-12-13/rivers-and-lakes-2026-02-22.jpeg)
_The Rust version's viewer on February 22, 2026, at about 38.6 km a hex (LOD1). A river runs through desert that gets 23 mm of rain a year. That evening's one commit stopped rivers from starting in desert. The blue dots are lakes, drawn as points since December._

## Three Ideas and a Deletion

Over the winter I'd had a few long chats about orbweaver on the web, about plate tectonics and rainfall on a hex map. In March we boiled them down into a short file of the three ideas worth building:

- Plate tectonics to seed the heights, after Red Blob Games' method. One shot, no physics, no time-stepping. Remember that part.
- When a river dead-ends inland, find it a path to the sea or to a bigger river.
- Move moisture across the map in sweeps from several directions, instead of the special cases the old rainfall code had piled up.

The plates went in on March 14: spec, plan and code, all in one day. The journal entry from the night before has the insight that made it cheap: the plates only matter at generation time, so they could replace the continental noise layer without anything downstream noticing.

The next day the level-of-detail system went away. It had been part of the design since the Python days. In the Rust port it had four levels, each hex twice as wide as the one below it: six miles at the finest, then 12, 24, and 48 miles (about 77 km) for the whole world. Only the coarsest level ran the full climate. The finer ones filled in from it, so rainfall and biomes didn't agree from one level to the next. Every feature had to work at every level, and plates are global while the chunks weren't. So we went to a single scale, to take the scaling out of the list of things that could be causing problems. One resolution, one world. The commits from March 15 read like a demolition log: remove LOD from the data model, from the generators, from the command line, from the viewer.

![River graph nodes, November 2025](/assets/img/posts/2026-12-13/river-nodes-2025-11.jpeg)
_Late November 2025, in the Python version's viewer: the river graph's nodes drawn on the map to debug it. This level, LOD3, was about 22.6 km a hex._

Then the map started to look like something you'd play on. On March 21 it learned landforms and terrain types, the sort a tabletop game uses: hills, mountains, swamp, moor, jungle. On March 23 the viewer drew sprites on the hexes, placeholders at first. The real tiles are mine, drawn in Adobe Fresco on the iPad and exported as PNGs.

On March 26 came the file format, `.ohex`, a compact hex map in one file, and a viewer for it. That turned out to be the most important thing that month, because it meant other programs could read a world. Hexwalker, the hex-crawl app from the San Diego post, had started three weeks earlier, and `.ohex` is the cartridge it loads.

The single scale is six-mile hexes, which had been the target from the beginning. The bigger hexes had their own problems, too: rivers routed on them were too coarse to mean anything, and came out bigger than the Amazon. We've talked about zooming out again by adding the six-mile hexes up into bigger ones, but we haven't tried it yet.

![Rivers and lakes in the .ohex viewer, April 2026](/assets/img/posts/2026-12-13/rivers-and-lakes-2026-04-27.jpeg)
_April 27, 2026: still debugging rivers and lakes, now in the `.ohex` viewer with the hand-drawn tiles, on a test world smaller than Earth at about 10 km a hex. An Earth-sized world at that scale took a few minutes to generate._

## The Busiest Month

May was orbweaver's biggest month until November: 1,073 commits. The headline change was the biomes. On May 18 a Holdridge classifier went in to replace the Whittaker diagram, which had shortcomings we kept working around, and a week later Whittaker was gone. The rest of the month was a spec for cropping a window out of a map, image export, and a redesign of how water drains.

![A test world in May 2026](/assets/img/posts/2026-12-13/moisture-test-world-2026-05-17.jpeg)
_May 17, 2026, in the middle of a month of work on how far rain reaches inland. The test world is smaller than Earth, at about 10 km a hex._

## A Coastline I Threw Away

In June the plates got serious. The terrain moved to a landscape erosion model we called Foundation: the plates push the land up, and water and slopes wear it down. It became the default in early June. Island arcs came on June 14, then rock types.

![Foundation erosion output in Hexwalker, June 2026](/assets/img/posts/2026-12-13/erosion-2026-06-19.jpeg)
_June 19, 2026: a world from the Foundation erosion model, opened in Hexwalker. Kar'eld is a city placed by hand._

June also had the first try at smooth coastlines, and it failed. Pushing a line along the hex edges made the land bleed into ocean hexes, and the attempt left gaps, kinks and odd little isthmuses. I reset main to before it and moved the work to a branch.

The second design had a bug that no one would have found by thinking about it. On a map that wraps around, a band of land that goes all the way round has two shore lines and no inside. Fill it from those lines and the whole continent comes out as ocean. Claude found that by rendering real output and looking at the pixels, which became a habit: build a small test on real data and look, before an eight-task plan goes out.

The other thing from June was a ruling about what orbweaver is for. It provides the world: terrain, water, climate. Where people live and where the iron is goes to the programs that read the map. Hexwalker became a sort of acceptance test, too. "Is this a good world?" is hard to test, but "can the walker get across it?" is easy.

## World Forge

In early July orbweaver got a face. World Forge is a desktop app for shopping for seeds: every knob in a console, a preview, generate, look, try again. Claude Design drew it. The design and the first version went in between the evening of July 2 and early on July 3, and orbweaver 0.1.0 was tagged on July 10. On October 13 we built it for the iPad as well.

![The .ohex viewer's ink glyph theme, July 2026](/assets/img/posts/2026-12-13/ink-glyphs-2026-07-04.jpeg)
_July 4, 2026: trying glyphs in place of sprites. The ink theme went into the `.ohex` viewer the day before; its glyphs are the line-art layers of my Fresco tiles, tinted by the viewer._

![World Forge, July 2026](/assets/img/posts/2026-12-13/world-forge-2026-07-17.jpeg)
_July 17, 2026: one of the first World Forge builds. The preview took 8.8 seconds with the erosion cut short; the full render runs the command in the corner._

In September the hex grid library came out of orbweaver into its own crate, hexweave, so the other projects could use it. Orbweaver 0.2.0 was tagged on September 6, and the next day it read hexweave from its own repository.

## The Climate Fight

Then came the stretch I'd call the hardest of the year. Getting the climate to do what I wanted took most of September and October.

In late September we built a climate model meant to be more physical than the heuristic one, and the first renders came out drier than the model it was replacing. I saw it on the map before there were any numbers. Claude had been ready to present the renders as ordinary results, and the journal entry from that night is honest about it: "the story forms before the check does." Once the causes were measured, I stopped that path.

In early October we tried another route, a "constructed" climate: a monsoon in summer, dry air sinking off certain coasts, the pieces Earth's climate has, built one at a time. I asked whether it was really general or quietly fitted to Earth. The answer: general in form, Earth-fitted in calibration. The constants had been tuned against Earth. The acceptance bars had narrowed from the whole planet to India and northern Australia, then to a box over the Sahara, then to parts of Arabia. On a world we made up, one of those pieces put a third belt of desert along the equator, which is the skit at the top. We stopped that path too.

What came out of it was a rule that's now in the project instructions: Earth is a test oracle, not the target. Earth tells us whether the physics behaves. It doesn't tell us what a good fantasy world looks like.

The rest of October was the map getting pretty. A cover layer for what grows on each hex. Contour lines along the hex edges, on October 12. On October 25, coastlines again, done right this time, from closed loops of shore and smoothed with Chaikin's method, which can't overshoot into a hex the way the old splines did. Then lake shores, the shelf edge and sea ice. With the shore solved, the same Chaikin smoothing went to the rivers on October 26 and to the contours on October 27, in either style: fine hachure, or Tanaka's, lit on one side and shaded on the other. Version 0.3.0 was tagged on October 28.

![The smooth coastline in the .ohex viewer, October 2026](/assets/img/posts/2026-12-13/coastline-2026-10-25.jpeg)
_October 25, 2026, half an hour after the Coast checkbox went into the `.ohex` viewer: the smoothed shore drawn over the hex water, with hachure contours on the land._

![Smooth hachure contours in the .ohex viewer, October 28, 2026](/assets/img/posts/2026-12-13/regular-contours-2026-10-28.jpeg)
_October 28, 2026: the smooth contours from the day before, in the fine hachure style._

![Smooth Tanaka contours in the .ohex viewer, October 28, 2026](/assets/img/posts/2026-12-13/tanaka-contours-2026-10-28.jpeg)
_The same world thirteen minutes later, with the contours in Tanaka's style: lit on one side of the ridge and shaded on the other._

## The Globe

November was the month orbweaver became a planet. Until then every world was a rectangle that wrapped east to west, and the poles were wrong in the way every flat map is wrong.

The design session on November 10 turned on a question that had nothing to do with grids: what do you do with a world once it's made? The answer was that the flat `.ohex` file stays the product, so hexwalker and the rest keep working. Claude's first plan was to resample the sphere into rectangles so the old viewer could draw them unchanged. Claude had worked out that a third of the cells near the equator would never be shown, and listed it as a caveat. It took me three messages to turn it down:

{% chat %}
Me: W = 2H was never a requirement.
Me: Shouldn't a whole flat map be the Traveller projection?
Me: It won't make sense if the flat map isn't an accurate representation of what they were looking at.
Claude: The numbers were the evidence. I filed them as a footnote.
{% endchat %}

So the flat map is the sphere unfolded into a net, like the old Traveller world maps, and a region is a window of hexes walked out from a point. The journal took the lesson: when a number says the output misrepresents the thing, that's a design finding, not a footnote.

Then the rest of the pipeline moved onto the sphere, a stage at a time: climate, water, rivers and lakes, biomes, landforms, rock types. On November 16 the viewer learned to draw the net as a globe you can spin. On November 17 a plate engine came in that steps the plates through time, with rifts and collisions and island chains. That's the opposite of the one-shot, no-physics plan from March, and it took eight months to need it.

![A whole-planet net in the viewer's globe view, November 17, 2026](/assets/img/posts/2026-12-13/icosahedral-globe-2026-11-17.jpeg)
_November 17, 2026: a whole planet on the icosahedral grid, opened in the viewer's globe view a day after it arrived. The work on that grid started on November 10._

The engine came from a workbench. The idea comes from what Manuel Odendahl has been playing with: an interactive environment where you explore a problem together with a model. The plate workbench started out as a Claude artifact, and the engine was ported from there into orbweaver.

![Plate Drift Workbench](/assets/img/posts/2026-12-13/plate-drift-workbench.png)
_The plate drift workbench: a coarse plate simulation at 2 million years a step, here 250 million years in on seed 42._

![Moisture Sweep Workbench](/assets/img/posts/2026-12-13/moisture-sweep-workbench.png)
_The moisture sweep workbench: a toy of how rain reaches inland on an Earth-sized globe, here with made-up continents and the wind drawn as arrows. Its six wind directions match the moisture solve that came to the globe on November 13._

On November 24 the rectangle generator was retired, along with the viewer left over from the level-of-detail days and its chunk server. Hexwalker, World Forge and living-world all moved to the globe, so nobody has to keep two generators in step. Rivers now run along the hex sides as well as through the centres. November came to 1,933 commits, the most of any month in any repo this year.

![The globe view in December 2026](/assets/img/posts/2026-12-13/globe-2026-12.jpeg)
_The globe view as it stands in December 2026: a pointy-top world with Tanaka contours, the ocean drawn in depth bands and the rivers drawn through the hex centres as smoothed, meandering lines. The Rivers menu can draw them along the hex sides instead, and the region tool in the toolbar holds the view to a window of hexes and saves it as a picture._

## What the Year Taught Me

The thing I keep relearning with orbweaver is that the map is the test. The suites are big and the gates are strict, and they still pass worlds that are wrong. The journal has a line I like: "Jerry reads maps first and is usually right about gross failures." That's less about me than about where the errors show up. A desert on the equator is invisible in a table of numbers and obvious in a picture.

So the rule is in the project now. Before anything that touches climate or biomes is reported as ready, render two or three seeds that aren't Earth and look at them.

And the agents' version of the same lesson, from November: render a real artifact before the gate, and look at it for the things that shouldn't be there, not just for the thing you expected.

## Next Time, on Code Assisted

The library. Alexandria had stalled because every book needed its metadata written by hand, and in April it got moving again.
<!-- TODO(Jerry): Is "The Library Learns to Read" next, or do you want "How We Work Now" first? -->

{% chat %}
Claude: The globe is done.
Me: Does it rain on the equator?
Claude: It rains on the equator.
Me: Did you look?
@code-reviewer: He's going to ask for the pictures.
{% endchat %}
