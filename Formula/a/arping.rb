class Arping < Formula
  desc "Utility to check whether MAC addresses are already taken on a LAN"
  homepage "https://github.com/ThomasHabets/arping"
  url "https://github.com/ThomasHabets/arping/archive/refs/tags/arping-2.30.tar.gz"
  sha256 "b231d82ae6b8fb6f518621d8e0f34e66f1810784ddd0e354a1a05de76b21f32d"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "304c062488a2728b36cf6d84579ee71917b3e1770c85e48d6ec6002ce0677e95"
    sha256 cellar: :any, arm64_golden_gate: "3979fa3b9b8c6807159e80809878a182c2fd15c5e58a807b74aa24d1824f88eb"
    sha256 cellar: :any, arm64_tahoe:       "64bf99b22241307c6b549986cc3ed8eff21c6e50fb0ccbb587a638f4da780bbb"
    sha256 cellar: :any, arm64_sequoia:     "ca8e6a61d1589c2a59cba42ea5b9a0f09aebacd96e0c231959d8966676dccd39"
    sha256 cellar: :any, arm64_linux:       "7737de94ee55c9d62b3130dacea0945b7afa6ee2cf09ceb371f5ae57fd539527"
    sha256 cellar: :any, x86_64_linux:      "51e8da4f7520d6c3691e0df5de0125ab049892dd5f3e4baf5cdfaf41664b4748"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libnet"

  uses_from_macos "libpcap"

  deny_network_access!

  def install
    system "./bootstrap.sh"
    system "./configure", *std_configure_args.reject { |s| s["--disable-debug"] }
    system "make", "install"
  end

  test do
    system sbin/"arping", "--help"
  end
end
