class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v2.0.2.tar.gz"
  sha256 "2766634c92125b4df38958cf1180370160e430d2b3fae779268860c80852c619"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "2c0b14a1ecc887a32a50b1eaad18be9b77de0280eebce3feddb08fbdce2580a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fbe88c65f822199e278b918ca18c760a115ee3411fb46859f960fcb03dedc47b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd97b17fa80fda741682a261dae1e0f6e8ac8a2ca1d9a13c687f9238d944facf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4b5fe880c36369ff00cc2f9f3da08df9df91344b0869b9e8df140235bca8fd89"
    sha256 cellar: :any,                 arm64_linux:       "02594fe78e2abf0fa546fc52fda9751c62d4eff1c31aa357121ddbb9cc677415"
    sha256 cellar: :any,                 x86_64_linux:      "d2ae1583d60f60833e3a0634d3468a92611e584a34998edf3238910f41d63d2c"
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
