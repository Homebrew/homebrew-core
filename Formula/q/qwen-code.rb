class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.6.tgz"
  sha256 "cac81bc88cb8b262ae89eca119a332c28dd4e83870998294c4578dc1061f5a66"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f21245abc8b605a2caea557e395d7a02ce32bb9805496b06505c66bcdd6079de"
    sha256               arm64_golden_gate: "32437393e2990546c76c907abad3a34bcb201bf7dc8a169352e43a3480548180"
    sha256               arm64_tahoe:       "32437393e2990546c76c907abad3a34bcb201bf7dc8a169352e43a3480548180"
    sha256               arm64_sequoia:     "32437393e2990546c76c907abad3a34bcb201bf7dc8a169352e43a3480548180"
    sha256 cellar: :any, arm64_linux:       "eba73b1a36644a4f645b49524f1d52da5664cea57eae02632831e6338e079d1a"
    sha256 cellar: :any, x86_64_linux:      "2bbee85f544878afdabbb6c4cbad6ddc9ae1a4653a68c6860caca1a346c741d3"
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
