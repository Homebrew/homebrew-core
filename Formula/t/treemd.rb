class Treemd < Formula
  desc "TUI and CLI dual pane markdown viewer"
  homepage "https://github.com/epistates/treemd"
  url "https://github.com/Epistates/treemd/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "61e04bb0cc0bd730299f569772da84f9801f82612cbafd1b17ed37da132b0609"
  license "MIT"
  head "https://github.com/epistates/treemd.git", branch: "main"

  bottle do
    manifest_sha256 "6288ac432b04392c60408d02860c6ed48774ec7ef3cb57ebd714f8f17ae62b32"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c153750d7bf94ba72225e3048adf896c9a80d12732fb0777583459f400fab5b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39485559d93f6eb84a3905b871b493b74c71516da39803c289930fb1f923ffdd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "95016f683c27c0c04f91797d4e0ef051e3b8366dbb484a9264cedfbaa664108f"
    sha256 cellar: :any,                 arm64_linux:       "9b20db382b95708d675da25d21e7700123959af127d2fc876173ac880518ddbc"
    sha256 cellar: :any,                 x86_64_linux:      "a5271dd06a2bf8f65ffca2fb7b5ae22ac495c95ac576220986de5f31ae1e83e4"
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
