class PiCodingAgent < Formula
  desc "AI agent toolkit"
  homepage "https://pi.dev/"
  url "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-1.10.0.tgz"
  sha256 "a8b6f0e05aa30d86a01151faea1a5571b894783fb4c2aefc181005a119f2a7f4"
  license "MIT"

  bottle do
    manifest_sha256 "591174c810f71270dd1a7facd9feca4af2d476f752fe10fa77579f217d29f5ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e398d52b18edd2602a4151f48b93fc3deeae1269589b5e3ab94d16c426a1c148"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e398d52b18edd2602a4151f48b93fc3deeae1269589b5e3ab94d16c426a1c148"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e398d52b18edd2602a4151f48b93fc3deeae1269589b5e3ab94d16c426a1c148"
    sha256 cellar: :any,                 arm64_linux:       "6b54094b10e45729506f9ef423161e3d4c89f12b070339dfe4816ba927543fa0"
    sha256 cellar: :any,                 x86_64_linux:      "26ced2e2292df60364fbc25e2c517a92204a7ecd08caed6532b3aa69dfea30f3"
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
