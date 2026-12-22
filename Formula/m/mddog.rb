class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "e85b7fdb0e0f347ce256b89da45bb3a03b870cdf9dd984cb51c1b3597be26302"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "2d59d28dfe94104fe85d2f1cf97d8ade6ed54fb97c3068387cdece72d8d1ecfa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8191a15c159a8cc4322855b1e284d22d3ff40a2c940f68931fa96f35382077dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e59ae8d75bd905b0c8c1224c12187ebe8d6bd4eacfdca1e3df5dd5c4e3f5c0da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "505aa04b46c90244099c6461d937f37d73ce5cac1a86210a3b83f47512e511d7"
    sha256 cellar: :any,                 arm64_linux:       "da7f85c2f2d805a2e564dcda7f98b3a3ae78136b4adf6945ccfe00b7d060dd78"
    sha256 cellar: :any,                 x86_64_linux:      "e21713aecc769028992456d8882e15d48bc4502bf50fecd3f7f1ceca3010e941"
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
