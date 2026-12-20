class Treemd < Formula
  desc "TUI and CLI dual pane markdown viewer"
  homepage "https://github.com/epistates/treemd"
  url "https://github.com/Epistates/treemd/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "bdb8c05a72c80227ab6ffb9c0e10959ad9d8c3b0109bab734c9856068d31e695"
  license "MIT"
  head "https://github.com/epistates/treemd.git", branch: "main"

  bottle do
    manifest_sha256 "3ef97a2e5fe7f7641c82438ef19004c604f0aa7081e9463c06f824285435217a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1d931d85027285ee3ded7d12716c3ba2f3cda7a2c92fbfed29ef9f6ba1d3d330"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c56465600b2a1fd2dfe109eac40bc0386414c708fd1e51bf2c6ff67244e3c304"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c0848c8d1f8be19c3ea448074dffc9ca0ab322202402d1ca51832c71a6b3222"
    sha256 cellar: :any,                 arm64_linux:       "f77caf34a27dcac9d847bcc1cb5c4ee743e37aff37a16aa33c870cfacc5a1af9"
    sha256 cellar: :any,                 x86_64_linux:      "3ea0be6300ecd02053f5f535a55ed49fb1863fda232c6fbac94ea675f915ab27"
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
