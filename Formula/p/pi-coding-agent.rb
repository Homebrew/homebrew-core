class PiCodingAgent < Formula
  desc "AI agent toolkit"
  homepage "https://pi.dev/"
  url "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-1.12.0.tgz"
  sha256 "a5fc1fe385c0860780dac88ae5cd94282b099ec5da7ee397b11582de5713bf12"
  license "MIT"

  bottle do
    manifest_sha256 "3a312df5123501a6f668a68ceaa98616c51429c49cac28e03b059fd9f44a20d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7671e69a9faba21cd8870fe3034a562073fadde1d6ca85ea056fb2d89510b4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c7671e69a9faba21cd8870fe3034a562073fadde1d6ca85ea056fb2d89510b4d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c7671e69a9faba21cd8870fe3034a562073fadde1d6ca85ea056fb2d89510b4d"
    sha256 cellar: :any,                 arm64_linux:       "2cecf1d96487a590f2d54212fb8c082a3ab2cb4022650fcb100e9db988b7af08"
    sha256 cellar: :any,                 x86_64_linux:      "f8004826771c01e080ac19925c17f4ed43a58b764a222664b3850b508572073a"
  end

  depends_on "fd"
  depends_on "node"
  depends_on "ripgrep"

  on_linux do
    depends_on "libxcb"
  end

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    (bin/"pi").write_env_script libexec/"bin/pi", PI_SKIP_VERSION_CHECK: "1"

    node_modules = libexec/"lib/node_modules/@earendil-works/pi-coding-agent/node_modules/"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    os = OS.linux? ? "linux" : "darwin"
    node_modules.glob("@earendil-works/pi-tui/native/**/prebuilds/*").each do |dir|
      basename = dir.basename.to_s
      rm_r(dir) if basename != "#{os}-#{arch}"
    end

    # Rebuild the X11 clipboard helper against our `libxcb`
    system "bash", node_modules/"@earendil-works/pi-tui/native/linux/build.sh" if OS.linux?
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pi --version 2>&1")

    ENV["GEMINI_API_KEY"] = "invalid_key"
    output = shell_output("#{bin}/pi -p 'foobar' 2>&1", 1)
    assert_match "API key not valid", output
  end
end
