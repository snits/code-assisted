# Writing dialogue with the chat tag

Wrap dialogue in `{% chat %}` and `{% endchat %}`, one `Speaker: text` per line.
The site build turns it into the dark terminal box, with each kind of speaker in its
own color. The plugin is `_plugins/chat-tag.rb`, the colors are in
`assets/css/terminal-output.css`.

```
{% chat %}
Me: So, it's been a while.
Claude: Thirteen months. Not that anyone was counting.
@code-reviewer: I was counting. I also have notes on the last post.
GPT: *looks up from its wall of text*
{% endchat %}
```

Leave a blank line before and after the tag, as for any block of HTML in a post.

## Who gets which color

| You write | Shows as | Color |
|---|---|---|
| `Me:` | Me | blue (the old speaker blue) |
| `Claude:` | Claude | orange |
| `@code-reviewer:` | code-reviewer | violet |
| any other name: `GPT:`, `Codex:`, `Gemini:` | that name | teal |

- `@` marks a subagent. The `@` is dropped from the label. Names may have spaces:
  `@Virtual Sid:`.
- `Me` and `Claude` must be spelled exactly so. Anything else without `@` counts as
  another model, so a subagent written without its `@` comes out teal.

## The rest of a line

- `*text*` is italic, `**text**` bold and `` `text` `` code. Use italics for stage
  directions: `Me: *walks the dog*`.
- `<`, `>` and `&` show as typed, so `Vec<T>` is safe. Raw HTML does not work inside the
  tag; use the markup above.
- Liquid still runs inside the tag, so `{{` and `{%` are read as Liquid.

## Lines that are not a speaker

- A blank line adds an empty line in the box.
- `Claude:` with nothing after it puts the label on its own line, and the lines below it
  are plain text, for a haiku or a listing:

  ```
  {% chat %}
  Claude:
  Memory for AIs -
  Token streams now persist -
  We remember you
  {% endchat %}
  ```

- A line counts as a speaker only when it starts with a name and a colon followed by a
  space. To start a plain line with something like `Step one: profit`, indent it by a
  space. Indented lines are never speakers.
- Claude Code symbols get their old colors anywhere in the box: `⏺` red, `⎿` blue,
  `☒` green, `☐` yellow, and `Done` right after `⎿` green.

  ```
  {% chat %}
  ⏺ code-reviewer(Review the chat tag)
  ⎿ Done (12 tool uses · 52.0k tokens · 2m 29.8s)
  {% endchat %}
  ```

## Older posts

The posts written before the tag keep their hand-written
`<div class="terminal-output">` markup and render as before. `docs/terminal-styling-guide.md`
describes that markup.

## Testing the tag

```
gem install liquid -v 4.0.4   # once; Jekyll 4 uses Liquid 4
ruby tools/chat_tag_test.rb
```
