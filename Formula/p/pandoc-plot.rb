class PandocPlot < Formula
  desc "Render and include figures in Pandoc documents using many plotting toolkits"
  homepage "https://laurentrdc.github.io/pandoc-plot/"
  url "https://hackage.haskell.org/package/pandoc-plot-1.9.3/pandoc-plot-1.9.3.tar.gz"
  sha256 "45f20ffbf7a093d268c1f714816b9fe515e08a9ad24efa3305757ab810f1b368"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "8645ebfc4e836cd2a9963cfa486e21017732f0b3503391cadd6f5390afb4dd1c"
    sha256 cellar: :any, arm64_golden_gate: "6d8fd706ab369f76fb0f7f30b34d76f909cbc4c203bffd86638ba0ed89bad4fd"
    sha256 cellar: :any, arm64_tahoe:       "822332ce5c8dee8dd0f5ce3d50e34e5f5edefcd6bf63a2423ce9009f22e5c81e"
    sha256 cellar: :any, arm64_sequoia:     "da15ec5931d0aaf5575344fabb24f0c063bbf5917a4694b23e53a7f2a3fdffd0"
    sha256 cellar: :any, arm64_linux:       "e8448f1c756e2ca3cbe826255a2fbabe6247d85ca1252957a40e62dfe698974b"
    sha256 cellar: :any, x86_64_linux:      "c9f862f44caaf26593f85adbaeb36ea718258bd55e3227be50508f9b91a96053"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "graphviz" => :test

  depends_on "gmp"
  depends_on "libyaml"
  depends_on "pandoc"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cabal", "v2-configure", "--constraint=libyaml +system-libyaml"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    input_markdown_1 = <<~MARKDOWN
      # pandoc-plot demo

      ```{.graphviz}
      digraph {
        pandoc -> plot
      }
      ```
    MARKDOWN

    input_markdown_2 = <<~MARKDOWN
      # repeat the same thing

      ```{.graphviz}
      digraph {
        pandoc -> plot
      }
      ```
    MARKDOWN

    output_html_1 = pipe_output("pandoc --filter #{bin}/pandoc-plot -f markdown -t html5", input_markdown_1)
    output_html_2 = pipe_output("pandoc --filter #{bin}/pandoc-plot -f markdown -t html5", input_markdown_2)
    filename = output_html_1.match(%r{(plots/[\da-z]+\.png)}i)

    expected_html_2 = <<~HTML
      <h1 id="repeat-the-same-thing">repeat the same thing</h1>
      <img src="#{filename}" />
    HTML

    assert_equal expected_html_2, output_html_2
  end
end
