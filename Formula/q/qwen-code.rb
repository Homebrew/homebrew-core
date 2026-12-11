class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.8.tgz"
  sha256 "5548b5c58f4ccba76cd06fa5b57e6c40e75d6888c07f6ab02cbb1a95e3e2e882"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "7eb42f702ef767ec1eb4a06c466240a45ef557b8a3f23618459e60411d00322d"
    sha256               arm64_golden_gate: "69039224d7bad2ea0195606069fe1c4091a4c25c1f391c253c84f2f089fd708d"
    sha256               arm64_tahoe:       "69039224d7bad2ea0195606069fe1c4091a4c25c1f391c253c84f2f089fd708d"
    sha256               arm64_sequoia:     "69039224d7bad2ea0195606069fe1c4091a4c25c1f391c253c84f2f089fd708d"
    sha256 cellar: :any, arm64_linux:       "1e0a5089e7267b0867f2d8e472da755da6f62ff0c878c55694e9f99f1d07b77d"
    sha256 cellar: :any, x86_64_linux:      "5cc98decde41eb00964f46c20f0b85695e8ba8324478dbf21e772f9ac9aa73d8"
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
