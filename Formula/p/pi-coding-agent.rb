class PiCodingAgent < Formula
  desc "AI agent toolkit"
  homepage "https://pi.dev/"
  url "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-1.7.0.tgz"
  sha256 "cb031ff39b75d042797d748033987dd9c0e567373397172c0b4ed661d0bf4824"
  license "MIT"

  bottle do
    manifest_sha256 "bd2a25b768e79d0c46b50db548753c41c28a13ae4cecdec17937d3738ccdac14"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6db923071f9637e1aad2f42a3a66979dc05654c4b88a2e8f68860cf26e080c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6db923071f9637e1aad2f42a3a66979dc05654c4b88a2e8f68860cf26e080c4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "79f3eb378979885d98a346a6181d9288ce27c966063a92d9f8502e332701859b"
    sha256 cellar: :any,                 arm64_linux:       "3fe4a651e44db0faae3543f62f8fff33692791ea890eadfbe91692d6f12bd06b"
    sha256 cellar: :any,                 x86_64_linux:      "67d3d27f4531ed6be87c6230d1aa425e2799a503d6e8ac7ca401eceb6d3c412f"
  end

  depends_on "node"

  on_linux do
    depends_on "libxcb"
  end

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
