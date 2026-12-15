class NatsServer < Formula
  desc "Lightweight cloud messaging system"
  homepage "https://nats.io"
  url "https://github.com/nats-io/nats-server/archive/refs/tags/v2.15.4.tar.gz"
  sha256 "c713341c8a3a9a5c00bb4f652bc0495bc752bd15336585ee51f1df781c949b96"
  license "Apache-2.0"
  head "https://github.com/nats-io/nats-server.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "607eb2114cbc701a6b8a57eff390dc922d50ec9e45f422c7535588c2728f0390"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e3a2757b4b838ca8e02fb0f484933fa7a7a14431746423ac54a75c28154a097a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e3a2757b4b838ca8e02fb0f484933fa7a7a14431746423ac54a75c28154a097a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3a2757b4b838ca8e02fb0f484933fa7a7a14431746423ac54a75c28154a097a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "85ae555e94d84f1e4ed406381fd0eb79386ee1c52b4abb5dd2bfa647fb9b12fc"
    sha256 cellar: :any,                 x86_64_linux:      "af7835a3d36782a1bc8f6b1d4256bbf9deea2a149426603d0ae6f889a80a29c1"
  end

  depends_on "go" => :build

  # `test do` block runs a local server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  service do
    run opt_bin/"nats-server"
  end

  test do
    port = free_port
    http_port = free_port
    args = %W[
      --port=#{port}
      --http_port=#{http_port}
      --pid=#{testpath}/pid
      --log=#{testpath}/log
    ]
    with_test_process(bin/"nats-server", *args) do
      sleep 3

      assert_match version.to_s, shell_output("curl localhost:#{http_port}/varz")
      assert_path_exists testpath/"log"
    end
  end
end
