class Iperf < Formula
  desc "Tool to measure maximum TCP and UDP bandwidth"
  homepage "https://sourceforge.net/projects/iperf2/"
  url "https://downloads.sourceforge.net/project/iperf2/iperf-2.2.2.tar.gz"
  sha256 "4008e1dc7cdeb68605747e11e954a5b25f4646ab6d71207d979acec5de7d385a"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(%r{url=.*?/iperf[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "566f17f33057a7fc9ea6ae34b95a799889a8284342556717eaaf48aaa32e1270"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3867c067424922a2c79aba68babd4e753e34f96883d3bce39a45d23553f96a84"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f155fe9ba229ce63293d62f75c892f4da6cff6ceede97824e7ecfdfc9c634ca3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "05801e23aba69bcbbeb8f5688421cb9c1b5782cc608d31f94805afed666f002f"
    sha256 cellar: :any,                 arm64_linux:       "4e4c40d03c94f892151f2b3c11bbe05feb00d3e473542621ea82032b509ec749"
    sha256 cellar: :any,                 x86_64_linux:      "72af988206e313f0cd1504ce2e6cd0c7ab3b84f63add62b3b8a40f22ef15f7ae"
  end

  allow_network_access! :test

  def install
    system "./configure", "--disable-dependency-tracking", "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    server = IO.popen("#{bin}/iperf --server")
    sleep 1
    assert_match "Bandwidth", pipe_output("#{bin}/iperf --client 127.0.0.1 --time 1")
  ensure
    Process.kill("SIGINT", server.pid)
    Process.wait(server.pid)
  end
end
