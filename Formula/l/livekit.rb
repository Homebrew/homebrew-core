class Livekit < Formula
  desc "Scalable, high-performance WebRTC server"
  homepage "https://livekit.io"
  url "https://github.com/livekit/livekit/archive/refs/tags/v1.14.0.tar.gz"
  sha256 "be703c4c2c70b644039ffe4eec44e88fdb72eb6556c8dc5dc48120987873532d"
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
    manifest_sha256 "a3d51b80cc730f97bf3d71e9b069d1ea9b9b176fc647a011d69de32aa9766590"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "97ea33a64108380e1db41db036c2dc7b6d06683418a84348d2844cd16f4848cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1fc2842ea39d6999ad14bb7ff6f46d0d925d3ee2cc82c486761ae66a7ce3c8d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "44ab7be959889f4d3ea1f273ac0b4c981be7d69eb1de9f558d348f9291e45216"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1806ee110b05c56fca3bd75c5c530f613c8a9f196a31ef3cec5f02e2fb1e5ac9"
    sha256 cellar: :any,                 x86_64_linux:      "2a0335b8e676c14ffa87db24054e28ba8d3b2144f194f1eb3089f57cb3997098"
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
