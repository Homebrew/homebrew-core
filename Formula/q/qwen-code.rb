class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.35.0.tgz"
  sha256 "6fd2b2f285d1b705dd7b258741f7ee3bc629d4d0ff32dcec1cb413859ff268fb"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "963e9eef91d49295b48a00fe4749c7829e5890d9b63febc68b60a67025ac6264"
    sha256               arm64_golden_gate: "f6cfe592a6b5234f5ceabcfbf4d4b280cd3cb53f87e1d2e519ddad3373abea93"
    sha256               arm64_tahoe:       "f6cfe592a6b5234f5ceabcfbf4d4b280cd3cb53f87e1d2e519ddad3373abea93"
    sha256               arm64_sequoia:     "f6cfe592a6b5234f5ceabcfbf4d4b280cd3cb53f87e1d2e519ddad3373abea93"
    sha256 cellar: :any, arm64_linux:       "06b6c47233ecc18a5b62eb88e82fdcc31f40e28dace1f016a5a097556f8faf19"
    sha256 cellar: :any, x86_64_linux:      "2096b3e665d4bfcef3f3ba12bdeccfb16a2f0fdab179837cadb24f3f6546eaf7"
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
