class McpServerKubernetes < Formula
  desc "MCP Server for kubernetes management commands"
  homepage "https://github.com/Flux159/mcp-server-kubernetes"
  url "https://registry.npmjs.org/mcp-server-kubernetes/-/mcp-server-kubernetes-4.2.4.tgz"
  sha256 "42f59686bd3b52bdcd67dfee01430e19101e587dc6b7f8d8c379c92f5ab1f9a6"
  license "MIT"

  bottle do
    manifest_sha256 "aab560e3532a6dd29c68ff00a50d3d6e4e1396f4c7182549b115d4c8d5a79658"
    sha256 cellar: :any, arm64_golden_gate: "e1eead8bcff0eeb9797e15f4348d9419f760be4bb81060b6227f21b91810e8d3"
    sha256 cellar: :any, arm64_tahoe:       "e1eead8bcff0eeb9797e15f4348d9419f760be4bb81060b6227f21b91810e8d3"
    sha256 cellar: :any, arm64_sequoia:     "e1eead8bcff0eeb9797e15f4348d9419f760be4bb81060b6227f21b91810e8d3"
    sha256 cellar: :any, arm64_linux:       "f0c3d426cbcf0aaac8c6f3897efa3fc6da657432086490d03e170ec8b066dfbf"
    sha256 cellar: :any, x86_64_linux:      "6af8e5470083c40c8c5346568076172155ff7a971429cedb4cb338fd6337a04b"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/mcp-server-kubernetes/node_modules"
    node_modules.glob("{bare-buffer,bare-fs,bare-path,bare-os,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
  end

  test do
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
    output = pipe_output(bin/"mcp-server-kubernetes", json, 0)
    assert_match "kubectl_get", output
    assert_match "kubectl_describe", output
    assert_match "kubectl_logs", output
  end
end
