class Erpc < Formula
  desc "Fault-tolerant RPC proxy with re-org-aware permanent caching"
  homepage "https://docs.erpc.cloud/"
  url "https://github.com/erpc/erpc/archive/refs/tags/0.6.0.tar.gz"
  sha256 "86ed748b4eef3bfaf0c58f85649b1e8cd175aeeade5efc17b9668f9b671f143b"
  license "Apache-2.0"
  head "https://github.com/erpc/erpc.git", branch: "main"

  bottle do
    manifest_sha256 "620b8166a472d5dd59aa2c4c7a58f22e20a2b83500eaa1c8935084ed00f5f636"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "13c5182beb654a36cc0fc75bfb7da8b468a0155668e413c0a1e8fb2cea1f2e5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a09485b3b55493891f4275cb479a1538a22ceeb20e56457255a664c0f57d0610"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1b23f359766a40c8c6494983419506fd52add21a86b5d88aa514f2c4c505929"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a3697f152a729ab6086fc0c2a3b85abf62c2f7161b7c43426623dae3abad5b7a"
    sha256 cellar: :any,                 x86_64_linux:      "283993019df9696fceb848c75d4ea272fa9b26acdf032aeaa4126f31476014d5"
  end

  depends_on "go" => :build

  # `test do` block starts a local RPC proxy
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/erpc/erpc/common.ErpcVersion=#{version}
      -X github.com/erpc/erpc/common.ErpcCommitSha=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/erpc"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/erpc --version")

    port = free_port
    metrics_port = free_port
    (testpath/"erpc.yaml").write <<~YAML
      logLevel: info
      server:
        httpHostV4: 127.0.0.1
        httpPortV4: #{port}
        listenV6: false
      metrics:
        enabled: true
        hostV4: 127.0.0.1
        port: #{metrics_port}
        listenV6: false
      projects:
        - id: main
          upstreams:
            - endpoint: http://127.0.0.1:#{free_port}
              evm:
                chainId: 1
    YAML

    output = shell_output("#{bin}/erpc validate --config #{testpath}/erpc.yaml")
    assert_empty JSON.parse(output)["errors"]

    with_test_process(bin/"erpc", testpath/"erpc.yaml", [:out, :err] => (testpath/"erpc.log").to_s) do
      sleep 5
      assert_match "starting IPv4 HTTP server on 127.0.0.1:#{port}", (testpath/"erpc.log").read
      # The only upstream is a closed local port, so the project has no healthy upstream yet.
      assert_equal({ "main" => [] }, JSON.parse(shell_output("curl -s http://127.0.0.1:#{port}/healthcheck")))
    end
  end
end
