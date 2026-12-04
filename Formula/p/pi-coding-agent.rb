class PiCodingAgent < Formula
  desc "AI agent toolkit"
  homepage "https://pi.dev/"
  url "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-1.8.0.tgz"
  sha256 "32b0ba6dc151a4ca3ef46384e7a62835df5a785f74f81ba0cf11d7be2a5db6bc"
  license "MIT"

  bottle do
    manifest_sha256 "abb7286cd92523d85644848be944f898e82c19de24b8345eb2423c673d8ecf9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f2a97cc61493ba5f7ab6ac875e8700fbc4d8ba102e2b9e444223d5eb889ac2d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f2a97cc61493ba5f7ab6ac875e8700fbc4d8ba102e2b9e444223d5eb889ac2d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f2a97cc61493ba5f7ab6ac875e8700fbc4d8ba102e2b9e444223d5eb889ac2d"
    sha256 cellar: :any,                 arm64_linux:       "049374c71267b9594edb5d9054a7efc6ef944d768132ffdb52b838d8bbb4c2d6"
    sha256 cellar: :any,                 x86_64_linux:      "30ce4a7cf865fa3cfb783f68d00f8371cb13d8cb0de078d78600b95d5e930382"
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
