class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "252520c1fe2bdd92d95d1aa4d6f36c956036e66521288a1a0c5f2df6398c21dc"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "9e1beb68bec47feeeea07c148da27557e5f7f2bba04f88d418dfb55351fd5771"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "734b78e35bb7db56d020a07fb4695ca886d9d891557e854ce3a486c9f7656d85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e90d509c84006e9d161ef358332513455ca716a890741c433ce2152535c2757"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3c84c5f6a5763b4e3796f2db5859a18a028aaeea75875735e464d9a45ca8521c"
    sha256 cellar: :any,                 arm64_linux:       "b36bfea2441e1d1c7b2bb9c6efd2020b6e4408fef064ec34d39b74818d1e7998"
    sha256 cellar: :any,                 x86_64_linux:      "b70a39499523bab0471202639786c447234e097fbd9bf9a08bbf4befdced851f"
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
