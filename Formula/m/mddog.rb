class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "f66963b1643ad3be3a6ab1a91a05ad2a8e06bfc7ee82cb44bf0726d8858519f6"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "049c7a29f3c504e12d04844721b4605e122ac529461611ad5769e1bd7bae0883"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2861b747d3bbe519f7896bc97eabc03f0e92b74c143bab0e20a5815bf5b3d94e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "576e5b9c5bb11fa9f3daa7a7db55b73b42f7316dbefc717052bc790f34ac46c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ca6aae535f24ca1c1adafad1ebcee1804883db4b81476f7beca417be6874185"
    sha256 cellar: :any,                 arm64_linux:       "bb0a64aadf6ed7215a204516ec867f6d18f9119a9fb261970fc250fb3d2c6616"
    sha256 cellar: :any,                 x86_64_linux:      "5a8e43bb002099d1598be2565f71a71adfcd6c2605eb635c613963f596caeca1"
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
