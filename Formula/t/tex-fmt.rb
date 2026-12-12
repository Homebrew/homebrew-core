class TexFmt < Formula
  desc "Extremely fast LaTeX formatter written in Rust"
  homepage "https://wgunderwood.github.io/tex-fmt/"
  url "https://github.com/WGUNDERWOOD/tex-fmt/archive/refs/tags/v0.5.8.tar.gz"
  sha256 "6994dca8145cddac10d49ffdd4d3d6fb098c22b68643f5084eb7d69f5a3d3cbd"
  license "MIT"
  head "https://github.com/WGUNDERWOOD/tex-fmt.git", branch: "main"

  bottle do
    manifest_sha256 "5f24bf4cb0c3afcb20d1cc1a9de07d2f80766b4178b221ddff8a808a88aad1e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a457af64cf7f43a03b21695bf62e2ae1170705ecf0c4b3216a57311e808a8454"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "409c96c4d1af50619620abecffc61b2f509c57525a102f5c2979a68cfd656d1a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd1689dfcc70538815b91800a3bb3e5b38d4d2dd36aecd8a7d3e26b8128d2d89"
    sha256 cellar: :any,                 arm64_linux:       "63c9abeef450d0903a0950a713afc9c3f2e5b2a9cc96e8bb2ceef9991dd14851"
    sha256 cellar: :any,                 x86_64_linux:      "65018c44b7d998a28121d5b047b9ed1a1e724394e30eb7015a62126d914ca7c7"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"tex-fmt", "--completion")
    man1.install "man/tex-fmt.1"
  end

  test do
    (testpath/"test.tex").write <<~'TEX'
      \documentclass{article}
      \title{tex-fmt Homebrew Test}
      \begin{document}
      \maketitle
      \begin{itemize}
      \item Hello
      \item World
      \end{itemize}
      \end{document}
    TEX

    assert_equal <<~'TEX', shell_output("#{bin}/tex-fmt --print #{testpath}/test.tex")
      \documentclass{article}
      \title{tex-fmt Homebrew Test}
      \begin{document}
      \maketitle
      \begin{itemize}
        \item Hello
        \item World
      \end{itemize}
      \end{document}
    TEX

    assert_match version.to_s, shell_output("#{bin}/tex-fmt --version")
  end
end
