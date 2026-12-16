class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.3.tgz"
  sha256 "14cdea2ea143dcc7d2057f190e167aeb1a6cbc132796d76195f0234f0679d821"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "98255734fa2d798a10cb0ebbee751e7e3af3b568be2baa8fea74186b65ac223d"
    sha256               arm64_golden_gate: "c7bf6f266d96097bc011923dd2da1522c8b846944ba0eea0c70b6d6ed02b7f41"
    sha256               arm64_tahoe:       "c7bf6f266d96097bc011923dd2da1522c8b846944ba0eea0c70b6d6ed02b7f41"
    sha256               arm64_sequoia:     "c7bf6f266d96097bc011923dd2da1522c8b846944ba0eea0c70b6d6ed02b7f41"
    sha256 cellar: :any, arm64_linux:       "33880e9eb3fc03f156bd2457e5c3ce0cc1e2145a7f4f520652b4dc37c1472e3f"
    sha256 cellar: :any, x86_64_linux:      "a43802660c051ccb692df7716d75f5dbd16dc9468d4fd1e7a75ad1e210fbabd2"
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
