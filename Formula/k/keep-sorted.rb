class KeepSorted < Formula
  desc "Language-agnostic formatter that sorts selected lines"
  homepage "https://github.com/google/keep-sorted"
  url "https://github.com/google/keep-sorted.git",
      tag:      "v0.12.0",
      revision: "2073fa43223dc41f12a10a024ea7f4295e0ae6cb"
  license "Apache-2.0"
  head "https://github.com/google/keep-sorted.git", branch: "main"

  bottle do
    manifest_sha256 "f146231763e0a3f7e83a3b0e261aa62bd036533fecbe468b4713c0b521c449a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "454aafcdfe0112ccbd37b8cb8e006a67045bc608b2fa44af5c13fad91e97d1dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "454aafcdfe0112ccbd37b8cb8e006a67045bc608b2fa44af5c13fad91e97d1dc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "454aafcdfe0112ccbd37b8cb8e006a67045bc608b2fa44af5c13fad91e97d1dc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2b8b9658519fe0018b2a42c182fe3f1efd2c3465659e123a627e93062b469f83"
    sha256 cellar: :any,                 x86_64_linux:      "8e96c83025ff30e1163843b31bfbe458ad7512f23184aae8fd26b6cf929e44b7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/keep-sorted --version")
    test_file = testpath + "test_input"
    test_file.write <<~EOS
      line will not be touched.
      # keep-sorted start
      line 3
      line 1
      line 2
      # keep-sorted end
      line will also not be touched.
    EOS
    expected = <<~EOS
      line will not be touched.
      # keep-sorted start
      line 1
      line 2
      line 3
      # keep-sorted end
      line will also not be touched.
    EOS

    system bin/"keep-sorted", test_file
    assert_equal expected, test_file.read
  end
end
