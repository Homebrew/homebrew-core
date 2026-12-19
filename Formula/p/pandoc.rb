class Pandoc < Formula
  desc "Swiss-army knife of markup format conversion"
  homepage "https://pandoc.org/"
  url "https://github.com/jgm/pandoc/archive/refs/tags/3.15.tar.gz"
  sha256 "c41e209961b9efa4323996253178e2f649920c780539de7f4625db49c31cbb50"
  license "GPL-2.0-or-later"
  compatibility_version 11
  head "https://github.com/jgm/pandoc.git", branch: "main"

  bottle do
    manifest_sha256 "8c3eb68cd30bc6dfa6f3df36040502a5da383001b77f4d160dcd1426c3d22a6e"
    sha256 cellar: :any, arm64_golden_gate: "6659ecb6c5eba85b3c8401895eafc61db6c1d33894e96bf5f1de6d5b0b5feac3"
    sha256 cellar: :any, arm64_tahoe:       "207279f3e965bd078ce7df1f5535da70721c4c5473652a906b713be9c2fcb34e"
    sha256 cellar: :any, arm64_sequoia:     "fc79b21e67fe02c4ce04efd4c791ec2f59a64c6e8af5a30dd91c9004bc6c53e2"
    sha256 cellar: :any, arm64_linux:       "cbe1d90b36a1a200b9a124a85647f75236ab63f61573a3c8daa3419628366dfd"
    sha256 cellar: :any, x86_64_linux:      "e9a2807de093acebd2361187ec29d5375c46b718a41b554a02c62bf99bda8ca2"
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
