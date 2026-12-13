class Odiff < Formula
  desc "Very fast SIMD-first image comparison library (with nodejs API)"
  homepage "https://github.com/dmtrKovalenko/odiff"
  url "https://github.com/dmtrKovalenko/odiff/archive/refs/tags/v4.5.1.tar.gz"
  sha256 "402dbe8a45591170192cbf9e2f9440f6e6029a0a08c742c384a90ef18c0b48d5"
  license "MIT"
  head "https://github.com/dmtrKovalenko/odiff.git", branch: "main"

  bottle do
    manifest_sha256 "94caf790bfb31e8de31eeeaa6d9c789babaa55e8a2ae66dd44f5e134f6af58ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6cc3d4f63d32b82c380fd463934d5612a9e05a254669f1c0da4d48ea22802981"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2e1beb5ac42cdd904e0ad397d2ca068223a6d60ab099b7eca360a089cf3aad65"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "527acf05df7e423ad830adb66bb650f802b921f11fe222abc9eccb4127d7fca4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e7abf16129d6d4909ddfb5c725a3a41cf5fdfa3ee60fce8b289b9b359da7a402"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "188790451325b650069e1ee5aadcd283860d3eb8cf783911760b49857716cbcb"
  end

  depends_on "zig@0.16" => :build

  on_intel do
    depends_on "nasm" => :build
  end

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch=all"
  end

  def install
    system "zig", "build", *std_zig_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/odiff --version 2>&1")

    assert_match "Images are identical",
      shell_output("#{bin}/odiff #{test_fixtures("test.png")} #{test_fixtures("test.png")} 2>&1")
  end
end
