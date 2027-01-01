class Treemd < Formula
  desc "TUI and CLI dual pane markdown viewer"
  homepage "https://github.com/epistates/treemd"
  url "https://github.com/Epistates/treemd/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "bddef86abda0d28a915621708fb58dff7380708e49d760ea07188ffd22887386"
  license "MIT"
  head "https://github.com/epistates/treemd.git", branch: "main"

  bottle do
    manifest_sha256 "49b7acadfc06077d7717573623572d7b8a7cfdf1348948aaba425409f8e71946"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e5cce6e79895c9796eed52da687c68700443b0ac37ab2159082ba5e277a4ff6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a761d3448bf9c5e6c57b30554d5484dd73a56ce28528d96ff2b1448197c42a64"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ce394a38bf35a63f1b409f893a4c72aa719fcadd4b1e8b9101ddd3e68635cbe"
    sha256 cellar: :any,                 arm64_linux:       "3e98816ee2f91654bcfba08c8c2ba5083c99d06c200ffed21194a6a98f6a3956"
    sha256 cellar: :any,                 x86_64_linux:      "4da1007000de1f1b190211462e50565a45ff60e26abcd8221c7e8c8a0bf30d25"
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
