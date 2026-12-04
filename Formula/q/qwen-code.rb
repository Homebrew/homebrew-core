class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.3.tgz"
  sha256 "7bb681c43d560d0ecd4199c4135db595448a90ba20540ed4fb4413966006daa5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "949d520ac681023224d0ee0719c57f264ffe4105b1c983ac71abb35135266fb5"
    sha256               arm64_golden_gate: "ab62c612077dbdf2ae32f3356b5f00ef1d29a714ef50f3928ef9707bd5f5df7b"
    sha256               arm64_tahoe:       "ab62c612077dbdf2ae32f3356b5f00ef1d29a714ef50f3928ef9707bd5f5df7b"
    sha256               arm64_sequoia:     "ab62c612077dbdf2ae32f3356b5f00ef1d29a714ef50f3928ef9707bd5f5df7b"
    sha256 cellar: :any, arm64_linux:       "021096cc520e1f6c17f50929757f8a18667d20ce9c24cf325c4283c9eaebfc13"
    sha256 cellar: :any, x86_64_linux:      "f6aed1194824f4c65a493cac4ed986045b311d317e0546d6b274c618dbe58724"
  end

  depends_on "node"
  depends_on "ripgrep"

  # OpenTUI loads its native library by path, so keep its relocatable install name.
  preserve_rpath

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    qwen_code = libexec/"lib/node_modules/@qwen-code/qwen-code"

    # Remove incompatible pre-built binaries
    rm_r(qwen_code/"vendor/ripgrep")

    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.intel? ? "x64" : "arm64"
    qwen_code.glob("opentui-assets/@opentui/core-*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "core-#{os}-#{arch}"
    end

    (qwen_code/"node_modules/node-pty/prebuilds").glob("*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end

    qwen_code.glob("vendor/landlock-run/*-linux").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{arch}-#{os}"
    end

    qwen_code.glob("node_modules/@qwen-code/audio-capture/prebuilds/*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/qwen --version")
    assert_match "No MCP servers configured.", shell_output("#{bin}/qwen mcp list")
  end
end
