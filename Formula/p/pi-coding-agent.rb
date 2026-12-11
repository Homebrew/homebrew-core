class PiCodingAgent < Formula
  desc "AI agent toolkit"
  homepage "https://pi.dev/"
  url "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-1.9.0.tgz"
  sha256 "1e73d83e8bf69887893a3beafc0e5facf2f254772f971cd34ea8767b192f6bdd"
  license "MIT"

  bottle do
    manifest_sha256 "25673c73164a9fa610aebfc8fcbe4f014bf3a49eaf3a977a6a8de5d43c05873e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7d655114fecb718054afc42647e284d9f1d8eaddea53f49c2f9b7c634122a073"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7d655114fecb718054afc42647e284d9f1d8eaddea53f49c2f9b7c634122a073"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7d655114fecb718054afc42647e284d9f1d8eaddea53f49c2f9b7c634122a073"
    sha256 cellar: :any,                 arm64_linux:       "af0938402f08711d4fbd770f4ba3da68e5449625ecac08257af3e7ee537b7270"
    sha256 cellar: :any,                 x86_64_linux:      "3f60158d039c9186628a5406af1b9a7fbe33b7ec0d5f4f691a34490727dbabe3"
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
