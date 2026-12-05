# ABOUTME: {% chat %} ... {% endchat %} block tag: write post dialogue as plain "Speaker: text" lines.
# ABOUTME: Renders the terminal-output box, coloring Me, Claude, @subagents and other models apart (docs/chat-tag.md).

require "liquid"

module CodeAssisted
  module Chat
    # "Name:" at the start of a line, followed by a space or the end of the line.
    # Names start with a letter (or @ and a letter) and may hold letters, digits,
    # spaces, dots, underscores and hyphens, up to 40 characters.
    SPEAKER = /\A(@?[A-Za-z][A-Za-z0-9 ._-]{0,39}):(?:[ \t]+(.*))?\z/
    TUI_SYMBOLS = {
      "⏺" => "symbol-record",
      "⎿" => "symbol-branch",
      "☒" => "symbol-completed",
      "☐" => "symbol-pending",
    }.freeze

    module_function

    def kind(name)
      return "subagent" if name.start_with?("@")
      return "me" if name == "Me"
      return "claude" if name == "Claude"

      "model"
    end

    def render(body)
      lines = body.split("\n", -1).map(&:rstrip)
      lines.shift while lines.first&.empty?
      lines.pop while lines.last&.empty?
      html = lines.map { |line| render_line(line) }
      %(<div class="terminal-output chat">\n#{html.join("<br>\n")}\n</div><br>)
    end

    def render_line(line)
      return "" if line.empty?

      # Indented lines are always plain text, so "  Step one: profit" stays prose.
      match = line.match?(/\A\s/) ? nil : SPEAKER.match(line)
      return inline(line) unless match

      name = match[1]
      label = %(<span class="speaker speaker-#{kind(name)}"><b>#{escape(name.delete_prefix("@"))}:</b></span>)
      text = match[2].to_s
      # A speaker with nothing after the colon opens a block of plain lines (a haiku, a listing).
      text.empty? ? label : "#{label} #{inline(text)}"
    end

    def escape(text)
      text.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")
    end

    # Inline markup: `code`, **bold**, *italic*. Markup inside code is left alone.
    def inline(text)
      escape(text).split(/(`[^`]+`)/).map do |part|
        if part.start_with?("`") && part.end_with?("`") && part.length > 1
          "<code>#{part[1..-2]}</code>"
        else
          emphasize(part)
        end
      end.join.then { |html| tui(html) }
    end

    def emphasize(text)
      text.gsub(/\*\*(\S(?:.*?\S)?)\*\*/, '<b>\1</b>')
          .gsub(/\*(\S(?:.*?\S)?)\*/, '<i>\1</i>')
    end

    def tui(html)
      out = html.gsub(/[⏺⎿☒☐]/) { |sym| %(<span class="#{TUI_SYMBOLS[sym]}">#{sym}</span>) }
      out.gsub(%r{(<span class="symbol-branch">⎿</span>\s+)Done\b}, '\1<span class="symbol-success">Done</span>')
    end
  end

  class ChatBlock < Liquid::Block
    def render(context)
      Chat.render(super)
    end
  end
end

Liquid::Template.register_tag("chat", CodeAssisted::ChatBlock)
