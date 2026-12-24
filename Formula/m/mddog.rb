class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v2.0.3.tar.gz"
  sha256 "31fd57a37f48d2713d4a31ae4d4e8fb80ccaf16430afcc0545f44a4ee2d1e148"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "f7fa0128243ae10113fd76aea091bc61d020edf7db880460b564c985feac9ab6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "085d0f0abb38ff9ce72a4624e2065dd9a9452e8f7641604b7ccca4f2bbf57d8a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8496725a4f35030bec77dccd0b3be077cd976e748bbfbb3748f0f6c608531b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9cd6e51b6757deb8c29c088d869fa6ac3ff50d7bd69f6bd4ce20c7e54d5b4f8a"
    sha256 cellar: :any,                 arm64_linux:       "a4e539b32670f9408d7782e1c8855fc85ac95662ff2747000ce0adf76aa4a303"
    sha256 cellar: :any,                 x86_64_linux:      "b8f5de76677dc21c7f68a431fe0920e1e9b1b3fd4f669f1d0974132c008963cd"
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
