class Flowgrind < Formula
  desc "TCP measurement tool, similar to iperf or netperf"
  homepage "https://flowgrind.github.io"
  url "https://github.com/flowgrind/flowgrind/releases/download/flowgrind-0.8.2/flowgrind-0.8.2.tar.bz2"
  sha256 "432c4d15cb62d5d8d0b3509034bfb42380a02e3f0b75d16b7619a1ede07ac4f1"
  license "GPL-3.0-or-later"
  revision 4

  livecheck do
    url :stable
    regex(/flowgrind[._-]v?(\d+(?:\.\d+)+)/i)
    strategy :github_latest
  end

  bottle do
    rebuild 2
    manifest_sha256 "f251d33e7dd97eea4dc78d37ef8a69282925978c359508daf576851fbdfa3198"
    sha256 cellar: :any, arm64_golden_gate: "2f3c9e5d4ce704d0ea76eb2acdac96454e494df16f9c7097ccda77d043134565"
    sha256 cellar: :any, arm64_tahoe:       "c44479340db6207f6fe0c10330b224cbf011ddaa9f09297203bf0e8692858609"
    sha256 cellar: :any, arm64_sequoia:     "95490bc2488dcdaebb233b23ad7c3d7e1eddaa49ea97094017064c85fad7af3f"
    sha256 cellar: :any, arm64_linux:       "bc911347bcd5b42a921658e8880b1de27800453c074b4cd5133b358d28da8b10"
    sha256 cellar: :any, x86_64_linux:      "a9cb4ed1523ca57e717f6495a54fd8ab769272af9776962a0dbedb6da89b5403"
  end

  head do
    url "https://github.com/flowgrind/flowgrind.git", branch: "next"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  depends_on "gsl"
  depends_on "xmlrpc-c"

  uses_from_macos "libpcap"

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"flowgrind", "--version"
  end
end
