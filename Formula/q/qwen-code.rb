class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.34.0.tgz"
  sha256 "fc933bb3ccbcdc6fcb1a50fe7ba4eca37d75f2e39a13e0af0f0b6828e39f7d78"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "047b7218b42a427634cb72c8604cb6bf7ed12ea6ef1673b3094d9e6983415389"
    sha256               arm64_golden_gate: "24570865dcc25e5072300badcc8a2d8cacdc3aba9a8fd6526eaa31fc2fb1e598"
    sha256               arm64_tahoe:       "24570865dcc25e5072300badcc8a2d8cacdc3aba9a8fd6526eaa31fc2fb1e598"
    sha256               arm64_sequoia:     "24570865dcc25e5072300badcc8a2d8cacdc3aba9a8fd6526eaa31fc2fb1e598"
    sha256 cellar: :any, arm64_linux:       "700ba539e018872267b11573f64f202c4ff1964464360f4316f6094b63b95608"
    sha256 cellar: :any, x86_64_linux:      "282d981b87e7aaa7acdb969ad8a43946e86f4ae76b538467b568c22eca4422e4"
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
