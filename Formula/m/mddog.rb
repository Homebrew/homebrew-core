class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "3ef33f30c28cee1335ae37d210f7ff30b5c03d0ec30d70c91055b85bcd6403bd"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "36ece4213bb9d971eee19da1e46d170700e5969f759cd3f5e00ce447841a9da7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3b3dd65dd688220b1f2f5f7be9159c5b3a2738c378200347b05e5501fdf8fb0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "16bccbffac319b6b73da907a670fcd6df93050dd2712a8c248723e19469e3d94"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "39e347c4cf8ef85e89f38a23f8984d4fd1dfdc745ea0230f383f797230cee26b"
    sha256 cellar: :any,                 arm64_linux:       "521a498d5d9922d96ac7a595501d5178a3b1ad228ec0c62b8597b425a9687cb8"
    sha256 cellar: :any,                 x86_64_linux:      "e3635da2211b5dbfe408ea2963ad724a4888e10aad2b90be19419c913e6914b6"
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
