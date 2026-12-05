class TaLib < Formula
  desc "Tools for market analysis"
  homepage "https://ta-lib.org/"
  url "https://github.com/ta-lib/ta-lib/releases/download/v0.8.4/ta-lib-0.8.4-src.tar.gz"
  sha256 "e8f8f5a61e6b0981d2314485d5151660735828ba461fbd7ebced1d1312edcae3"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "75eaa7eee44b8866476c26a2a4579f212f75f9e4a90d027550efb0da8199ead9"
    sha256 cellar: :any, arm64_golden_gate: "2ab315ad12e8f83c3082e1f862fecc12044c5afb40fc7a5369ed845a4c08f2e9"
    sha256 cellar: :any, arm64_tahoe:       "6bcb728cc650c9cce8a035947c465a537786608ea082c1847188a6b67af96994"
    sha256 cellar: :any, arm64_sequoia:     "7bbe109ead4fd8bc5b6e04a1be77ea808429d70e7b2a5980b5d15bbaefe9e13c"
    sha256 cellar: :any, arm64_linux:       "3d596e35f290f5deceebb5e06c11660efff85fc1db1c1b95bf91cc9d57b52b3d"
    sha256 cellar: :any, x86_64_linux:      "06c45ef2ee1fcffc76c7ed238aa877917a697ae4ebb04ffc5a2ea6b025dcb07d"
  end

  on_macos do
    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  deny_network_access!

  def install
    ENV.deparallelize
    # Call autoreconf on macOS to fix -flat_namespace usage
    system "autoreconf", "--force", "--install", "--verbose" if OS.mac?
    system "./configure", *std_configure_args
    system "make", "install"
    bin.install "src/tools/ta_regtest/.libs/ta_regtest"
  end

  test do
    system bin/"ta_regtest"
  end
end
