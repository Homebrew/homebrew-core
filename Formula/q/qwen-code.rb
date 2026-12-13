class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.10.tgz"
  sha256 "4d8f7905dd92c0de1a87e45302de02422dc2c2f8f511f434718ddee8cd30b890"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "dd6e0a51b6a9f13914f93dddf84b03daaef3d01749d1acdb54f4f0f2782228ba"
    sha256               arm64_golden_gate: "0aacbfa1e2e979fce896001e013d64af1c9ba509ea24fe6ecf1e496c0416fc74"
    sha256               arm64_tahoe:       "0aacbfa1e2e979fce896001e013d64af1c9ba509ea24fe6ecf1e496c0416fc74"
    sha256               arm64_sequoia:     "0aacbfa1e2e979fce896001e013d64af1c9ba509ea24fe6ecf1e496c0416fc74"
    sha256 cellar: :any, arm64_linux:       "4789ea08c42bd72c0d16a39e368de9fc404cf5098bba24595f51b3a47030c853"
    sha256 cellar: :any, x86_64_linux:      "79b6acfc4556a34b65cb591ae6122dd56fb8b7b8c07eb4ae519ba5cb6342b49f"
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
