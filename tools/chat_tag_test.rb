# ABOUTME: Tests for the {% chat %} Liquid block tag in _plugins/chat-tag.rb.
# ABOUTME: Run with `ruby tools/chat_tag_test.rb`; needs only the liquid gem (4.x, as Jekyll 4 uses) and minitest.

require "minitest/autorun"
require "liquid"
require_relative "../_plugins/chat-tag"

class ChatTagTest < Minitest::Test
  def render(body)
    Liquid::Template.parse("{% chat %}\n#{body}\n{% endchat %}").render!({})
  end

  def test_wraps_dialogue_in_the_terminal_box
    html = render("Me: hi")
    assert html.start_with?(%(<div class="terminal-output chat">\n))
    assert html.end_with?("</div><br>")
  end

  def test_me_line
    assert_includes render("Me: So, it's been a while."),
                    %(<span class="speaker speaker-me"><b>Me:</b></span> So, it's been a while.)
  end

  def test_claude_is_the_main_model
    assert_includes render("Claude: Roll the clips."),
                    %(<span class="speaker speaker-claude"><b>Claude:</b></span> Roll the clips.)
  end

  def test_at_name_is_a_subagent_shown_without_the_at
    html = render("@code-reviewer: I have notes.")
    assert_includes html, %(<span class="speaker speaker-subagent"><b>code-reviewer:</b></span> I have notes.)
    refute_includes html, "@"
  end

  def test_subagent_names_may_have_spaces
    assert_includes render("@Virtual Sid: One more turn."),
                    %(<span class="speaker speaker-subagent"><b>Virtual Sid:</b></span> One more turn.)
  end

  def test_any_other_name_is_another_model
    %w[GPT Codex Gemini].each do |name|
      assert_includes render("#{name}: hello"),
                      %(<span class="speaker speaker-model"><b>#{name}:</b></span> hello)
    end
  end

  def test_lines_break_between_but_not_after_the_last
    html = render("Me: one\nClaude: two")
    assert_includes html, "one<br>\n<span"
    assert_includes html, "two\n</div>"
  end

  def test_blank_line_is_a_spacer
    assert_includes render("Me: one\n\nClaude: two"), "one<br>\n<br>\n<span"
  end

  def test_speaker_with_no_text_starts_a_block_of_plain_lines
    html = render("Claude:\nMemory for AIs -\nWe remember you")
    assert_includes html, %(<b>Claude:</b></span><br>\nMemory for AIs -<br>\nWe remember you\n)
  end

  def test_indented_line_is_plain_even_with_a_colon
    html = render("Claude: here is the plan\n  Step one: profit")
    assert_includes html, "<br>\n  Step one: profit\n"
    refute_includes html, "<b>Step one:</b>"
  end

  def test_escapes_html
    html = render("Claude: use Vec<T> & <script>")
    assert_includes html, "Vec&lt;T&gt; &amp; &lt;script&gt;"
    refute_includes html, "<script>"
  end

  def test_inline_markdown
    html = render("Me: *walks the dog* and **shouts** `cargo test`")
    assert_includes html, "<i>walks the dog</i> and <b>shouts</b> <code>cargo test</code>"
  end

  def test_markup_inside_code_is_left_alone
    assert_includes render("Me: `a*b*c`"), "<code>a*b*c</code>"
  end

  def test_lone_asterisk_is_kept
    assert_includes render("Me: 2 * 3 = 6"), "2 * 3 = 6"
  end

  def test_tui_symbols_get_their_colors
    html = render("⏺ Task(review)\n⎿ Done (3 tool uses)\n☒ written\n☐ tested")
    assert_includes html, %(<span class="symbol-record">⏺</span> Task(review))
    assert_includes html, %(<span class="symbol-branch">⎿</span> <span class="symbol-success">Done</span> (3 tool uses))
    assert_includes html, %(<span class="symbol-completed">☒</span> written)
    assert_includes html, %(<span class="symbol-pending">☐</span> tested)
  end

  def test_tui_symbol_after_indent_keeps_indent
    assert_includes render("⎿ ☒ first\n   ☐ second"),
                    %(   <span class="symbol-pending">☐</span> second)
  end

  def test_leading_and_trailing_blank_lines_are_dropped
    html = render("\n\nMe: hi\n\n")
    assert_equal %(<div class="terminal-output chat">\n<span class="speaker speaker-me"><b>Me:</b></span> hi\n</div><br>), html
  end

  def test_url_with_colon_is_not_a_speaker
    refute_includes render("See https://example.com"), "<b>"
  end

  def test_liquid_inside_is_rendered
    html = Liquid::Template.parse("{% chat %}\nMe: {{ who }}\n{% endchat %}").render!("who" => "Claude")
    assert_includes html, "</span> Claude"
  end
end
