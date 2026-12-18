class QwenCode < Formula
  desc "AI-powered command-line workflow tool for developers"
  homepage "https://github.com/QwenLM/qwen-code"
  url "https://registry.npmjs.org/@qwen-code/qwen-code/-/qwen-code-0.30.6.tgz"
  sha256 "cac81bc88cb8b262ae89eca119a332c28dd4e83870998294c4578dc1061f5a66"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e449c83fc2f26b40c93b2a5edff9135b108dcbe7e3d9d4a8e0c5ae77dd7d26a7"
    sha256               arm64_golden_gate: "d42245610af482300ffbeb56c583e8a6a08d65b8ab8cc235f958782588091d9a"
    sha256               arm64_tahoe:       "d42245610af482300ffbeb56c583e8a6a08d65b8ab8cc235f958782588091d9a"
    sha256               arm64_sequoia:     "d42245610af482300ffbeb56c583e8a6a08d65b8ab8cc235f958782588091d9a"
    sha256 cellar: :any, arm64_linux:       "db869f549e9bae7537edae87112c91283e1aefdb89a3cccc49f06bccbc44ff5e"
    sha256 cellar: :any, x86_64_linux:      "c63f4b601f7ef17f671832c8273a3e3f756f57d1d3be1697bce8d9e3abae3fc2"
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
