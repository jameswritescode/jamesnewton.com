defmodule Newton.MarkdownTest do
  use ExUnit.Case, async: true
  alias Newton.Markdown

  test "to_html renders GFM tables" do
    md = "| A | B |\n|---|---|\n| 1 | 2 |"
    html = Markdown.to_html(md)
    assert html =~ "<table>"
    assert html =~ "<td>1</td>"
  end

  for {language, code} <- [
        {"bash", "if true; then echo hi; fi"},
        {"c", "return 0;"},
        {"css", "a { color: red; }"},
        {"elixir", "defmodule Foo do\nend"},
        {"html", "<p class=\"x\">hi</p>"},
        {"javascript", "const a = 1"},
        {"json", "{\"a\": 1}"},
        {"ruby", "def foo; end"},
        {"typescript", "const a: number = 1"},
        {"vim", "set number"}
      ] do
    test "to_html highlights #{language} syntax" do
      html = Markdown.to_html("```#{unquote(language)}\n#{unquote(code)}\n```")

      highlighted_tokens =
        html |> LazyHTML.from_fragment() |> LazyHTML.query("pre code .l-line span[class]")

      refute Enum.empty?(highlighted_tokens)
    end
  end

  test "to_html escapes raw HTML by default (unsafe disabled)" do
    html = Markdown.to_html("<script>alert(1)</script>")
    refute html =~ "<script>"
  end

  test "excerpt takes the first paragraph as plain text, truncated" do
    md = "First paragraph with **bold** text that goes on.\n\nSecond paragraph."
    excerpt = Markdown.excerpt(md)
    assert excerpt =~ "First paragraph with bold text"
    refute excerpt =~ "**"
    refute excerpt =~ "Second paragraph"
  end

  test "excerpt strips reference-style links to their text" do
    md = """
    Moved to join the team at [Code School][1] and wear [pants][2].

    [1]: https://example.com
    [2]: https://example.com/pants
    """

    excerpt = Markdown.excerpt(md)
    assert excerpt == "Moved to join the team at Code School and wear pants."
    refute excerpt =~ "["
    refute excerpt =~ "]"
  end

  test "excerpt drops footnote reference markers" do
    md = """
    The retry pattern has three forms.[^retry] It depends on the failure mode.

    [^retry]: Immediate, fixed-delay, and exponential backoff.
    """

    excerpt = Markdown.excerpt(md)
    assert excerpt == "The retry pattern has three forms. It depends on the failure mode."
    refute excerpt =~ "[^"
  end

  test "excerpt strips inline links and code to plain text" do
    md = "A `code` bit and a [link](https://x.com)."
    assert Markdown.excerpt(md) == "A code bit and a link."
  end

  test "excerpt truncates very long first paragraphs with an ellipsis" do
    long = String.duplicate("word ", 80)
    excerpt = Markdown.excerpt(long)
    assert String.length(excerpt) <= 205
    assert String.ends_with?(excerpt, "…")
  end

  test "excerpt handles non-ASCII first paragraphs without crashing" do
    md = String.duplicate("café — résumé naïve ", 30)
    excerpt = Markdown.excerpt(md)
    assert String.valid?(excerpt)
    assert String.ends_with?(excerpt, "…")
    assert String.length(excerpt) <= 205
  end

  test "reading_time returns whole minutes, minimum 1" do
    assert Markdown.reading_time("just a few words") == 1
    assert Markdown.reading_time(String.duplicate("word ", 400)) == 2
  end
end
