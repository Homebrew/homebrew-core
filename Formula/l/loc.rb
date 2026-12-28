class Loc < Formula
  desc "Count lines of code quickly"
  homepage "https://github.com/cgag/loc"
  url "https://github.com/cgag/loc/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "6f8cc9d430087275ad2a4debaeab72e93b3ffaf3a4b451b819d12be09666c3a6"
  license "MIT"

  bottle do
    manifest_sha256 "455ed192bc8c356babf979cb5bab707d9dd0566d65a1cd53f0cbbb12276ec37f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bc7c30c339855e2c34645f74575a61dd0bb2508e3f630b7179f2371813e16174"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc5102b691fb7cbd66fe929220d514003181c1d1427ea5c488f3d1c306397fd0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "57ff16b451081211d3ca935b163ca8dccebf05854230cafa2a83b0af35215e5c"
    sha256 cellar: :any,                 arm64_linux:       "ba8cd3932bcca34027659309bbce94ca5cfa22a4bc08852a32fecd3cfcebae55"
    sha256 cellar: :any,                 x86_64_linux:      "6d23526ea6356da8ab80f03ecb0af6f51e86abcdfbe4403b8982cdd0a3372a48"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <stdio.h>
      int main() {
        println("Hello World");
        return 0;
      }
    CPP
    system bin/"loc", "test.cpp"
  end
end
