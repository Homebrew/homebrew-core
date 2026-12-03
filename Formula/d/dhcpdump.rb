class Dhcpdump < Formula
  desc "Monitor DHCP traffic for debugging purposes"
  homepage "https://github.com/dhcpdump-org/dhcpdump"
  url "https://github.com/dhcpdump-org/dhcpdump/releases/download/v2.02/dhcpdump-2.02.tar.xz"
  sha256 "1ebf9e83258a3d4b2d32f6a58957efd2c1044a8bde90baed88eb7d65975aa6d7"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b76665fcbd1b30aec521aa03dd2f4c5f137d8ecb15cf38a5776b1800952de482"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eab688432be1d7d822edae74a607cbea3f9e62267bb8f1d1c08a94687d9effc5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9373de2ece1b517793e5069d3b1e2f0f806da67e8482c1456e9164686f078d4b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "04ae7c8c07db75673776f0721b14472a1bf47204351f079b336aad5709889dd7"
    sha256 cellar: :any,                 arm64_linux:       "35ad2c32c2979383bb676407ec85e0a6894ca5601489b9f2753a9644307553e0"
    sha256 cellar: :any,                 x86_64_linux:      "251d0aa9c751182b50387dc07b1d8def16153885d730546326edd3130a4a6d8d"
  end

  uses_from_macos "libpcap"

  deny_network_access!

  def install
    # the interactive TUI (-t) needs yascreen, which isn't packaged
    system "make", "NO_TUI=1"
    bin.install "dhcpdump"
    man8.install "dhcpdump.8"
  end

  test do
    # live capture needs root; this capture holds no DHCP traffic, so nothing is printed
    assert_empty shell_output("#{bin}/dhcpdump -r #{test_fixtures("test.pcap")} 2>&1")
  end
end
