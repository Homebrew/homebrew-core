class KeepSorted < Formula
  desc "Language-agnostic formatter that sorts selected lines"
  homepage "https://github.com/google/keep-sorted"
  url "https://github.com/google/keep-sorted.git",
      tag:      "v0.11.1",
      revision: "d1b8264a6fc98800ba7848a806f4e95b349465fe"
  license "Apache-2.0"
  head "https://github.com/google/keep-sorted.git", branch: "main"

  bottle do
    manifest_sha256 "dc6a9f0ba6b4195a705109d92dc92a32ae867381c5645ccd204892c7c188c086"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "39eefa6070ae305c37bddcae23b6e361dadf0848b66414c4ff44256b99239a1a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39eefa6070ae305c37bddcae23b6e361dadf0848b66414c4ff44256b99239a1a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "39eefa6070ae305c37bddcae23b6e361dadf0848b66414c4ff44256b99239a1a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d808c98a293d733a1c16521554a3973fc147e911c66670fc4edea2c6e9b6fc9c"
    sha256 cellar: :any,                 x86_64_linux:      "5e92c70cf0038bb8edc70ec3e8f4e27471ea3012185bf1f7ea9870c33d276fde"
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
