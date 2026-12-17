class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v1.16.0.tar.gz"
  sha256 "e45c26fab6891e14ea95d5c69fe5a916b3442d7fd244f95397c72dd6b8e29dad"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "eb2e2886bd2a8a299545d068835bc287ad53e93602ed2c3779e1323aeb5404ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8dd5852a1a8f0cefaeefac9c724732d6783efdf520c0e17d3be6021cd64156fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d618d3cb3f9e60239060c1419f3502fbbcf507ac203b64b9475f1adc403347fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f8d061dca129ea29c1fb1dd54c0381176dae2edcec2274d06fcfdc27d39f4d37"
    sha256 cellar: :any,                 arm64_linux:       "a3af0c615138f9e91b387e7c209adff8504fab9d69d730cac9c4797c3feb8398"
    sha256 cellar: :any,                 x86_64_linux:      "492604268506e48b808c48476eb461f96a9a1634016a733f3556292d0ecf3bbd"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdd --version")

    (testpath/"test.md").write <<~MARKDOWN
      # Hello

      Some *text* and `code`.

      | a | b |
      |---|---|
      | 1 | 2 |
    MARKDOWN

    system bin/"mdd", "--render", testpath/"out.png", "--cols", "40", "--rows", "10",
                      "--theme", "light", testpath/"test.md"
    assert_equal "\x89PNG".b, File.binread(testpath/"out.png", 4)
  end
end
