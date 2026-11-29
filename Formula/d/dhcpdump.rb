class Dhcpdump < Formula
  desc "Monitor DHCP traffic for debugging purposes"
  homepage "https://github.com/dhcpdump-org/dhcpdump"
  url "https://github.com/dhcpdump-org/dhcpdump/releases/download/v2.01/dhcpdump-2.01.tar.xz"
  sha256 "57db400d0d691e24b880692570e908dee0deb60a10f7559b5c41088380c51f1e"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "85a7c01cb4989bb3315bee566f240c706215299b865ef43901afc21666e6ce17"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a7d69a89c8a29c92997a089ad18aee50596e1745c7da3163bf3c8fa709e4f252"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc46556aa4779777ac76a7923ba5a6a968ea7be1d4080b97dbde0d43c48c9fe0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1f483c6619af4d3c6a1ed701ecf07f814f0fc858057af17c6ccc3d513a78b210"
    sha256 cellar: :any,                 arm64_linux:       "43158fa5aff516742336cf37b5a5516fabfc9dace79804a32bab06c46a9d5457"
    sha256 cellar: :any,                 x86_64_linux:      "0f97376c1dc29de664ed427907371c7f17a0ee476fad0d86a4815294fe84d9f3"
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
