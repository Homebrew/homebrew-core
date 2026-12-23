class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.31.0.tgz"
  sha256 "c93765fe15261e2cd988437cd2e9d1644ccc3ba0f82dd5e3f25b52c7526dab9a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "b8405b7637a828eb5567de1cb65db0817565d5691d9ae67ade40ea6476692256"
    sha256               arm64_golden_gate: "5c5d0cf6ff4df13417826e008c953e97528c8b0bcabde0eacf384ee47a9b70f3"
    sha256               arm64_tahoe:       "5c5d0cf6ff4df13417826e008c953e97528c8b0bcabde0eacf384ee47a9b70f3"
    sha256               arm64_sequoia:     "5c5d0cf6ff4df13417826e008c953e97528c8b0bcabde0eacf384ee47a9b70f3"
    sha256 cellar: :any, arm64_linux:       "4425b7bd37ac26f178d7604df1161c7ed978f3466fb81f263132ee33060da027"
    sha256 cellar: :any, x86_64_linux:      "392c4917dfa13045a2229bc855e8c6928deab09801215d5ce6fcf52c841fbab3"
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
