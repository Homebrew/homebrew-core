class Mbpoll < Formula
  desc "Command-line utility to communicate with ModBus slave (RTU or TCP)"
  homepage "https://epsilonrt.fr"
  url "https://github.com/epsilonrt/mbpoll/archive/refs/tags/v1.5.10.tar.gz"
  sha256 "1924a412bcd5c1e81f7c3983b8d310475cef83c37bbae6f9f40cfcff3b378f2c"
  license "GPL-3.0-only"
  head "https://github.com/epsilonrt/mbpoll.git", branch: "master"

  bottle do
    manifest_sha256 "7646fde4e98195f831b925ae7de5a10c18d88a89a216eb26a96ba1a622e269b9"
    sha256 cellar: :any, arm64_golden_gate: "ed271e4acffcf80ae4ad5805ca6440dcf144f05bd4ca53131e99804b69394ebc"
    sha256 cellar: :any, arm64_tahoe:       "4f3a6e72c89181d29014b50c04d65e72d975fe87f324a4e5249979abea7ff668"
    sha256 cellar: :any, arm64_sequoia:     "89233e1ac54e6c8120a3c6c0f55886743235f53b372e85ff6e5be79def3bc2ed"
    sha256 cellar: :any, arm64_linux:       "e1b84e9390887783946bc60f03ae25b404ae300a0d127e5b57e15d7990a22bd7"
    sha256 cellar: :any, x86_64_linux:      "58799b1e8c4ba36ebb11ed625a14a7405910618ef99e8a453e71abfa8410b06b"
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
    assert_match version.to_s, shell_output("#{bin}/mbpoll -V").tr("-", ".")

    assert_match "Connection failed", shell_output("#{bin}/mbpoll -1 -o 0.01 -q -m tcp invalid.host 2>&1", 1)
  end
end
