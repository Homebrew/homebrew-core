class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "006114689ac2edf4c27009c0d2298178ef622016a2431fa41cb56de399931733"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "294fd30c8af923a6347f673003c164cbd55dd991e71eb96b04812cd0e4626156"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0bcbb3d5679da5692cca76d13e1e9c602ea11c324cea416827330dd3a7fda84f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "de50062eae07d17c90bc7f0baee363e8f0d6bf44b19d8e8a60dce30549c5ba5a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4930070484bf8a5bf21689a02050687b0fb7b7c2b0796f766361d77b7c426b08"
    sha256 cellar: :any,                 arm64_linux:       "a6af2b1dbfe1fd49865614d67bdca18549f2dd563d4b42afa6729939800b7d39"
    sha256 cellar: :any,                 x86_64_linux:      "bfd9844d5ea217d69d7d3c54c491afdcb94911006e45fcb9ee932003e46b3516"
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
