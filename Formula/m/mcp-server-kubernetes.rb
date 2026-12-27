class McpServerKubernetes < Formula
  desc "MCP Server for kubernetes management commands"
  homepage "https://github.com/Flux159/mcp-server-kubernetes"
  url "https://registry.npmjs.org/mcp-server-kubernetes/-/mcp-server-kubernetes-4.2.5.tgz"
  sha256 "2a6402035c9c21a04577466059d401e52347940b660cc3bee319d879334f044f"
  license "MIT"

  bottle do
    manifest_sha256 "55bc956c30b32baec7d85486fb757a6a0e7ef168fdccc5657de14f80631d43b7"
    sha256 cellar: :any, arm64_golden_gate: "8be8508c7a18eb1ac242fcc8d9b3974bfdd65300950005a0c772d8c0c62e12f6"
    sha256 cellar: :any, arm64_tahoe:       "8be8508c7a18eb1ac242fcc8d9b3974bfdd65300950005a0c772d8c0c62e12f6"
    sha256 cellar: :any, arm64_sequoia:     "8be8508c7a18eb1ac242fcc8d9b3974bfdd65300950005a0c772d8c0c62e12f6"
    sha256 cellar: :any, arm64_linux:       "b7a50395fbf52530a849fa3f1b6f2cafb44fe41133a550b6badb4f1e0d16d8ce"
    sha256 cellar: :any, x86_64_linux:      "70f24016286a19601daa19dca80c8a2dea4272d4a1d6e10841393f3d1150fe7f"
  end

  depends_on "node"

  allow_network_access! :build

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
