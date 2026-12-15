class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.0.tgz"
  sha256 "577e4c4e7685c390c3e148b9074f0f535c94b54dbef568b211e4b13902e3fef4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "623fdaf7a936da96c98299a8954a6fce2564f43664fdf9a4971ccdb3cc8dbc43"
    sha256               arm64_golden_gate: "0793228d194a45132e1ba2c27e3a2151eb20323f8ca352ae94de286e4da0035a"
    sha256               arm64_tahoe:       "0793228d194a45132e1ba2c27e3a2151eb20323f8ca352ae94de286e4da0035a"
    sha256               arm64_sequoia:     "0793228d194a45132e1ba2c27e3a2151eb20323f8ca352ae94de286e4da0035a"
    sha256 cellar: :any, arm64_linux:       "4887fa572891da3ce60537f3719aebb7743fad10814fb73f903dbb3ca27da4e2"
    sha256 cellar: :any, x86_64_linux:      "f6686274761b33eaa09b5dbc9f9d80a9088bd93c1397791784bf075b496da230"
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
