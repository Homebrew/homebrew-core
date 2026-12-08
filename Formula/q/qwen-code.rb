class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.6.tgz"
  sha256 "cdab5de18075b82f76d9c5f41aa9b91e931f6831174807b06f31845f6ebaebba"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "917b2be0c842dc737e7f9791d260baec5df1251150c5d0bc10c677983dd9dc5d"
    sha256               arm64_golden_gate: "b31138eb977e6668e2ca136c05ea734a12795c277f87af7522e3914496095449"
    sha256               arm64_tahoe:       "b31138eb977e6668e2ca136c05ea734a12795c277f87af7522e3914496095449"
    sha256               arm64_sequoia:     "b31138eb977e6668e2ca136c05ea734a12795c277f87af7522e3914496095449"
    sha256 cellar: :any, arm64_linux:       "1b4dd5caf3e9e315fd77fb731a73b643c329ce04df58b8981225d15d8677bd5e"
    sha256 cellar: :any, x86_64_linux:      "beb23fe590a6312b3c3c2bb6d64b0c9a545e02f3df961158332cf4230c0c8269"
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
