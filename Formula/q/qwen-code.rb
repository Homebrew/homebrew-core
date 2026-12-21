class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.8.tgz"
  sha256 "54afad31d02cb94ee2772c3413d1e6772d88d72b2dc21ba831300b8a376ca591"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9180e277edc154008ce1bc850996d8b17a722cd35ed0052b2ae1dae06db3eb45"
    sha256               arm64_golden_gate: "2d6f4a488b5283a6bfdc87fe77b7ce00cfeb85a1c5fb0b3cc7e7f371773e885c"
    sha256               arm64_tahoe:       "2d6f4a488b5283a6bfdc87fe77b7ce00cfeb85a1c5fb0b3cc7e7f371773e885c"
    sha256               arm64_sequoia:     "2d6f4a488b5283a6bfdc87fe77b7ce00cfeb85a1c5fb0b3cc7e7f371773e885c"
    sha256 cellar: :any, arm64_linux:       "6018e5e023e3fe3e88a2b6e2195ced64516a1ff60c739487ac8306425ae24d2e"
    sha256 cellar: :any, x86_64_linux:      "f1e8aa0f47e449e507ba3d4d775c32eae27c2da625544b000535faeb57009aa8"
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
