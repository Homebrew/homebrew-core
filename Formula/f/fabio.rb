class Fabio < Formula
  desc "Zero-conf load balancing HTTP(S) router"
  homepage "https://fabiolb.net"
  url "https://github.com/fabiolb/fabio/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "283360b0746eca25cfdf4c7131d2d74f0b4d8ceb94341003890dbfb3d6c076ff"
  license "MIT"
  head "https://github.com/fabiolb/fabio.git", branch: "master"

  bottle do
    manifest_sha256 "ebb38667ea07453d5068e9c346c22bf4271c9f50f2b0417f034b5793a87964e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "14e6f1166660f68673946cd2cf78f242f03d7bb21e1d588558ba45e0f708ede8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04c0ef7a87667aa9f3a9f9d6f0876bbb59efa6d269aec59a8a59b007c97e37b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "64dc9c8161812b84744dc91a38afbff4717e02c4642c4bb374b0a0d0aa3a3fec"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aac8720a9c19b27204e1d7f6a7f8c8378cd6ce741a3cae597ceea8b51a67e246"
    sha256 cellar: :any,                 x86_64_linux:      "877330a29444e04bdaf98a3ee2292203562aace1fff29719ae3d25dfc29b384d"
  end

  depends_on "go" => :build
  depends_on "etcd" => :test

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    require "socket"
    require "timeout"

    fabio_default_port = 9999
    localhost_ip = "127.0.0.1".freeze

    with_test_process("etcd", "--advertise-client-urls", "http://127.0.0.1:2379",
                      "--listen-client-urls", "http://127.0.0.1:2379") do
      sleep 10

      system "etcdctl", "--endpoints=http://127.0.0.1:2379", "put", "/fabio/config", ""

      (testpath/"fabio.properties").write <<~EOS
        registry.backend=custom
        registry.custom.host=127.0.0.1:2379
        registry.custom.scheme=http
        registry.custom.path=/fabio/config
        registry.custom.timeout=5s
        registry.custom.pollinterval=10s
      EOS

      with_test_process(bin/"fabio", "-cfg", testpath/"fabio.properties") do
        sleep 10

        Timeout.timeout(1) do
          TCPSocket.new(localhost_ip, fabio_default_port).close
        end
      end
    end
  end
end
