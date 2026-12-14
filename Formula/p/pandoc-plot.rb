class PandocPlot < Formula
  desc "Render and include figures in Pandoc documents using many plotting toolkits"
  homepage "https://laurentrdc.github.io/pandoc-plot/"
  url "https://hackage.haskell.org/package/pandoc-plot-1.9.2/pandoc-plot-1.9.2.tar.gz"
  sha256 "3e94528e2fd42029054addaea25ff09ee55b78b4f1b0e610ede6f04eb859aead"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 2
    manifest_sha256 "b466822e53713ab462bde6d75658c6fba417b6934d93858e70eed4ccd073b69b"
    sha256 cellar: :any, arm64_golden_gate: "9a53d9c205d76705f6d131af146fad195389ee73bc998ef3cdb7022c9d990e2c"
    sha256 cellar: :any, arm64_tahoe:       "c92340ba0ca97a6ed8c389d42faa13452250de3d61725c78bd52331bd358e0f9"
    sha256 cellar: :any, arm64_sequoia:     "85cfcac7074546f2111cdf9773d338015bfbe621c94dd0a227142f208be02734"
    sha256 cellar: :any, arm64_linux:       "f1d87810e7a194267652ea7b0c4b0204dc42db772602d880d65a91bcc75d467d"
    sha256 cellar: :any, x86_64_linux:      "e31f1e9df5838e67dd027ebdca96e2153b18d2d56b22cea98348e97429651607"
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
