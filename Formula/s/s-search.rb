class SSearch < Formula
  desc "Web search from the terminal"
  homepage "https://github.com/zquestz/s"
  url "https://github.com/zquestz/s/archive/refs/tags/v0.8.2.tar.gz"
  sha256 "11c0566d9162cea0e20415a5205291c3397a04f75830e7c43d9344277cf2667d"
  license "MIT"
  head "https://github.com/zquestz/s.git", branch: "master"

  bottle do
    manifest_sha256 "bed8d4c95e51363dd81afa15c16728871553ee333c898cd2ef40d66c3caece71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ccf833d95baafb4c91f0871d48b2013ddd33418795aa15e68b2c2b3bb2aecc4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ccf833d95baafb4c91f0871d48b2013ddd33418795aa15e68b2c2b3bb2aecc4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ccf833d95baafb4c91f0871d48b2013ddd33418795aa15e68b2c2b3bb2aecc4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "53017e5610b8f2a1549b65e53bd9b2cf4da6f0f179c2212c7c7ce52a2c258082"
    sha256 cellar: :any,                 x86_64_linux:      "fdc463149a73cbcf7b8794de41bee0286bd936486d784f59a334e36cbb307714"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"s")

    generate_completions_from_executable(bin/"s", "--completion")
  end

  test do
    output = shell_output("#{bin}/s -p bing -b echo homebrew")
    assert_equal "https://www.bing.com/search?q=homebrew", output.chomp
  end
end
