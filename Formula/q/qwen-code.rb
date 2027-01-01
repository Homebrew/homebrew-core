class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.35.1.tgz"
  sha256 "350f7b52e188bcb17ff9a3aed8324a91cd815a6e0ac68b87afec9a2266cd5c2d"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "8c7cfc4aa5952db16255e1cba60abde2fbae7314f6204d7137237e350dd520fe"
    sha256               arm64_golden_gate: "755a7e801a064f2240afe8799bdfe24b5500a6ebc5343f225f0c08e20947a33c"
    sha256               arm64_tahoe:       "755a7e801a064f2240afe8799bdfe24b5500a6ebc5343f225f0c08e20947a33c"
    sha256               arm64_sequoia:     "755a7e801a064f2240afe8799bdfe24b5500a6ebc5343f225f0c08e20947a33c"
    sha256 cellar: :any, arm64_linux:       "8fe20aae9fe6842b2c96753e11768b17121a7686d663ef9ace8da017f4f1bf02"
    sha256 cellar: :any, x86_64_linux:      "ec564e135c9b448e122b07f6978dfb7ce9cd066b36dcd068133d1763f275801b"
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
