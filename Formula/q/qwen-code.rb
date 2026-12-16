class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.2.tgz"
  sha256 "b16ab932b5f502155353b22497d03949c3b71f7e2ca1ec3ea76f4c4f103db5bb"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "1adc8f3b39ad5854dd054431d84844625dd53b8fb8e727523c5729d30c974713"
    sha256               arm64_golden_gate: "bcec1b06881c3c506f2640023bb26974e9fc1c5bcbf569d95ecf8b4bf9764e75"
    sha256               arm64_tahoe:       "bcec1b06881c3c506f2640023bb26974e9fc1c5bcbf569d95ecf8b4bf9764e75"
    sha256               arm64_sequoia:     "bcec1b06881c3c506f2640023bb26974e9fc1c5bcbf569d95ecf8b4bf9764e75"
    sha256 cellar: :any, arm64_linux:       "756010190ebf197ca3c675886d63dc07d829f61aaf64be1b92122dcac2fa0b35"
    sha256 cellar: :any, x86_64_linux:      "15b57fe34ad28265171986e021a9bb7ea6ea12db9632e17c5b3aac54bd079c19"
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
