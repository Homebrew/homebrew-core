class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.9.tgz"
  sha256 "7c84380a34087096042b0859a472a5c57b889194c0561e552fa6a3f9a20b7afd"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e6763061bfbcae62af64117c1d0c1d266fe69ed5da007a25b29d2151f40c67f3"
    sha256               arm64_golden_gate: "f1229526bbffa3cd71b7950090683b28bab979b54249ec44c3f09abe23c23bc9"
    sha256               arm64_tahoe:       "f1229526bbffa3cd71b7950090683b28bab979b54249ec44c3f09abe23c23bc9"
    sha256               arm64_sequoia:     "f1229526bbffa3cd71b7950090683b28bab979b54249ec44c3f09abe23c23bc9"
    sha256 cellar: :any, arm64_linux:       "5aa3cafa338b4255684f74cabe8f71060af1e74f218802fe475b5aed0b82505a"
    sha256 cellar: :any, x86_64_linux:      "84184af1bbd76a5e3c3e4af4f8280021e5ad8c37c3e91f9706562084a76ba24b"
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
