class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.36.0.tgz"
  sha256 "78ed72df6f7b33817304169bcfad9017b8f3360f909cb873c0a49aa19247ca87"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "367ae9b5c54297cf407e9768abf432ff251c55530809e927defe1c486ff83218"
    sha256               arm64_golden_gate: "d4e174413c728dfa6ebd8a87f22e7690cd7e5622866f30a8d6b844648f79fc0b"
    sha256               arm64_tahoe:       "d4e174413c728dfa6ebd8a87f22e7690cd7e5622866f30a8d6b844648f79fc0b"
    sha256               arm64_sequoia:     "d4e174413c728dfa6ebd8a87f22e7690cd7e5622866f30a8d6b844648f79fc0b"
    sha256 cellar: :any, arm64_linux:       "d7af29e87de5423a227826e75de4ceafe543df3f4d3480a9fc6f101d04b9a13e"
    sha256 cellar: :any, x86_64_linux:      "7d4c5740c4e291d26287efcc6a11c90ddad14d7cc6b0a9ae65957ad1826feb13"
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
