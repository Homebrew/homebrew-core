class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.33.1.tgz"
  sha256 "9aafa5a72267e8006c3934b85ecbddeb7094388029dfa89f13b9b6737e92c96f"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f7cd917af22f46151777972c958db7aa3d59ebec43cbb014546f96a141ac283f"
    sha256               arm64_golden_gate: "8566dbbf5710d2947253707d534bc66d3cd31a79feb5afc493e882e90929e4a9"
    sha256               arm64_tahoe:       "8566dbbf5710d2947253707d534bc66d3cd31a79feb5afc493e882e90929e4a9"
    sha256               arm64_sequoia:     "8566dbbf5710d2947253707d534bc66d3cd31a79feb5afc493e882e90929e4a9"
    sha256 cellar: :any, arm64_linux:       "899a2aa58924ade466b37fdb30afe46f7a2eaab10ac4f9dd36cc38f78ada45dc"
    sha256 cellar: :any, x86_64_linux:      "c262518e771e44b3d37a7c7575fa51a0f15e24255d4aed4be6d85d1ac612e1f9"
  end

  depends_on "node"
  depends_on "ripgrep"

  # OpenTUI loads its native library by path, so keep its relocatable install name.
  preserve_rpath

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    qwen_code = libexec/"lib/node_modules/@qwen-code/qwen-code"

    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.intel? ? "x64" : "arm64"

    # Remove incompatible pre-built binaries
    rm_r(qwen_code/"node_modules/@qwen-code/native-#{os}-#{arch}/vendor/ripgrep")

    %w[
      node_modules/node-pty/prebuilds/*
      node_modules/@qwen-code/audio-capture/prebuilds/*
      opentui-assets/@opentui/core-*
    ].flat_map { |pattern| qwen_code.glob(pattern) }.each do |dir|
      next if [
        "core-#{os}-#{arch}",
        "#{os}-#{arch}",
        "#{arch}-#{os}",
      ].include?(dir.basename.to_s)

      rm_r dir
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/qwen --version")
    assert_match "No MCP servers configured.", shell_output("#{bin}/qwen mcp list")
  end
end
