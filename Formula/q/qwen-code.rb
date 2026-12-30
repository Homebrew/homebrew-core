class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.34.0.tgz"
  sha256 "fc933bb3ccbcdc6fcb1a50fe7ba4eca37d75f2e39a13e0af0f0b6828e39f7d78"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "0b5e7d1d6b87ed84ac99a8dce0f4e476df470572ea29e2fb342ae568a379e059"
    sha256               arm64_golden_gate: "219b15ef92339d1ff87934ed30641e2f6daaf3d196598b83db685f2d0ecc2676"
    sha256               arm64_tahoe:       "219b15ef92339d1ff87934ed30641e2f6daaf3d196598b83db685f2d0ecc2676"
    sha256               arm64_sequoia:     "219b15ef92339d1ff87934ed30641e2f6daaf3d196598b83db685f2d0ecc2676"
    sha256 cellar: :any, arm64_linux:       "031e2db8765d1e610b431341059be8d4e859d3295e38496277cefdd087c3834b"
    sha256 cellar: :any, x86_64_linux:      "494b500868ba62e3f368d575160b223e4723cccc3b1eddc4f1b352849f453c34"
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
