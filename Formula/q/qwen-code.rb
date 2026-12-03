class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.2.tgz"
  sha256 "a7de34762fef2915400fc0c75205015256745d60c2b958787d904bba822f3a29"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "38638f2847f082b02d2130e97c3976840ec2d229c2bdee3e00ed23baccc151d8"
    sha256               arm64_golden_gate: "b1e4944b284d53ccf283e80cd08ae48d24fa85df6905af515656fceb6c033926"
    sha256               arm64_tahoe:       "b1e4944b284d53ccf283e80cd08ae48d24fa85df6905af515656fceb6c033926"
    sha256               arm64_sequoia:     "b1e4944b284d53ccf283e80cd08ae48d24fa85df6905af515656fceb6c033926"
    sha256 cellar: :any, arm64_linux:       "8043263c468e5734ba5d326ad79bd08cc1fa6d52907653dc7ab18dde23035f28"
    sha256 cellar: :any, x86_64_linux:      "18769a7e2d37334c850aec077d4edbf7c8a463b69804f2acca20136fb65132be"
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
