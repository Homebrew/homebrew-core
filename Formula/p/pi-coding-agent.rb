class PiCodingAgent < Formula
  desc "AI agent toolkit"
  homepage "https://pi.dev/"
  url "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-1.11.0.tgz"
  sha256 "a8d6a684af4c6744dafc12a72a58e85aa188534f54dee4db03a277e3a9e2638e"
  license "MIT"

  bottle do
    manifest_sha256 "7dbde7a421e56615adf693932f40e38cfb69a3dcaa0e2c2d0f6c3cab513b26d0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be80507dcbab47f537231359bdb24a32caa5dd912e92eaf6010f458f4e446b1a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be80507dcbab47f537231359bdb24a32caa5dd912e92eaf6010f458f4e446b1a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "be80507dcbab47f537231359bdb24a32caa5dd912e92eaf6010f458f4e446b1a"
    sha256 cellar: :any,                 arm64_linux:       "eef0d46c2a4c37b36ffa166b5dfc5bcdcb23d99c50505c91165e3c4bca07b203"
    sha256 cellar: :any,                 x86_64_linux:      "fd1e926fbdba2cd65f1748bc7cc1c653cceb08af709e45245eee8b588701f3a6"
  end

  depends_on "node"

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
