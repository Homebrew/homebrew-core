class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v1.17.0.tar.gz"
  sha256 "e5dc7841122f22b35a9e8f6c6a650b0e45cdd708ee00069d4588f3be157b9865"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "6fc1edb3ed30a248a16eb79bb8f5fb5baa39e5d404a1bb5b1753a0b315d96459"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "94d41eab01f07db2b19ad563b25708826c6eab904ee3a536b033e9e990ca24aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c43c2606b2d3844776f7cf13636b742eec703ead84d151fa89dfbc030de19100"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d020e31f56d010a5a65becbde558af477d5e965b04773bfdce097ec435cab178"
    sha256 cellar: :any,                 arm64_linux:       "aafe6fa231699a3156e870a1127e5c1ad007539f2501b30bb76281fe4b270fe8"
    sha256 cellar: :any,                 x86_64_linux:      "d55ce9a4bfda12b8645984edc83e3a5b402227347d617d6882d1291c5b9005eb"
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
