class Vpcs < Formula
  desc "Virtual PC simulator for testing IP routing"
  homepage "https://vpcs.sourceforge.net/"
  url "https://github.com/GNS3/vpcs/archive/refs/tags/v0.8.6.tar.gz"
  sha256 "01eb64be05b79601ff78e5e898ea08eabe16b9ba53ac89beceee6c27fb9511f2"
  license "BSD-2-Clause"

  bottle do
    manifest_sha256 "6c49b0090dc5244787b6e0790a1cf03af14d287b5cf4792d8d582087054ee7b2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "073774a9ec2065d531af8f6b0923b6346195c7a49f4eba9711d742133104dd52"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c3e5258c42ed9bb625cbf32ddb4ad7127b536d39b2eeadf7896df5fe9fc23dca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "947fc2302e42270f0bb475ec42c49c256d861bc68a0d05bdbb71282801722143"
    sha256 cellar: :any,                 arm64_linux:       "f36c519311a6e7e081b21ab3e35f5a7d41fa98353980c5de8bbf99c02e50008c"
    sha256 cellar: :any,                 x86_64_linux:      "9e8e11c192c01100b7f1444af67c4cc1e3c10c95ad90c41ad12af4230099862c"
  end

  deny_network_access!

  def install
    os = OS.mac? ? "osx" : OS.kernel_name.downcase
    system "make", "-C", "src", "-f", "Makefile.#{os}"
    bin.install "src/vpcs"
  end

  test do
    system bin/"vpcs", "--version"
  end
end
