class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.1.tgz"
  sha256 "42b8cd2949aaf6ae4940fcd85fee17b3674372b8505fecf36f75d1c4b65cdf21"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "6db34f7867bf25176b1e025673fe1f72d47026b86dc8eba0b1da3e48578c6a0f"
    sha256               arm64_golden_gate: "cb6de564d755299accd32ca4c32b07bdbe2a2294fa47e8a0e4a1797f6f73403d"
    sha256               arm64_tahoe:       "cb6de564d755299accd32ca4c32b07bdbe2a2294fa47e8a0e4a1797f6f73403d"
    sha256               arm64_sequoia:     "cb6de564d755299accd32ca4c32b07bdbe2a2294fa47e8a0e4a1797f6f73403d"
    sha256 cellar: :any, arm64_linux:       "f45dbd86e937990b2160338a975f937fa6644bf62a7f5dc9b0c734bb50845581"
    sha256 cellar: :any, x86_64_linux:      "bb828b52a2e5f7dd13a431ed421e5fa900c79ff80621c6d173ea4f7a930b3452"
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
    qwen_code.glob("opentui-assets/@opentui/core-*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "core-#{os}-#{arch}"
    end

    (qwen_code/"node_modules/node-pty/prebuilds").glob("*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end

    qwen_code.glob("vendor/landlock-run/*-linux").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{arch}-#{os}"
    end

    qwen_code.glob("node_modules/@qwen-code/audio-capture/prebuilds/*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/qwen --version")
    assert_match "No MCP servers configured.", shell_output("#{bin}/qwen mcp list")
  end
end
