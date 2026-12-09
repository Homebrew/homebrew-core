class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.7.tgz"
  sha256 "b88af82c858d6adc0f60da7e57a621e30f18a32fb59185812e77498e6dba2af1"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "6ad5f98be9efd11e9f6e2770273759f5c67bb6f7e3e084c4969c5a5b17ecab4b"
    sha256               arm64_golden_gate: "687bbfd059dae8614f3697803ba4bd490e4537ce9ac03da223974cf337dc2e20"
    sha256               arm64_tahoe:       "687bbfd059dae8614f3697803ba4bd490e4537ce9ac03da223974cf337dc2e20"
    sha256               arm64_sequoia:     "687bbfd059dae8614f3697803ba4bd490e4537ce9ac03da223974cf337dc2e20"
    sha256 cellar: :any, arm64_linux:       "e0bf914d063c8f4fd88b0e71f82fe7e9ea899ee12b5519b12047445048c7f8fa"
    sha256 cellar: :any, x86_64_linux:      "13102ee491d990faeef738c2a5b7c51d54f6db7e718d1cb093eb3ed07a9acf00"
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
