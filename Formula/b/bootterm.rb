class Bootterm < Formula
  desc "Simple, reliable and powerful terminal to ease connection to serial ports"
  homepage "https://github.com/wtarreau/bootterm"
  url "https://github.com/wtarreau/bootterm/archive/refs/tags/v0.6.tar.gz"
  sha256 "4167b2ef292c34d305b8814ceb2241545a17099906856bb6ff778659c8e6ca1f"
  license "MIT"
  head "https://github.com/wtarreau/bootterm.git", branch: "master"

  bottle do
    manifest_sha256 "449811d1c83f61db7b59473966e5cb673bf5f8e58547aa0ee1f318b12f7c2321"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "780a876329d3745a95714042bb84082a2d9dc3ade760215ea8994136e90d099f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "027536d20342ee24ae3178f7400e6d288a8a32c4524028d1371804c1ae58649d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1b9bd6db05c963f3ab6c83006d3d053f92de53969a8a225ccf40044614c7ca58"
    sha256 cellar: :any,                 arm64_linux:       "42603da90a7cbc3c35cbe03ad0ab63a9ec78c4cd150918408216f98c82a9dc5e"
    sha256 cellar: :any,                 x86_64_linux:      "94e9415b49b0cb9ce869cf22252599918a8582b97e469ee323ad90e6b2738c1a"
  end

  deny_network_access!

  def install
    system "make", "PREFIX=#{prefix}", "install"
  end

  test do
    assert_match "port", shell_output("#{bin}/bt -l")
  end
end
