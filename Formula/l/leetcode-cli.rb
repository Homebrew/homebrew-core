class LeetcodeCli < Formula
  desc "May the code be with you"
  homepage "https://github.com/clearloop/leetcode-cli"
  url "https://github.com/clearloop/leetcode-cli/archive/refs/tags/v0.5.7.tar.gz"
  sha256 "2e59d1579d5ed7305569b67d3716bfc34400d3dbbcabe789fe8db6f649bfde38"
  license "MIT"
  head "https://github.com/clearloop/leetcode-cli.git", branch: "main"

  bottle do
    manifest_sha256 "d09360902d3236f3a09bfd74539dc82af9101ca5ecefb47b3cc29e13c1bd6127"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8689f466789bd6221120db635deb328aa6bb862efdefc137dba21d77b6cb9f6e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e953d89bd3ecdfdf45e74743181d029a8685623c939657c2630183aaa8a0c435"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c782f01c0f80839ed2e8ef62bc3fa37dc97afd78eaf94f02dd0136ad1507f19"
    sha256 cellar: :any,                 arm64_linux:       "cc8a11a8c7135aa84c7a154edddba0af16d937d9cb4c7d87350e1b9df0b8add7"
    sha256 cellar: :any,                 x86_64_linux:      "8c42c8d83f2a72257c4ed6afc6e8a5bde7d2cd0e27832e9576ca5ceda1cd2773"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite"

  on_linux do
    depends_on "openssl@4" # Uses Secure Transport on macOS
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"leetcode", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/leetcode --version")
    assert_match "[INFO  leetcode_cli::config] Generate root dir", shell_output("#{bin}/leetcode list 2>&1", 1)
  end
end
