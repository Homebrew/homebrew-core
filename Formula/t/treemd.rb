class Treemd < Formula
  desc "TUI and CLI dual pane markdown viewer"
  homepage "https://github.com/epistates/treemd"
  url "https://github.com/Epistates/treemd/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "c3b51f41e65c81bb4bf29c924f0250d0fe68fe4f0be5386c4bef32ba82c13894"
  license "MIT"
  head "https://github.com/epistates/treemd.git", branch: "main"

  bottle do
    manifest_sha256 "d1ee47008db8a390a37f14ba5384c1bebff512205ee0a939dbbb237b92247868"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1425c9ce08fd7c88ce434e4a35108dab7f0f254792e7b79228bef7e3c58b7699"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c7104d7fb88bffb96278d0e116a36b0bf0618683a8049cc44b233ab12220b4f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0dbce0c00c17ee7330a15237b356711c83f6320daa9718dfd22b3b61895ff26c"
    sha256 cellar: :any,                 arm64_linux:       "7bfc7126b224b0f6ed3d34048d90d605ac2bdcf2cacd677e0e2f001455355f49"
    sha256 cellar: :any,                 x86_64_linux:      "3a0d45ea4aa0bb22822ea2af42e8f54cfa11ac1af07842543b04a7b6c6311984"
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
