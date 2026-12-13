class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.189.2.crate"
  sha256 "df6bbc20b36a3370794fae8402fd82162a4f70f5b76d2fac536dd78cd69346f3"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "48cf457affdb25cd1db215c758903c8325c0075aaf1d5716beca3aed0c8a78c9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9c3c4ab983559b580e3ce11ff4f5bc62c874403e20263d964e33e57e637cc0b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe1f13c3fe38325b1b8f789eedd8854478a37c9bd6fb3f235bc898fa2617fd90"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2657c4fb306a03ce092d3c4b8681483e08628babe3ffb73cb6a9ef9588914b23"
    sha256 cellar: :any,                 arm64_linux:       "525b10537e7a1b8fb20d7d5ced69c8fbd85b37daa991f2529f23049af90ddb33"
    sha256 cellar: :any,                 x86_64_linux:      "633edc3f228c5dd2ff12a6516a72d9ff185e55dc5b705fd8359fa3861d2ed060"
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
