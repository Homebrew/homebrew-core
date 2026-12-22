class TexFmt < Formula
  desc "Extremely fast LaTeX formatter written in Rust"
  homepage "https://wgunderwood.github.io/tex-fmt/"
  url "https://github.com/WGUNDERWOOD/tex-fmt/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "87a526546e5cce90a3cc32acd08cba9cf41bc5b68240615ae745fb4146b5a9de"
  license "MIT"
  head "https://github.com/WGUNDERWOOD/tex-fmt.git", branch: "main"

  bottle do
    manifest_sha256 "9541fd3079fccdc58aad65c29bb00543eaf1d9669f7bba70329d4ef180a53bf5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "300ed59a7252c418735d071c0a5f4924260435724d373198fc297a35f4317b29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5bea7e5a36b700c70b40d7a1e5f02e0c9a8657975a3759fd87d2c20bb0ed1222"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "71348756f58d4b9762016ebedee059b787064aa6f929975535b634addb2ae91c"
    sha256 cellar: :any,                 arm64_linux:       "2a8844249a52c64715b9bfc8db6cb748301dea1ccef63b091836945856deb2a8"
    sha256 cellar: :any,                 x86_64_linux:      "1203e172d77d3163d7967208ba3816f4f135811c7e359ec123bee0788ba105e8"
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
