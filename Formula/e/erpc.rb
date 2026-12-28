class Erpc < Formula
  desc "Fault-tolerant RPC proxy with re-org-aware permanent caching"
  homepage "https://docs.erpc.cloud/"
  url "https://github.com/erpc/erpc/archive/refs/tags/0.7.0.tar.gz"
  sha256 "af337d6041475544501bdc49530820524b35ba3b6b1bd0758b86da72927cbe75"
  license "Apache-2.0"
  head "https://github.com/erpc/erpc.git", branch: "main"

  bottle do
    manifest_sha256 "ffd5be9165a27e05afcad1b762bd7cca54a65fde24a6d7dffaabd02d6599f364"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d5a50a1543f6266658f9b5f4e05df8ae082e191bef6e730c192a11d2aac67bb3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f5a73e7b003398a5ec4c7b297eb233844e0c5a1992f90c6f67cb72b01cf76137"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c74cbeded03d5b9bf43334b02118365ef753053b0dc0c5c3631a32849b35bcc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e940a501bf577f8924de6c1cf110152f4a6416cebf79f99651a0fc9f62c6e73f"
    sha256 cellar: :any,                 x86_64_linux:      "3df0a1cb515a4e974481904a1020b7cb174fd81704c6ac841461d99cb1289a32"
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
