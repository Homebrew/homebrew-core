class PiCodingAgent < Formula
  desc "AI agent toolkit"
  homepage "https://pi.dev/"
  url "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-1.12.0.tgz"
  sha256 "a5fc1fe385c0860780dac88ae5cd94282b099ec5da7ee397b11582de5713bf12"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "676c7fc60dcd069f1f8dac0e752d878b3f74f450d1bd03a8a368b238e6c36c2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "265a3ca3c8c5a905b7c1f9a18509a160c8a82f4ba5841cae6c1b6e31ff6de3a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "265a3ca3c8c5a905b7c1f9a18509a160c8a82f4ba5841cae6c1b6e31ff6de3a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "265a3ca3c8c5a905b7c1f9a18509a160c8a82f4ba5841cae6c1b6e31ff6de3a1"
    sha256 cellar: :any,                 arm64_linux:       "bf3336b43fc9ff0f582c67e0a55c1c7f21236cca834a8cc0d3e0553ee829224a"
    sha256 cellar: :any,                 x86_64_linux:      "7ddbde916f0a373cb2ca39a6b0020700eccf8812b5f685681ece06f087e99eed"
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
