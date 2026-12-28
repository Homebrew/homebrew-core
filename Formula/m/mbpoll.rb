class Mbpoll < Formula
  desc "Command-line utility to communicate with ModBus slave (RTU or TCP)"
  homepage "https://epsilonrt.fr"
  url "https://github.com/epsilonrt/mbpoll/archive/refs/tags/v1.5.6.tar.gz"
  sha256 "ee2565a7036eff3f18bf69a5494548e6f1c98aff5811965487c6985009e8f61d"
  license "GPL-3.0-only"
  head "https://github.com/epsilonrt/mbpoll.git", branch: "master"

  bottle do
    manifest_sha256 "3813ab67a49107a89241de41b618da1b5d0a64a30b18e91b8623729055ce543f"
    sha256 cellar: :any, arm64_golden_gate: "4745a4e699b4877f2839120dbfebf3d6f32b77226b62e08ecc5369b606d9ad83"
    sha256 cellar: :any, arm64_tahoe:       "a59cc8a45266ce2d1edaf5b8f6e33fbca0ed16652b5c0a24e30681536282172f"
    sha256 cellar: :any, arm64_sequoia:     "8916995c16d4a5364f3d107ffb04d9c173e6644577090cce53739ada35c2c7c2"
    sha256 cellar: :any, arm64_linux:       "ba8bd481a835f30a7f11156c8d93a8e09ec7ebcaa38651a191516d4628399c4b"
    sha256 cellar: :any, x86_64_linux:      "4fd16f5d978f50e9d6e7752150c7af033c4f68cc867424ad0cde359ef6b61a27"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libmodbus"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # NOTE: using "1.0-0" and not "1.5.2"
    # upstream fix pr: https://github.com/epsilonrt/mbpoll/pull/58
    assert_match "1.0-0", shell_output("#{bin}/mbpoll -V")

    assert_match "Connection failed", shell_output("#{bin}/mbpoll -1 -o 0.01 -q -m tcp invalid.host 2>&1", 1)
  end
end
