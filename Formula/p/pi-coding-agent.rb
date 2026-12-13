class PiCodingAgent < Formula
  desc "AI agent toolkit"
  homepage "https://pi.dev/"
  url "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-1.10.0.tgz"
  sha256 "a8b6f0e05aa30d86a01151faea1a5571b894783fb4c2aefc181005a119f2a7f4"
  license "MIT"

  bottle do
    manifest_sha256 "d70f46154fd13231b9c86b41ce1f2a3d38d5ccf941a3e8ecfdae45e1594b4e2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b44d7d59c4f8eef04e51a67b5c35d231c5f71835af1d99b06819960570298635"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b44d7d59c4f8eef04e51a67b5c35d231c5f71835af1d99b06819960570298635"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b44d7d59c4f8eef04e51a67b5c35d231c5f71835af1d99b06819960570298635"
    sha256 cellar: :any,                 arm64_linux:       "3b81e0126c19f75de810a7cd9204a49898b93e174e7863c2348d5c3417987af7"
    sha256 cellar: :any,                 x86_64_linux:      "2dce2c082aa4d9d98b281e5247329f9edfc16b29135e59aa12e8786262725d56"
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
