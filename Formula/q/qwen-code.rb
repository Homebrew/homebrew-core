class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.5.tgz"
  sha256 "b100b316e275eed77312f1ca841311944d32007566d46784858fd69b7287b752"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "81502b6c8258584f2f1acaa89d08d29a83cb10cf97c827eab36f588f5a131630"
    sha256               arm64_golden_gate: "c866ee7da83237eb5067ca70bfa07611c40a5c990ede12ad42cce4fdf11e1320"
    sha256               arm64_tahoe:       "c866ee7da83237eb5067ca70bfa07611c40a5c990ede12ad42cce4fdf11e1320"
    sha256               arm64_sequoia:     "c866ee7da83237eb5067ca70bfa07611c40a5c990ede12ad42cce4fdf11e1320"
    sha256 cellar: :any, arm64_linux:       "80391f20e0d82d9c27592a4f48bfd399935a300cc385a5bac211945d6f379e0c"
    sha256 cellar: :any, x86_64_linux:      "2f0080acfcbe0b974ca6b6803a1ce0c54021fdf5bf518047d6aaeb1526c09f75"
  end

  depends_on "node"
  depends_on "ripgrep"

  # OpenTUI loads its native library by path, so keep its relocatable install name.
  preserve_rpath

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
