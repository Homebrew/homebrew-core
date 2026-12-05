class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.3.11.tar.gz"
  sha256 "b3199ecffb8d3126bff89c7ac18674db4e306e14bfb12d8a205b19dd4d5b6d72"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8abd808e3fbf0b29a3db2e9f4d038e9b496c3dcdb94a9a8639f199cbf689ac8f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1cebe456b61a9d6123a8460dac7134ec82b683e2e168c7b656f97bf5c06b5cb3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c271b815555c9f50c1da86f6401615d66bcdeb355159d351721070274472934e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "307bb86db5d56dc2a056cc4d8ebc88e3ef7b4a4c1678d3ebfe210589910345ee"
    sha256 cellar: :any,                 arm64_linux:       "ca9e22ecfc84f06e1309724c42b88cf75e00f6917136829a1afa2fea5c0223d4"
    sha256 cellar: :any,                 x86_64_linux:      "fbeb2376193a903c458a7bdb493fc76ac99e8a8399d6ec04bc4fdb6f689104b8"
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
