class Udp2rawMultiplatform < Formula
  desc "Multi-platform(cross-platform) version of udp2raw-tunnel client"
  homepage "https://github.com/wangyu-/udp2raw-multiplatform"
  url "https://github.com/wangyu-/udp2raw/archive/refs/tags/20261129.0.tar.gz"
  sha256 "fc36e331a859e6b7d033d7f568d63eae8b59104723ccc8abd81ff45b20ebce71"
  license "MIT"

  bottle do
    manifest_sha256 "de64e18b896e02fb6105e2ed5025230f3b118de04c2f0960518ad5062ce379ca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "db2b26d6a705b6acd8023313cad92930468142655041699e090585e2168491f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7426d9cd35c0b23e2437191ecf894ae96189db177639df72d3776bfce5f3e7c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c9e2e693ce34bf020ca04f2427e700a48e6062d4f4f7ce5a08ba5f0c1d2d3c4f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "18d82106ba5d378d53bd251e24d042a1d321d91dc2b391d56a4f00d3357bf61c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "46d3f2545213c4b4fa28811b9f2a46a816490a8f6ae84b2ce2a4f45bc498caca"
  end

  uses_from_macos "libpcap"

  allow_network_access! :test

  def install
    os = OS.linux? ? "linux" : "mac"
    system "make", os

    bin.install "udp2raw_#{os}" => "udp2raw_mp"
    etc.install "example.conf" => "udp2raw_client.conf"
  end

  service do
    run [opt_bin/"udp2raw_mp", "--conf-file", etc/"udp2raw_client.conf"]
    keep_alive true
    require_root true
    log_path var/"log/udp2raw.log"
    error_log_path var/"log/udp2raw.log"
  end

  test do
    assert_match("pcap_activate failed",
      shell_output(
        "#{bin}/udp2raw_mp -c -r 127.0.0.1:#{free_port} -l 127.0.0.1:#{free_port} --log-level 1 --disable-color", 255
      ))
  end
end
