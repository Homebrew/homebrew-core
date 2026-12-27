class KubernetesMcpServer < Formula
  desc "MCP server for Kubernetes"
  homepage "https://github.com/containers/kubernetes-mcp-server"
  url "https://github.com/containers/kubernetes-mcp-server/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "13b71a7fc5fb0c7f5037b72187a19cbc83a53eb511e12ab1b4d962b48c57da36"
  license "Apache-2.0"
  head "https://github.com/containers/kubernetes-mcp-server.git", branch: "main"

  bottle do
    manifest_sha256 "53c0c462f4f72e2c545c4146d913cb4d1c19d4836988dbd6746f220bb865d480"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "66b55d5752a8d318cca27d2e112dc7f2b49b00b29986deed2a779c5d379991cb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "867dda480f3781ead90353d6a71a6b2bcc0e48485de4ad5f806d2dd5283ffc70"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e1a4cf16b45a4d26e24b8739e3451901c0ac7c8d7c0baae480329334f67dbb09"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "df51f5df29756296c673c00d6b49d445da57e797e315765b1c458983a2f9d396"
    sha256 cellar: :any,                 x86_64_linux:      "acc79b9fb855618f367e4d2281639de715ad9c14754660c2e9fe310c6f3c70ab"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/containers/kubernetes-mcp-server/pkg/version.CommitHash=#{tap.user}
      -X github.com/containers/kubernetes-mcp-server/pkg/version.BuildTime=#{time.iso8601}
      -X github.com/containers/kubernetes-mcp-server/pkg/version.Version=#{version}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/kubernetes-mcp-server"
  end

  test do
    require "yaml"

    assert_match version.to_s, shell_output("#{bin}/kubernetes-mcp-server --version")

    kubeconfig = testpath/"kubeconfig"
    kubeconfig.write <<~YAML
      apiVersion: v1
      kind: Config
      clusters:
      - cluster:
          server: https://localhost:6443
          insecure-skip-tls-verify: true
        name: test-cluster
      contexts:
      - context:
          cluster: test-cluster
          user: test-user
        name: test-context
      current-context: test-context
      users:
      - name: test-user
        user:
          token: test-token
    YAML

    (testpath/"config.toml").write <<~TOML
      kubeconfig = "#{kubeconfig}"
    TOML

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"homebrew","version":"1.0"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
      {"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"configuration_view","arguments":{}}}
    JSON

    output = shell_output("(echo '#{json}'; sleep 1) | #{bin}/kubernetes-mcp-server --config #{testpath}/config.toml")
    response = output.lines.map { |line| JSON.parse(line) }.find { |message| message["id"] == 2 }
    config = YAML.safe_load(response.fetch("result").fetch("content").first.fetch("text"))
    assert_equal "test-context", config["current-context"]
  end
end
