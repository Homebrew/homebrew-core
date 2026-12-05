class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.4.tgz"
  sha256 "bfbfa54afc497804da8934760125f54d36d07b9cd815cdcce53ed256089dc874"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "414de2c8a060d188d14ba2946392c81ccdeb3d4f7cb8030392187e77fb094d3d"
    sha256               arm64_golden_gate: "9c537f9c519c44932fa977d19606f21b0d9c587d317ec8ea7b5aeb60730e6027"
    sha256               arm64_tahoe:       "9c537f9c519c44932fa977d19606f21b0d9c587d317ec8ea7b5aeb60730e6027"
    sha256               arm64_sequoia:     "9c537f9c519c44932fa977d19606f21b0d9c587d317ec8ea7b5aeb60730e6027"
    sha256 cellar: :any, arm64_linux:       "6bf65a37a235d78053ef02217a64b7201f80a7f7d463a68e80e32043eef1a75c"
    sha256 cellar: :any, x86_64_linux:      "5f0c2dd9fde2752c8398d0ef4a000c4871c7edf216e60af11edf2538c0b73cfa"
  end

  depends_on "node"
  depends_on "ripgrep"

  # OpenTUI loads its native library by path, so keep its relocatable install name.
  preserve_rpath

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    qwen_code = libexec/"lib/node_modules/@qwen-code/qwen-code"

    # Remove incompatible pre-built binaries
    rm_r(qwen_code/"vendor/ripgrep")

    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.intel? ? "x64" : "arm64"
    %w[
      node_modules/node-pty/prebuilds/*
      node_modules/@qwen-code/audio-capture/prebuilds/*
      opentui-assets/@opentui/core-*
      vendor/landlock-run/*-linux
      vendor/session-scan/*-linux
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
