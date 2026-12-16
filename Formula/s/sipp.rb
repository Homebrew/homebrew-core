class Sipp < Formula
  desc "Traffic generator for the SIP protocol"
  homepage "https://sipp.sourceforge.net/"
  url "https://github.com/SIPp/sipp.git",
      tag:      "v3.8.1",
      revision: "edf1cc7b1d66d16ea0d680e86ecd94acc97be82f"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "3748f1bfc2cbaaa29924801250fd2645c0d206a7fdddbe77561985f80b2d1907"
    sha256 cellar: :any, arm64_golden_gate: "8912f742f9c1b4824f8afb44b13db3524a07877b96def2cf5085f491317689c2"
    sha256 cellar: :any, arm64_tahoe:       "f4c15a244eccf3c94cd1a2d6f32a58ade9f5d47019e6fa011828fa960a6f6f1f"
    sha256 cellar: :any, arm64_sequoia:     "257ba21acd8d2301b74cd91bb5eeb8120032a54556775be651221d83ec1e0749"
    sha256 cellar: :any, arm64_linux:       "547747d6d63142bc0e1ced3b42eab0be592db442d4598e641a25dffc3748fb4f"
    sha256 cellar: :any, x86_64_linux:      "f425db3782d722abdbec5a7a83b687acd746fb982d5d9521e369267507afcd03"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@4"
  depends_on "pugixml"

  uses_from_macos "libpcap"
  uses_from_macos "ncurses"

  deny_network_access!

  def install
    args = %w[
      -DUSE_PCAP=1
      -DUSE_SSL=1
      -DUSE_SYSTEM_PUGIXML=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match "SIPp v#{version}", shell_output("#{bin}/sipp -v", 99)
  end
end
