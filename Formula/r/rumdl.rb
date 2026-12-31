class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "cc7e178198b2e6202fb41339d76e838a087e97a6e69dafe7119be8eb43dc2715"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "353eb04de77e3f6e515a35770763c2b5d7db1a6bbd1ff9694ad172e25492f9ec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad22d7490879d94268ff838a82dc53c06aaebc3d4e225add9c2a9a26f4d3eb12"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04ec5c36c9387a762dbbac12fc171493154224e245862378ccb1522b9f0d8706"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ac6e579db511eee0d2decf7055d3ff576fb75516ec1cf09321ff160a27350b6"
    sha256 cellar: :any,                 arm64_linux:       "144abcdcb89eff639d6f0b3d11d33435eb91518657d89aa488048c04fec12c51"
    sha256 cellar: :any,                 x86_64_linux:      "8a50ae24742fdff108e6c99a7c54111007348108a01ea1bf3890174c9219deb0"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"rumdl", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rumdl version")

    (testpath/"test-bad.md").write <<~MARKDOWN
      # Header 1
      body
    MARKDOWN
    (testpath/"test-good.md").write <<~MARKDOWN
      # Header 1

      body
    MARKDOWN

    assert_match "Success", shell_output("#{bin}/rumdl check test-good.md")
    assert_match "MD022", shell_output("#{bin}/rumdl check test-bad.md 2>&1", 1)
    assert_match "Fixed", shell_output("#{bin}/rumdl fmt test-bad.md")
    assert_equal (testpath/"test-good.md").read, (testpath/"test-bad.md").read
  end
end
