class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.188.5.crate"
  sha256 "a958e767876ef7622015f046c654b462a3ec4fd8177f1e910e46fbf93572ea72"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "729ddb128f6a0198c3e205b2c9db796f50792a4e80e23f2836311bfd3923c1e5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ee5b1b4fc04b98a8c4a83f26e122201fe670d814c81f1850f8a58e337543ae80"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "23dc8de1fe3f879243ec553239f04ae1282014e34dbde00b839caa376fbc0a9c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bbda3d77776a59874a1947fbcb56fb7525430f9d4d70215cb9dfb442a815ce63"
    sha256 cellar: :any,                 arm64_linux:       "a7592e395d752ea4b801c7a15a7512e15cd90db74d4eeb655ee64d913a3c6e53"
    sha256 cellar: :any,                 x86_64_linux:      "5cbcab0e34a632e005c0f57776e3882e24ff1f51f6630805beadefd48910b806"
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
