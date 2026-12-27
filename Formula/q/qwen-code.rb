class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.31.1.tgz"
  sha256 "4f87e295c47d63850b1701df295c63acfef92e892d777821415c6813a6a4d2ed"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "549707c15dee2b8b3afec318eff514dd8d8f1aa44eb32e4a42ab9b551a2b4047"
    sha256               arm64_golden_gate: "9f9755501d19e24c24072c624fe7003c9b9b2a1dbb7bc9e195947026954424c0"
    sha256               arm64_tahoe:       "9f9755501d19e24c24072c624fe7003c9b9b2a1dbb7bc9e195947026954424c0"
    sha256               arm64_sequoia:     "9f9755501d19e24c24072c624fe7003c9b9b2a1dbb7bc9e195947026954424c0"
    sha256 cellar: :any, arm64_linux:       "2210bfd757304c06cc950bbde728beb9392f99cbc0500cc550edeb335b032c76"
    sha256 cellar: :any, x86_64_linux:      "d9aec7209ce022b0184699787a5729dcdc1602e4f270b67ac60481df90bb0418"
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
