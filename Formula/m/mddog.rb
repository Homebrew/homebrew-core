class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "252520c1fe2bdd92d95d1aa4d6f36c956036e66521288a1a0c5f2df6398c21dc"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "64141a2365f58068e8e46907de858ed2524f96243a9961237bd57afe7b130619"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c2aa30e6d74c222a0df7ba3dd821ce99cec019875614e988cd9ff7ea5d26990"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4344f99dada7e67c6d682e681a14e852c614bfadb552dc14d371d87ff6bf50df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "01b4a23fe9323a7ef0fd5daa90e4898149d9950a38493e6cdd8a4e55f6ddebc3"
    sha256 cellar: :any,                 arm64_linux:       "2739d7356aeccbaf825802c6092864ba87d0f626eec41047b1ab274aa51e9b0b"
    sha256 cellar: :any,                 x86_64_linux:      "302f80f1eb9ceeacb22005cc54852331b1bf519d3a23063269c4ee40021aa65c"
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
