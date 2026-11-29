class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.29.0.tgz"
  sha256 "c4c453267d95929a8ebf684dc1648ea6f7baf104ed5acd3108503115a0a9663e"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "bbf0c24ad51ba120b3f02bf9049ba8b03ca9a15b2df8a91b425455f41c07d58a"
    sha256               arm64_golden_gate: "bdf739695f423be7a51baab844b9dc9a30fef8ddf5e609d7e3aab4b74b7c823f"
    sha256               arm64_tahoe:       "bdf739695f423be7a51baab844b9dc9a30fef8ddf5e609d7e3aab4b74b7c823f"
    sha256               arm64_sequoia:     "bdf739695f423be7a51baab844b9dc9a30fef8ddf5e609d7e3aab4b74b7c823f"
    sha256 cellar: :any, arm64_linux:       "5887275bf5a12ab0b2d0349d48c08c695daa741bc4b28f732ec59a00c67d1012"
    sha256 cellar: :any, x86_64_linux:      "b62e025ac9e37cd66cb9241143ef2ebdac9a2d6c27d6b30c6968b38ee3c3852b"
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
