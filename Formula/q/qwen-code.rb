class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.10.tgz"
  sha256 "4d8f7905dd92c0de1a87e45302de02422dc2c2f8f511f434718ddee8cd30b890"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "29d8c6aa51aaf3d4af323e9a7563ac924671584efd8f6827896879690744e036"
    sha256               arm64_golden_gate: "ddfe997029f661cc318549f9091dd9eb8e234c4060cba3d652ef613ac7657dd6"
    sha256               arm64_tahoe:       "ddfe997029f661cc318549f9091dd9eb8e234c4060cba3d652ef613ac7657dd6"
    sha256               arm64_sequoia:     "ddfe997029f661cc318549f9091dd9eb8e234c4060cba3d652ef613ac7657dd6"
    sha256 cellar: :any, arm64_linux:       "dc3839198ca0c7c4f9d24c5d3af67109abb030e2e9206e23c9ca87add3566dde"
    sha256 cellar: :any, x86_64_linux:      "fb9696ff244ecf5ea898f97f0f6894302b3ed021b19623aeb73474edc1036c9b"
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
