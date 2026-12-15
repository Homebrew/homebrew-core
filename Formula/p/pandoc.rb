class Pandoc < Formula
  desc "Swiss-army knife of markup format conversion"
  homepage "https://pandoc.org/"
  url "https://github.com/jgm/pandoc/archive/refs/tags/3.14.tar.gz"
  sha256 "e4c4292642531b94793c2f5dea38f3b8d5424b2d048818a4d047f8b8320b999a"
  license "GPL-2.0-or-later"
  compatibility_version 10
  head "https://github.com/jgm/pandoc.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "d11c80c8347948c330e665b3c58c65e0f7ed9c87ef155059d081bbd74f413ade"
    sha256 cellar: :any, arm64_golden_gate: "dd525712bb5fe0f15e52333429d3867332e44a42c3267208ca616f56600d44ba"
    sha256 cellar: :any, arm64_tahoe:       "c5195af2764e9e8d22536274d2f5cbe2b644628f3c0797357db155afb015bda2"
    sha256 cellar: :any, arm64_sequoia:     "df8d1aa5821db72c7fcbfd4ba831df7a79d910d9d8d16616648c60a113842630"
    sha256 cellar: :any, arm64_linux:       "f8919ff37c911816719f560617262e73e65ef9679341f2032e736ea28c799c4f"
    sha256 cellar: :any, x86_64_linux:      "ec0627a2cfc07c35848ce77d1d1e69ae5f28081f3d91d712947fa8bd5b761d68"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "unzip" => :build # for cabal install
  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Disable bundled zlib
    inreplace "cabal.project", "flags: +bundled-c-zlib", "flags: -bundled-c-zlib"

    system "cabal", "v2-configure", "--constraint=pandoc +http"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args, "pandoc-cli"
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args, "pandoc-cli"
    generate_completions_from_executable(bin/"pandoc", "--bash-completion",
                                         shells: [:bash], shell_parameter_format: :none)
    man1.install "pandoc-cli/man/pandoc.1"
  end

  test do
    input_markdown = <<~MARKDOWN
      # Homebrew

      A package manager for humans. Cats should take a look at Tigerbrew.
    MARKDOWN
    expected_html = <<~HTML
      <h1 id="homebrew">Homebrew</h1>
      <p>A package manager for humans. Cats should take a look at
      Tigerbrew.</p>
    HTML
    assert_equal expected_html, pipe_output("#{bin}/pandoc -f markdown -t html5", input_markdown, 0)
  end
end
