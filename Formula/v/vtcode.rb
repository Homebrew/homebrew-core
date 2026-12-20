class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.192.3.crate"
  sha256 "6413229ea00be7a2e225f88b8e751ddfadd775881bda15582f02e3447dea09ec"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "33795a534b91aa20bf3f26259068d3ba57f8509b493cd15463f6ccd08cf6211f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de648e0cc8ba7c5e8b6d7868e78d370442b5d203f750b82ea5dffa87669db8d6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04ad1ae8916a1dc06a80053e26f60335b24475c27e142111eef37ae1f760ede0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4946fbe6ff221a75b8ac317ac9ebd80f5e2e3c4c200bebe4faffef1762e8fd2c"
    sha256 cellar: :any,                 arm64_linux:       "68d48d10923efef57d7a66208423fa713e3518a0adef38b614242a4ffdb89d85"
    sha256 cellar: :any,                 x86_64_linux:      "392c43258d7b334f5147c7f81b340aa0fa03896a4af7371594b548430ed1a43b"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "ripgrep"

  on_linux do
    depends_on "openssl@4" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vtcode --version")

    ENV["OPENAI_API_KEY"] = "test"
    output = shell_output("#{bin}/vtcode models list --provider openai")
    assert_match "OPENAI", output
  end
end
