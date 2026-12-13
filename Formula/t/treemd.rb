class Treemd < Formula
  desc "TUI and CLI dual pane markdown viewer"
  homepage "https://github.com/epistates/treemd"
  url "https://github.com/Epistates/treemd/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "8b32c3b25ff1317e4a72f4f5cf5e036c7864db365f51e8e6481ef5d3533329a5"
  license "MIT"
  head "https://github.com/epistates/treemd.git", branch: "main"

  bottle do
    manifest_sha256 "5d77f69907b2d8306e636c569190dec4d2d1cbf1ae82328b05e6233d5a4268ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2fdc844c238c5da6dd7f6e09ad60959ff14e260fe002a04cdc90b4da5d7866e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "242370e9589a8d81e7a277933a15bc3e459585cbaf87af2627e6619d760b8276"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1bd6459b49821b4a2e19fd8d34bbcf95e4a57f9f11e16f6d9a06e5300406dc95"
    sha256 cellar: :any,                 arm64_linux:       "a972757beb4853825ad3af5234bea47dcd558c2e97557104ba4a23d058a0b9ac"
    sha256 cellar: :any,                 x86_64_linux:      "6cc5b260c6a6d5cd976b8dc6e128796b2364ed1aabf84d7dc398fd57ce4ccd9e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"treemd", shell_parameter_format: :clap)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/treemd --version")

    (testpath/"test.md").write("# Test Heading\n\nThis is a test paragraph.")

    assert_equal (testpath/"test.md").read, shell_output("#{bin}/treemd test.md")
    assert_equal "# Test Heading\n", shell_output("#{bin}/treemd --list test.md")
  end
end
