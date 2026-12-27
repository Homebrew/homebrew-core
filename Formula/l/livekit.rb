class Livekit < Formula
  desc "Scalable, high-performance WebRTC server"
  homepage "https://livekit.io"
  url "https://github.com/livekit/livekit/archive/refs/tags/v1.14.1.tar.gz"
  sha256 "89382b8770c6da8e1ee1f5b61144582b152fe42ecc12ccb35b7bba9508767f73"
  license "Apache-2.0"
  head "https://github.com/livekit/livekit.git", branch: "master"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c046c00a3c2a15ec8ff18c377821c5fa9d0fd883ec3a742967e3c67979060d4c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eb54fea313e37cf50911f59e4f9487a456e79d2338c783ee6d095c27849ed58a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "38a7ee14bf3c71628e4f214be87f72a41f96d3a7aec01e7857cab388c24c4399"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "52b4edad3b8c1aef3a4b7be343de5e86b91ff6ae57e2d18fd7a7bab852f8fab3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e6230002248841f5b5180bf287c345949025c1e9999d24487dbf31d80485d2a6"
    sha256 cellar: :any,                 x86_64_linux:      "fca57b4df13ac19727336dca5ded9bec224614cf2a4c6c43f7b1e8d64a79b9d9"
  end

  depends_on "go" => :build

  # `test do` block runs a local server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"livekit-server"), "./cmd/server"
  end

  test do
    http_port = free_port
    random_key = "R4AA2dwX3FrMbyY@My3X&Hsmz7W)LuQy"
    with_test_process(bin/"livekit-server", "--keys", "test: #{random_key}", "--config-body", "port: #{http_port}") do
      sleep 3
      assert_match "OK", shell_output("curl -s http://localhost:#{http_port}")
    end

    output = shell_output("#{bin}/livekit-server --version")
    assert_match "livekit-server version #{version}", output
  end
end
